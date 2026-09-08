/// OAuth client ids for Google Sign-In.
///
/// A client id is a public app identifier (it ships inside every installed
/// binary), not a secret. The values live in the `living-calendar` Google
/// Cloud project (owner: onlycan17@gmail.com).
/// Override at build time when needed, e.g.:
///   `flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=your-client-id`
library;

/// Web OAuth client (`living-calendar-web`). Required as `serverClientId`
/// for Google Sign-In on Android.
const String googleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
  defaultValue:
      '924827582221-s7vcjlhugr8vl7ki88a4cas5ti79ku0d.apps.googleusercontent.com',
);
