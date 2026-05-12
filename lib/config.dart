/// CometChat credentials and test parameters. Fill these in before running.
///
/// You need a CometChat app with at least two group conversations:
///   - one tagged with [groupTag]
///   - one without any tag (or with a different tag)
/// The test user ([uid]) must be a member of BOTH groups.
class Config {
  Config._();

  // TODO: paste your CometChat app id (Dashboard → Credentials → App ID).
  static const String appId = 'YOUR_APP_ID';

  // TODO: paste your CometChat region (e.g. 'eu', 'us', 'in').
  static const String region = 'YOUR_REGION';

  // TODO: paste your CometChat auth key (Dashboard → Credentials → Auth Key).
  static const String authKey = 'YOUR_AUTH_KEY';

  // TODO: a CometChat user UID that is a member of BOTH test groups.
  static const String uid = 'YOUR_TEST_UID';

  // TODO: the group tag applied to ONE of your test groups.
  // The list returned by `CometChatConversations` should only contain
  // groups carrying this tag — but with the bug, ALL groups are returned.
  static const String groupTag = 'repro-tag';
}
