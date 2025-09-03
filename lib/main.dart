import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'FCM/fcm_config.dart';
import 'FCM/fcm_manager.dart';
import 'FCM/fcm_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  // Initialize FCM
  final fcmManager = FCMManager();

  await fcmManager.initialize(
    config: const FCMConfig(
      androidChannelId: 'my_app_channel',
      androidChannelName: 'My App Notifications',
      enableForegroundNotification: true,
      defaultTopics: ['general', 'news'],
    ),
  );

  // Set up message handlers
  fcmManager.onMessage((FCMMessage message) {
    debugPrint('Received message: ${message.title}');
    // Handle foreground message
  });

  fcmManager.onMessageOpenedApp((FCMMessage message) {
    debugPrint('App opened from notification: ${message.title}');
    // Navigate to specific screen or handle action
  });

  // Get initial message (if app was opened from notification)
  final initialMessage = await fcmManager.getInitialMessage();
  if (initialMessage != null) {
    debugPrint(
        'App opened from notification: ${initialMessage.notification?.title}');
  }

  runApp(MyApp(fcmManager: fcmManager));
}

class MyApp extends StatelessWidget {
  final FCMManager fcmManager;

  const MyApp({super.key, required this.fcmManager});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FCM Demo',
      home: FCMDemoScreen(fcmManager: fcmManager),
    );
  }
}

class FCMDemoScreen extends StatefulWidget {
  final FCMManager fcmManager;

  const FCMDemoScreen({super.key, required this.fcmManager});

  @override
  State<FCMDemoScreen> createState() => _FCMDemoScreenState();
}

class _FCMDemoScreenState extends State<FCMDemoScreen> {
  String? _token;
  final List<FCMMessage> _messages = [];

  @override
  void initState() {
    super.initState();
    _loadToken();

    // Listen for messages
    widget.fcmManager.onMessage((message) {
      setState(() {
        _messages.add(message);
      });
    });
  }

  Future<void> _loadToken() async {
    final token = await widget.fcmManager.getToken();
    setState(() {
      _token = token;
    });
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("token ====> $_token");
    return Scaffold(
      appBar: AppBar(title: const Text('FCM Demo')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Text('Token: ${_token ?? 'Loading...'}'),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () =>
                          widget.fcmManager.subscribeToTopic('news'),
                      child: const Text('Subscribe to News'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () =>
                          widget.fcmManager.unsubscribeFromTopic('news'),
                      child: const Text('Unsubscribe'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                return ListTile(
                  title: Text(message.title ?? 'No title'),
                  subtitle: Text(message.body ?? 'No body'),
                  trailing: Text(
                    '${message.timestamp.hour}:${message.timestamp.minute}',
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
