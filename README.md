# CometChat UI Kit — group-tag filter ignored (repro)

A minimum reproducible case for a bug in
[`cometchat_chat_uikit`](https://pub.dev/packages/cometchat_chat_uikit) `6.0.0`:

> `CometChatConversations` silently ignores the
> `conversationsRequestBuilder` parameter. Calling `setGroupTags(...)` and
> `setWithTags(true)` on the builder has no effect — the full inbox is
> returned regardless.

The same builder configuration works correctly when used directly against
the SDK (`ConversationsRequestBuilder().build().fetchNext(...)`), which is
the workaround we use in production.

## Versions

| Package | Version |
|---|---|
| `cometchat_chat_uikit` | `6.0.0` |
| `cometchat_sdk` (transitive) | `5.0.0` |
| Flutter | `>=3.38.0` |
| Dart | `^3.10.0` |

Pinned in `pubspec.yaml` and `pubspec.lock`.

## Setup

### 1. CometChat side

In your CometChat dashboard:

1. Create (or pick) an app. Note its **App ID**, **Region** and **Auth Key**.
2. Create **two group conversations**:
   - **Group A** — set its `tags` to `['repro-tag']` (or whatever value you
     choose for `Config.groupTag`).
   - **Group B** — leave `tags` empty, or use a different tag.
3. Create a test user and add them as a **member of both groups**. Note
   their **UID**.

### 2. App side

```bash
cd .context/cometchat-tag-filter-bug-repro
flutter pub get
```

Open `lib/config.dart` and fill in the five constants:

```dart
static const String appId    = 'YOUR_APP_ID';
static const String region   = 'YOUR_REGION';     // 'eu' | 'us' | 'in'
static const String authKey  = 'YOUR_AUTH_KEY';
static const String uid      = 'YOUR_TEST_UID';
static const String groupTag = 'repro-tag';
```

Then run:

```bash
flutter run
```

## What you should see

| | Expected | Actual (bug) |
|---|---|---|
| **Group A** (tagged `repro-tag`) | visible | visible |
| **Group B** (no tag) | hidden | **visible** |

Both groups appear in the list, proving the tag filter was not applied.

## The relevant code

`lib/conversations_screen.dart`:

```dart
ConversationsRequestBuilder _buildRequest() {
  return ConversationsRequestBuilder()
    ..setConversationType(CometChatConversationType.group)
    ..setGroupTags([Config.groupTag])
    ..setWithTags(true)
    ..setLimit(30);
}

@override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: Text('Filtering by tag: ${Config.groupTag}'),
    ),
    body: CometChatConversations(
      conversationsRequestBuilder: _buildRequest(),
    ),
  );
}
```

That is the entire surface of the bug — a single widget, with a builder it
should respect.

## Confirming it's not the SDK

The exact same builder, called directly against the SDK:

```dart
final request = (ConversationsRequestBuilder()
      ..setConversationType(CometChatConversationType.group)
      ..setGroupTags([Config.groupTag])
      ..setWithTags(true)
      ..setLimit(30))
    .build();

request.fetchNext(
  onSuccess: (conversations) { /* only Group A is returned */ },
  onError: (error) { /* ... */ },
);
```

…returns **only Group A**. The bug therefore lives in the UI Kit's handling
of `conversationsRequestBuilder`, not in the SDK.
