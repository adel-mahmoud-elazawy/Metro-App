# Implementation Plan - Splash, Onboarding, Login & Register API Integration

Add Splash screen, 3 Onboarding screens, Login and Register screens integrated with the backend API (`https://accessories-eshop.runasp.net/api/auth/login` and `register`), following server password validation rules.

## User Review Required

> [!IMPORTANT]
> - No OTP screen (as clarified by the user).
> - Server password validation: minimum 8 characters, containing at least one uppercase letter, one number, and one symbol.
> - Added a Register screen alongside Login so users can register if they don't have an account.

## Proposed Changes

### Dependencies & Configuration
#### [MODIFY] [pubspec.yaml](file:///F:/Metro-main/pubspec.yaml)
- Add `http: ^1.2.0` dependency for API requests.

### New Features & Screens

#### [NEW] [splash_screen.dart](file:///F:/Metro-main/lib/screens/splash_screen.dart)
- Initial startup screen with Cairo Metro branding, checking state, and navigating after 2 seconds.

#### [NEW] [onboarding_screen.dart](file:///F:/Metro-main/lib/screens/onboarding_screen.dart)
- 3 interactive onboarding pages with `PageView`, page indicators, "Skip", and "Next/Get Started" buttons.

#### [NEW] [login_screen.dart](file:///F:/Metro-main/lib/screens/login_screen.dart)
- Login form taking email and password, validating password rules, calling `POST https://accessories-eshop.runasp.net/api/auth/login`, and navigating to Home on success. Also link to Register screen.

#### [NEW] [register_screen.dart](file:///F:/Metro-main/lib/screens/register_screen.dart)
- Register form taking firstName, lastName, email, and password (enforcing min 8 chars, uppercase, number, symbol), calling `POST https://accessories-eshop.runasp.net/api/auth/register`.

#### [MODIFY] [main.dart](file:///F:/Metro-main/lib/main.dart)
- Update initial route to start with `SplashScreen`.

## Verification Plan

### Automated Tests
- Run `flutter test` to ensure existing tests pass.

### Manual Verification
- Run the app on emulator and verify:
  1. Splash screen appears and transitions to Onboarding.
  2. Onboarding pages swipe correctly and finish at Login.
  3. Login & Register screens communicate with the API endpoint correctly and enforce password rules.
