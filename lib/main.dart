import 'dart:async';

import 'package:cometchat_chat_uikit/cometchat_chat_uikit.dart';
import 'package:cometchat_tag_filter_repro/config.dart';
import 'package:cometchat_tag_filter_repro/conversations_screen.dart';
import 'package:flutter/material.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ReproApp());
}

class ReproApp extends StatefulWidget {
  const ReproApp({super.key});

  @override
  State<ReproApp> createState() => _ReproAppState();
}

class _ReproAppState extends State<ReproApp> {
  String _status = 'Initializing CometChat…';
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    unawaited(_bootstrap());
  }

  Future<void> _bootstrap() async {
    try {
      final settings =
          (UIKitSettingsBuilder()
                ..appId = Config.appId
                ..region = Config.region
                ..authKey = Config.authKey
                ..subscriptionType = CometChatSubscriptionType.allUsers)
              .build();

      final initCompleter = Completer<void>();
      await CometChatUIKit.init(
        uiKitSettings: settings,
        onSuccess: (_) {
          if (!initCompleter.isCompleted) initCompleter.complete();
        },
        onError: (error) {
          if (!initCompleter.isCompleted) {
            initCompleter.completeError(Exception(error.message));
          }
        },
      );
      await initCompleter.future;

      setState(() => _status = 'Logging in as ${Config.uid}…');
      final loginCompleter = Completer<void>();
      await CometChatUIKit.login(
        Config.uid,
        onSuccess: (_) {
          if (!loginCompleter.isCompleted) loginCompleter.complete();
        },
        onError: (error) {
          if (!loginCompleter.isCompleted) {
            loginCompleter.completeError(Exception(error.message));
          }
        },
      );
      await loginCompleter.future;

      setState(() {
        _status = 'Ready.';
        _ready = true;
      });
    } on Exception catch (error) {
      setState(() => _status = 'Setup failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CometChat tag-filter repro',
      home: _ready
          ? const ConversationsScreen()
          : Scaffold(
              appBar: AppBar(title: const Text('CometChat tag-filter repro')),
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(_status, textAlign: TextAlign.center),
                ),
              ),
            ),
    );
  }
}
