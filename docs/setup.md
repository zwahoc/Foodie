# Running Foodie

Use an isolated Supabase project and a test account. The app has no offline or guest mode.
You can build it and run the widget test with placeholder settings, but sign-in needs Auth.

## Toolchain

| Target | Requirements |
| --- | --- |
| Both | Flutter 3.41.8 with Dart 3.11.5 for the tested setup. Run `flutter doctor -v` first. |
| iOS | macOS, Xcode, CocoaPods and an iOS 15 or newer device or simulator |
| Android | Android SDK, a Java 17 compatible toolchain and a device or emulator |
| Optional photo import | Python 3 with its standard library |

Keep the Dart package name `taste_spot`. The app imports its own files under this name.

## Configure a development project

1. Install the [database and storage scripts](../supabase/README.md).
2. In Supabase Auth, enable email sign-up and email confirmation. Set the email OTP length
   to **8 digits**. The [verification screen](../lib/features/auth/screens/verify_otp_screen.dart)
   waits for all eight boxes before submitting.
3. Include `{{ .Token }}` in both the confirmation and recovery
   [email templates](https://supabase.com/docs/guides/auth/auth-email-templates).
   A link alone will not populate the verification screen.
4. Allow `io.supabase.tastespot://login-callback/` in the Auth redirect URLs.
   Google and Apple sign-in are optional. To enable them, set up your own provider credentials
   in Supabase and register the HTTPS callback shown there with each provider.
5. From the project root, copy the template once and install packages.

   ```sh
   cp .env.example .env
   flutter pub get
   ```

Set `SUPABASE_URL` to the project URL. Set `SUPABASE_ANON_KEY` to the client publishable key.
Foodie retains the original environment variable name. Use the project's
[client key](https://supabase.com/docs/guides/getting-started/api-keys) only. Flutter
bundles the entire file, including unused variables.

## Start the app

Run `flutter devices` and then `flutter run -d DEVICE_ID`, replacing the last argument
with a listed device. On a physical iPhone, select your development team and a unique
bundle identifier in `ios/Runner.xcworkspace`. Android uses development signing.

Register a test account and enter the email code. Try **Blind Box → Tap to Discover**
if your simulator cannot generate a shake. Save a restaurant and look for it under
**Collections**. Create a post using a sample image to populate the feed.

For a development admin, register a separate account. Run the following in the SQL editor
after replacing the placeholder with that account's UUID from Auth. Sign in again.

```sql
update public."User" set role = 'admin' where "user_Id" = 'YOUR_TEST_ACCOUNT_UUID';
```

## Checks

```sh
flutter test
flutter analyze
flutter build apk --debug
flutter build ios --simulator --debug
```

The widget test checks the login screen using dummy settings. The Blind Box test serves
500 restaurants from a mock HTTP client and checks that every cuisine lookup fits within
the request limit. The iOS simulator debug configuration selects the host architecture.
Flutter analysis reported 5 warnings and 46 informational findings with the tested SDK.
There were no analyser errors. Neither build command produces a signed store release.

| Symptom | Check |
| --- | --- |
| Missing environment asset | Create `.env` in the repository root. Restart after changing it. |
| Only an email link arrives | Check the confirmation or recovery template and OTP length. |
| Empty feed after sign-up | The optional seed contains restaurants only. Create a test post. |
| No cards | Run the catalogue seed and check that the app points to the same project. |
| Cards without photos | Check the bucket, uploaded files and generated image rows. Nine listings have no bundled photo. |
| A bookmark looks empty at first | The detail screen refreshes the [saved state](architecture.md#saved-posts) from your collections. |
| Social sign-in fails | Use email or finish configuring the provider and redirect URLs. |
