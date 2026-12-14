# unipal-apps

UniPal's internal sales app for the BD team: today's follow-ups, leads, logging a contact (WhatsApp, call,
email) and changing a stage. It ships for Android only, as an APK from the hub's "apps" page, not from
public stores. The UI is Arabic and English. All data comes from `unipal-api` (`/v1`).

## Layout

This is a Dart pub workspace: run `flutter pub get` once at the root.

- `apps/unipal` - the app.
  - `lib/src/session.dart` holds the token (kept in secure storage through flutter_secure_storage), the user, the company, the language and the available update.
  - `lib/src/app.dart` sets up the router (go_router) and the theme.
  - `lib/src/i18n.dart` holds every UI string in Arabic and English (`context.s`). Never put a string in a screen.
  - Screens live in `lib/src/screens`: today, leads, lead, new lead, more (profile, language, update, sign out).
- `packages/unipal_api` - pure Dart API client and models. They mirror the API Resources in unipal-api and the TypeScript types in `unipal-web/packages/api-client`. Keep all three in step.

## Rules

- **Theme.** It comes only from `unipal_brand`, a git dependency pinned to a commit of unipal-brand.
  - Never write a color or font name here.
  - The company's slug picks the `UnipalBrand`, the same way `data-brand` does on the web.
  - The brand theme leaves the font off app-bar titles and buttons; `app.dart` adds it back.
  - `analysis_options.yaml` ignores `deprecated_member_use` because unipal_brand still imports Material the old way. Remove that once unipal_brand moves to `package:material_ui`.
  - The accent is `colorScheme.secondary`.
- **Language.** Arabic (RTL) by default, English (LTR) from the More tab. Use `EdgeInsetsDirectional` and `AlignmentDirectional`, never left/right. Digits are always Latin.
- **Company.** The app works in one company, set at build time with `--dart-define=UNIPAL_COMPANY=...` (default `tax`). There is no company switcher.
- **Copy.** Notes never hold passwords; the forms say so.
- **Permissions.** Gate actions on `company.can('crm.manage')` and similar ability checks, never on roles. The API enforces the same rules.
- **API calls.**
  - Make every call through `session.guard(...)`, so a revoked token signs the user out.
  - Every call is scoped to `session.company!.slug`.
- **Base URL.** It is a build-time define: `--dart-define=UNIPAL_API_URL=...`. The default is production.
- **Fonts.** Readex Pro is bundled (`assets/fonts`, OFL). Widget tests show text as boxes unless they load the font.

## Commands

- `flutter pub get` (root)
- `flutter analyze` (root)
- `dart format --line-length 120 packages apps/unipal/lib apps/unipal/test`
- `cd packages/unipal_api && dart test`
- `cd apps/unipal && flutter test`
- Run against a local API: `cd apps/unipal && flutter run --dart-define=UNIPAL_API_URL=http://10.0.2.2:8000` (Android emulator)
- Release APK: `cd apps/unipal && flutter build apk --release --dart-define=UNIPAL_API_URL=https://api.unipal.group`

## Branches and releases

- `main` = released and `develop` = integration. Work on a feature branch and open a PR into `develop`.
- **Signing.** Release builds are signed with the key in `android/key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`). Never commit that file or the keystore. Without it the build falls back to the debug key. Android installs an update only when it is signed with the same key as the installed app, so every release must use the same keystore.
- **Updates.** Bump `version` in `pubspec.yaml` (`1.0.1+2`): the build number must grow. Publish the APK with `php artisan unipal:release android app-release.apk --app-version=1.0.1 --build=2` in unipal-api. The app compares its build number with `GET apps/android/latest` and offers the update.
