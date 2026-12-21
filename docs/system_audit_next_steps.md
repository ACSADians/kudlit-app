# Kudlit System Audit Next Steps

Last reviewed: 2026-12-19

This file is now a backlog ownership index. It separates immediate technical
follow-up from longer-running product/backend decisions so this document does
not read like an active sprint plan.

## Immediate Backlog

### Phone and Google Authentication

**Owner:** Auth/backend implementation

**Status:** Client-side flows are implemented through `AuthNotifier`,
`AuthRepository`, and `SignUpStatus`. Production provider configuration and
environment-level verification remain open. The Android/iOS callback scheme
is `kudlit://auth/reset`; web OAuth uses the current origin at `/auth/reset`.
The app's Android manifest, iOS URL scheme, and router callback route are
registered, but production provider settings and end-to-end callbacks have not
been verified.

Remaining work:

- Confirm Supabase SMS and provider configuration in the target environment.
- Allow the mobile callback `kudlit://auth/reset` and each deployed web
  callback URL in Supabase Auth URL Configuration.
- Verify OTP delivery and Google OAuth callbacks against production settings
  on a physical Android device and supported browsers.

Reference docs:

- [supabase_phone_otp_integration.md](supabase_phone_otp_integration.md)
- [supabase_phone_google_auth_plan.md](supabase_phone_google_auth_plan.md)

### Auth Review Notes

**Owner:** Auth/data cleanup

**Status:** Reviewed as part of the guest-first pass. Auth operations return
typed `Either` results; sign-up uses `SignUpStatus`. No boolean auth-result API
was found.

Remaining work:

- Continue centralizing repeated auth copy where it improves consistency.

### Guest-First Access

**Owner:** App experience

**Status:** Guest-first implementation and mobile model-setup polish are merged
to upstream `main` in PRs #50 and #51. Real-device QA remains separate from
emulator or widget coverage. An Android emulator smoke run on 2026-12-19
reached the scanner without a sign-in wall, and the `kudlit://auth/reset`
intent resolved to the app activity. The scanner model did not load because
the emulator could not reach its download service; physical-device QA remains
open.

Product invariants:

- Fresh users enter Home after splash and optional model setup. Local features
  remain accessible in guest mode; sign-in is opt-in from Settings/Profile.
- Sign-out returns to Home. Password recovery remains supported and the Admin
  route stays default-deny.
- Quiz content loads from bundled lesson assets. Cloud AI checks for a user
  session and presents a friendly optional-sign-in hint instead of raw errors.

Reference doc:

- [jam_the_dev_review_notes.md](jam_the_dev_review_notes.md)

## Strategic Backlog

### Profile Management Next Wave

**Owner:** Profile/backend implementation

**Status:** Strategic backlog. First-wave profile management is implemented, but
account-level capabilities need backend guarantees before UI activation.

Remaining work:

- Linked sign-in methods for Phone/Google.
- Session activity and revocation.
- Reliable learning-progress persistence before enabling writes or resets.
- Account deletion with backend session/token invalidation guarantees.

Reference docs:

- [profile_management_feature_plan.md](profile_management_feature_plan.md)
- [PR_PROFILE_MANAGEMENT_E2E.md](PR_PROFILE_MANAGEMENT_E2E.md)

### Scanner and Translator Native Capability Backlog

**Owner:** Scanner/ML implementation

**Status:** Active but partially implemented. Scanner layout hardening has been
verified separately; model-loading and offline capability work remains tracked
in dedicated audit docs.

Remaining work:

- Close the active items in [scanner_vision_model_audit.md](scanner_vision_model_audit.md).
- Keep Gemma/offline model-loading work tracked in
  [gemma_offline_model_loading_audit.md](gemma_offline_model_loading_audit.md).
- Keep scanner history and translator bookmark persistence aligned with profile
  and Supabase sync decisions.

## Verified Elsewhere

### Scan Layout Hardening

**Owner:** Scan UI QA

**Status:** Verified and no longer tracked as open work here.

Latest strict evidence:

- `qa-artifact/scan-layout-strict-overlap/report.json`
- `qa-artifact/scan-layout-strict-overlap/scan-layout-overlap-contact-sheet.html`
- `qa-artifact/scan-layout-strict-overlap/matrix/`
- `qa-artifact/scan-layout-strict-overlap/transitions/`

Latest verified timestamp: `2026-05-10T18:08:55.7427350+08:00`.

The current matrix covers `360x740`, `390x844`, `430x932`, `844x390`,
`1024x768`, plus strict tiny landscape checks at `340x260` and `320x240`.

## Historical Notes

Older wording in this file described `build_runner` and merge conflicts as
current blockers. Those claims are not treated as current work unless a fresh
verification pass reproduces them.
