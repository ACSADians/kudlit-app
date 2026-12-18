import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import 'package:kudlit_ph/features/home/presentation/providers/app_preferences_provider.dart';
import 'package:kudlit_ph/features/learning/data/datasources/asset_lesson_data_source.dart';
import 'package:kudlit_ph/features/learning/data/models/lesson_model.dart';
import 'package:kudlit_ph/features/learning/data/models/lesson_step_model.dart';
import 'package:kudlit_ph/features/learning/domain/entities/lesson_mode.dart';
import 'package:kudlit_ph/features/learning/presentation/providers/lesson_repository_provider.dart';
import 'package:kudlit_ph/features/learning/presentation/providers/quiz_provider.dart';

void main() {
  test('guest quiz loads completed lesson steps from local assets', () async {
    final _FakeLessonDataSource lessonDataSource = _FakeLessonDataSource();
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        appPreferencesNotifierProvider.overrideWith(
          _CompletedLessonPreferencesNotifier.new,
        ),
        assetLessonDataSourceProvider.overrideWithValue(lessonDataSource),
      ],
    );
    addTearDown(container.dispose);

    await container.read(appPreferencesNotifierProvider.future);
    await container.read(quizProvider.notifier).loadQuiz();

    final QuizState? quiz = container.read(quizProvider).requireValue;
    expect(lessonDataSource.loadedIds, <String>['vowels-01']);
    expect(quiz?.totalQuestions, 1);
    expect(quiz?.currentStep.expected, <String>['a']);
  });
}

class _CompletedLessonPreferencesNotifier extends AppPreferencesNotifier {
  @override
  Future<AppPreferences> build() async =>
      const AppPreferences(completedLessons: <String>{'vowels-01'});
}

class _FakeLessonDataSource implements LessonDataSource {
  final List<String> loadedIds = <String>[];

  @override
  Future<LessonModel> loadLesson(String lessonId) async {
    loadedIds.add(lessonId);
    return const LessonModel(
      id: 'vowels-01',
      title: 'Vowels',
      subtitle: '',
      steps: <LessonStepModel>[
        LessonStepModel(
          id: 'answer-a',
          mode: LessonMode.freeInput,
          label: 'A',
          glyph: 'a',
          expected: <String>['a'],
        ),
      ],
    );
  }
}
