import 'package:cometchat_chat_uikit/cometchat_chat_uikit.dart';
import 'package:cometchat_tag_filter_repro/config.dart';
import 'package:flutter/material.dart';

/// Renders `CometChatConversations` configured to filter by a single group
/// tag. With `cometchat_chat_uikit 6.0.0` the builder is ignored and the full
/// inbox is returned regardless of `setGroupTags` / `setWithTags`.
class ConversationsScreen extends StatelessWidget {
  const ConversationsScreen({super.key});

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
        title: const Text('Filtering by tag: ${Config.groupTag}'),
      ),
      body: CometChatConversations(
        conversationsRequestBuilder: _buildRequest(),
      ),
    );
  }
}
