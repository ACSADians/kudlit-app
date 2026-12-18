import 'package:flutter_test/flutter_test.dart';
import 'package:kudlit_ph/app/constants.dart';
import 'package:kudlit_ph/app/router/app_router.dart';

void main() {
  group('isGuestAccessibleRoute', () {
    test('allows guest learn study surfaces', () {
      expect(isGuestAccessibleRoute(AppConstants.routeHome), isTrue);
      expect(isGuestAccessibleRoute(AppConstants.routeSettings), isTrue);
      expect(
        isGuestAccessibleRoute(AppConstants.routeCharacterGallery),
        isTrue,
      );
      expect(isGuestAccessibleRoute(AppConstants.routeQuiz), isTrue);
      expect(
        isGuestAccessibleRoute('${AppConstants.routeLesson}/vowels-01'),
        isTrue,
      );
      expect(isGuestAccessibleRoute('${AppConstants.routeLesson}/:id'), isTrue);
      expect(isGuestAccessibleRoute(AppConstants.routeScanHistory), isTrue);
      expect(
        isGuestAccessibleRoute(AppConstants.routeTranslationHistory),
        isTrue,
      );
      expect(
        isGuestAccessibleRoute(AppConstants.routeLearningProgress),
        isTrue,
      );
      expect(isGuestAccessibleRoute(AppConstants.routeButtyData), isTrue);
    });

    test('keeps admin surface protected for guests', () {
      expect(
        isGuestAccessibleRoute(AppConstants.routeAdminStrokeRecorder),
        isFalse,
      );
    });
  });

  group('appRouterRedirect', () {
    test('sends a fresh guest from splash to home after setup is handled', () {
      expect(
        appRouterRedirect(
          matchedLocation: AppConstants.routeSplash,
          authLoading: false,
          roleLoading: false,
          prefsLoading: false,
          isAuthenticated: false,
          needsModelSetup: false,
          passwordRecoveryPending: false,
          isAdmin: false,
        ),
        AppConstants.routeHome,
      );
    });

    test('allows guest access to local routes and denies admin', () {
      String? redirect(String route) => appRouterRedirect(
        matchedLocation: route,
        authLoading: false,
        roleLoading: false,
        prefsLoading: false,
        isAuthenticated: false,
        needsModelSetup: false,
        passwordRecoveryPending: false,
        isAdmin: false,
      );

      expect(redirect(AppConstants.routeHome), isNull);
      expect(redirect(AppConstants.routeSettings), isNull);
      expect(redirect(AppConstants.routeScanHistory), isNull);
      expect(redirect(AppConstants.routeButtyData), isNull);
      expect(
        redirect(AppConstants.routeAdminStrokeRecorder),
        AppConstants.routeHome,
      );
    });

    test('preserves pending password recovery redirect', () {
      expect(
        appRouterRedirect(
          matchedLocation: AppConstants.routeHome,
          authLoading: false,
          roleLoading: false,
          prefsLoading: false,
          isAuthenticated: true,
          needsModelSetup: false,
          passwordRecoveryPending: true,
          isAdmin: false,
        ),
        AppConstants.routeResetPassword,
      );
    });

    test('keeps the reset screen while recovery is pending', () {
      expect(
        appRouterRedirect(
          matchedLocation: AppConstants.routeResetPassword,
          authLoading: false,
          roleLoading: false,
          prefsLoading: false,
          isAuthenticated: true,
          needsModelSetup: false,
          passwordRecoveryPending: true,
          isAdmin: false,
        ),
        isNull,
      );
    });

    test('holds an admin deep link while authentication is loading', () {
      expect(
        appRouterRedirect(
          matchedLocation: AppConstants.routeAdminStrokeRecorder,
          authLoading: true,
          roleLoading: true,
          prefsLoading: false,
          isAuthenticated: false,
          needsModelSetup: false,
          passwordRecoveryPending: false,
          isAdmin: false,
        ),
        isNull,
      );
    });

    test('holds an authenticated admin deep link while role is loading', () {
      expect(
        appRouterRedirect(
          matchedLocation: AppConstants.routeAdminStrokeRecorder,
          authLoading: false,
          roleLoading: true,
          prefsLoading: false,
          isAuthenticated: true,
          needsModelSetup: false,
          passwordRecoveryPending: false,
          isAdmin: false,
        ),
        isNull,
      );
    });

    test('allows an authenticated admin after role resolution', () {
      expect(
        appRouterRedirect(
          matchedLocation: AppConstants.routeAdminStrokeRecorder,
          authLoading: false,
          roleLoading: false,
          prefsLoading: false,
          isAuthenticated: true,
          needsModelSetup: false,
          passwordRecoveryPending: false,
          isAdmin: true,
        ),
        isNull,
      );
    });
  });
}
