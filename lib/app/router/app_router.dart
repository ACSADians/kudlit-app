import 'package:flutter/widgets.dart';

import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:kudlit_ph/app/constants.dart';
import 'package:kudlit_ph/app/router/router_listenable.dart';
import 'package:kudlit_ph/core/auth/user_role.dart';
import 'package:kudlit_ph/features/auth/domain/entities/auth_user.dart';
import 'package:kudlit_ph/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:kudlit_ph/features/auth/presentation/screens/home_screen.dart';
import 'package:kudlit_ph/features/auth/presentation/screens/login_screen.dart';
import 'package:kudlit_ph/features/auth/presentation/screens/privacy_policy_screen.dart';
import 'package:kudlit_ph/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:kudlit_ph/features/auth/presentation/screens/sign_up_screen.dart';
import 'package:kudlit_ph/features/auth/presentation/screens/terms_screen.dart';
import 'package:kudlit_ph/features/home/presentation/providers/app_preferences_provider.dart';
import 'package:kudlit_ph/features/home/presentation/screens/model_setup_screen.dart';
import 'package:kudlit_ph/features/home/presentation/screens/settings_screen.dart';
import 'package:kudlit_ph/features/home/presentation/screens/splash_screen.dart';
import 'package:kudlit_ph/features/learning/presentation/screens/lesson_stage_screen.dart';
import 'package:kudlit_ph/features/admin/presentation/screens/stroke_recording_screen.dart';
import 'package:kudlit_ph/features/learning/presentation/screens/character_gallery_screen.dart';
import 'package:kudlit_ph/features/learning/presentation/screens/quiz_screen.dart';
import 'package:kudlit_ph/features/home/presentation/screens/butty_data_screen.dart';
import 'package:kudlit_ph/features/home/presentation/screens/learning_progress_screen.dart';
import 'package:kudlit_ph/features/home/presentation/screens/translation_history_screen.dart';
import 'package:kudlit_ph/features/scanner/presentation/screens/scan_history_screen.dart';

part 'app_router.g.dart';

@visibleForTesting
bool isGuestAccessibleRoute(String matchedLocation) {
  return matchedLocation == AppConstants.routeHome ||
      matchedLocation == AppConstants.routeSettings ||
      matchedLocation == AppConstants.routeCharacterGallery ||
      matchedLocation == AppConstants.routeQuiz ||
      matchedLocation == AppConstants.routeLesson ||
      matchedLocation.startsWith('${AppConstants.routeLesson}/') ||
      matchedLocation == AppConstants.routeScanHistory ||
      matchedLocation == AppConstants.routeTranslationHistory ||
      matchedLocation == AppConstants.routeLearningProgress ||
      matchedLocation == AppConstants.routeButtyData;
}

@visibleForTesting
String? appRouterRedirect({
  required String matchedLocation,
  required bool authLoading,
  required bool roleLoading,
  required bool prefsLoading,
  required bool isAuthenticated,
  required bool needsModelSetup,
  required bool passwordRecoveryPending,
  required bool isAdmin,
}) {
  if (passwordRecoveryPending &&
      matchedLocation != AppConstants.routeResetPassword) {
    return AppConstants.routeResetPassword;
  }

  if (matchedLocation == AppConstants.routeSplash) {
    if (authLoading || prefsLoading) return null;
    return needsModelSetup
        ? AppConstants.routeModelSetup
        : AppConstants.routeHome;
  }

  if (matchedLocation == AppConstants.routeModelSetup) {
    if (authLoading || prefsLoading) return AppConstants.routeSplash;
    return needsModelSetup ? null : AppConstants.routeHome;
  }

  if (matchedLocation == AppConstants.routeAdminStrokeRecorder) {
    if (authLoading || roleLoading) return null;
    return isAuthenticated && isAdmin ? null : AppConstants.routeHome;
  }

  if (authLoading) return null;

  final bool isOnAuthRoute =
      matchedLocation == AppConstants.routeLogin ||
      matchedLocation == AppConstants.routeSignUp ||
      matchedLocation == AppConstants.routeForgotPassword ||
      matchedLocation == AppConstants.routeAuthReset ||
      matchedLocation == AppConstants.routeTerms ||
      matchedLocation == AppConstants.routePrivacyPolicy ||
      (matchedLocation == AppConstants.routeResetPassword &&
          passwordRecoveryPending);

  if (isAuthenticated &&
      isOnAuthRoute &&
      !(matchedLocation == AppConstants.routeResetPassword &&
          passwordRecoveryPending)) {
    return AppConstants.routeHome;
  }
  if (!isAuthenticated &&
      !isOnAuthRoute &&
      !isGuestAccessibleRoute(matchedLocation)) {
    return AppConstants.routeHome;
  }
  return null;
}

@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final RouterListenable listenable = ref.watch(routerListenableProvider);

  return GoRouter(
    initialLocation: AppConstants.routeSplash,
    refreshListenable: listenable,
    redirect: (BuildContext context, GoRouterState state) {
      final AsyncValue<AuthUser?> authState = listenable.authState;
      final AsyncValue<AppPreferences> prefsState = listenable.prefsState;
      final bool isAuthenticated =
          authState.hasValue && authState.value != null;

      final AppPreferences? prefs = prefsState.value;
      final bool needsModelSetup =
          !(prefs?.hasDownloadedModels ?? false) &&
          !(prefs?.hasSeenModelPrompt ?? false) &&
          !listenable.sessionSkipped;
      final AsyncValue<UserRole> roleState = listenable.roleState;
      final bool isAdmin =
          roleState.hasValue && (roleState.value?.isAdmin ?? false);

      return appRouterRedirect(
        matchedLocation: state.matchedLocation,
        authLoading: authState.isLoading,
        roleLoading: roleState.isLoading,
        prefsLoading: prefsState.isLoading,
        isAuthenticated: isAuthenticated,
        needsModelSetup: needsModelSetup,
        passwordRecoveryPending: listenable.passwordRecoveryPending,
        isAdmin: isAdmin,
      );
    },
    routes: [
      GoRoute(
        path: AppConstants.routeSplash,
        builder: (BuildContext context, GoRouterState state) =>
            const SplashScreen(),
      ),
      GoRoute(
        path: AppConstants.routeModelSetup,
        builder: (BuildContext context, GoRouterState state) =>
            const ModelSetupScreen(),
      ),
      GoRoute(
        path: AppConstants.routeLogin,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: AppConstants.routeSignUp,
        builder: (BuildContext context, GoRouterState state) =>
            const SignUpScreen(),
      ),
      GoRoute(
        path: AppConstants.routeForgotPassword,
        builder: (BuildContext context, GoRouterState state) =>
            const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppConstants.routeHome,
        builder: (BuildContext context, GoRouterState state) =>
            const HomeScreen(),
      ),
      GoRoute(
        // OAuth callback (Google) lands here; password-recovery sessions are
        // intercepted by the top-level redirect above and forwarded to
        // `/reset-password` before this builder is reached.
        path: AppConstants.routeAuthReset,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: AppConstants.routeResetPassword,
        builder: (BuildContext context, GoRouterState state) =>
            const ResetPasswordScreen(),
      ),
      GoRoute(
        path: AppConstants.routeSettings,
        builder: (BuildContext context, GoRouterState state) =>
            const SettingsScreen(),
      ),
      GoRoute(
        path: '${AppConstants.routeLesson}/:id',
        builder: (BuildContext context, GoRouterState state) =>
            LessonStageScreen(lessonId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppConstants.routeTerms,
        builder: (BuildContext context, GoRouterState state) =>
            const TermsScreen(),
      ),
      GoRoute(
        path: AppConstants.routePrivacyPolicy,
        builder: (BuildContext context, GoRouterState state) =>
            const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: AppConstants.routeAdminStrokeRecorder,
        builder: (BuildContext context, GoRouterState state) =>
            const StrokeRecordingScreen(),
      ),
      GoRoute(
        path: AppConstants.routeCharacterGallery,
        builder: (BuildContext context, GoRouterState state) =>
            const CharacterGalleryScreen(),
      ),
      GoRoute(
        path: AppConstants.routeQuiz,
        builder: (BuildContext context, GoRouterState state) =>
            const QuizScreen(),
      ),
      GoRoute(
        path: AppConstants.routeScanHistory,
        builder: (BuildContext context, GoRouterState state) =>
            const ScanHistoryScreen(),
      ),
      GoRoute(
        path: AppConstants.routeTranslationHistory,
        builder: (BuildContext context, GoRouterState state) =>
            const TranslationHistoryScreen(),
      ),
      GoRoute(
        path: AppConstants.routeLearningProgress,
        builder: (BuildContext context, GoRouterState state) =>
            const LearningProgressScreen(),
      ),
      GoRoute(
        path: AppConstants.routeButtyData,
        builder: (BuildContext context, GoRouterState state) =>
            const ButtyDataScreen(),
      ),
    ],
  );
}
