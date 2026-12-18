import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'package:kudlit_ph/app/constants.dart';
import 'package:kudlit_ph/features/home/presentation/providers/app_preferences_provider.dart';
import 'package:kudlit_ph/features/home/presentation/providers/translate_text_controller.dart';
import 'package:kudlit_ph/features/translator/data/datasources/ai_datasource.dart';
import 'package:kudlit_ph/features/translator/domain/entities/chat_message.dart';
import 'package:kudlit_ph/features/translator/domain/entities/gemma_model_info.dart';
import 'package:kudlit_ph/features/translator/presentation/providers/ai_inference_provider.dart';
import 'package:kudlit_ph/features/translator/presentation/providers/ai_inference_state.dart';

void main() {
  test('setInput echoes raw text immediately without synchronous derive', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    container
        .read(translateTextControllerProvider.notifier)
        .setInput('kamusta');

    final TranslateTextState state = container.read(
      translateTextControllerProvider,
    );
    expect(state.inputText, 'kamusta');
    expect(state.hasInput, isTrue);
    // Heavy transliteration is debounced off the typing hot path.
    expect(state.baybayinText, isEmpty);
    // Typing must never bump the revision (would reset the field/cursor).
    expect(state.inputRevision, 0);
  });

  test('setInput derives the preview after the debounce window', () async {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    container
        .read(translateTextControllerProvider.notifier)
        .setInput('kamusta');

    await Future<void>.delayed(const Duration(milliseconds: 260));

    final TranslateTextState state = container.read(
      translateTextControllerProvider,
    );
    expect(state.inputText, 'kamusta');
    expect(state.baybayinText, isNotEmpty);
    expect(state.inputRevision, 0);
  });

  test('applyExternalInput derives immediately and bumps revision', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    container
        .read(translateTextControllerProvider.notifier)
        .applyExternalInput('ka');

    final TranslateTextState state = container.read(
      translateTextControllerProvider,
    );
    expect(state.inputText, 'ka');
    expect(state.baybayinText, isNotEmpty);
    expect(state.inputRevision, 1);
  });

  test('clearInput resets state and bumps revision', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    final TranslateTextController controller = container.read(
      translateTextControllerProvider.notifier,
    );
    controller.applyExternalInput('ka');
    controller.clearInput();

    final TranslateTextState state = container.read(
      translateTextControllerProvider,
    );
    expect(state.inputText, isEmpty);
    expect(state.baybayinText, isEmpty);
    expect(state.inputRevision, 2);
  });

  test('guest cloud AI failure shows an optional sign-in hint', () async {
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        aiInferenceNotifierProvider.overrideWith(
          _GuestCloudFailureNotifier.new,
        ),
      ],
    );
    addTearDown(container.dispose);

    final TranslateTextController controller = container.read(
      translateTextControllerProvider.notifier,
    );
    controller.applyExternalInput('kamusta');
    await controller.explain();

    expect(
      container.read(translateTextControllerProvider).aiResponse,
      AppConstants.guestCloudAiHint,
    );
  });
}

class _GuestCloudFailureNotifier extends AiInferenceNotifier {
  @override
  Future<AiInferenceState> build() async => const AiReady(
    mode: AiPreference.cloud,
    activeModel: GemmaModelInfo(
      id: 'gemma-test',
      name: 'Test model',
      modelLink: 'https://example.com/model',
    ),
  );

  @override
  Stream<String> generateResponse(
    List<ChatMessage> history, {
    String? systemInstruction,
  }) {
    return Stream<String>.error(const CloudAiAuthRequiredException());
  }
}
