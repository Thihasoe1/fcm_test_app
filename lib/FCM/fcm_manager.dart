import 'package:firebase_messaging/firebase_messaging.dart';
import 'fcm_config.dart';
import 'fcm_model.dart';
import 'fcm_service_impl.dart';
import 'fcm_service_interface.dart';

class FCMManager {
  final IFCMService _fcmService;
  final List<Function(FCMMessage)> _messageHandlers = [];
  final List<Function(FCMMessage)> _openedAppHandlers = [];

  FCMManager({IFCMService? fcmService})
      : _fcmService = fcmService ?? FCMService.instance;

  Future<void> initialize({FCMConfig? config}) async {
    if (config != null && _fcmService is FCMService) {
      (_fcmService).configure(config);
    }

    await _fcmService.initialize();
    _setupMessageListeners();
  }

  void _setupMessageListeners() {
    // Listen for foreground messages
    _fcmService.onMessage.listen((RemoteMessage message) {
      final fcmMessage = FCMMessage.fromRemoteMessage(message);
      for (final handler in _messageHandlers) {
        handler(fcmMessage);
      }
    });

    // Listen for messages when app is opened from notification
    _fcmService.onMessageOpenedApp.listen((RemoteMessage message) {
      final fcmMessage = FCMMessage.fromRemoteMessage(message);
      for (final handler in _openedAppHandlers) {
        handler(fcmMessage);
      }
    });
  }

  // Register message handlers
  void onMessage(Function(FCMMessage) handler) {
    _messageHandlers.add(handler);
  }

  void onMessageOpenedApp(Function(FCMMessage) handler) {
    _openedAppHandlers.add(handler);
  }

  // Delegate methods
  Future<String?> getToken() => _fcmService.getToken();
  Future<void> subscribeToTopic(String topic) => _fcmService.subscribeToTopic(topic);
  Future<void> unsubscribeFromTopic(String topic) => _fcmService.unsubscribeFromTopic(topic);
  Future<RemoteMessage?> getInitialMessage() => _fcmService.getInitialMessage();

  void dispose() {
    _messageHandlers.clear();
    _openedAppHandlers.clear();
    if (_fcmService is FCMService) {
      (_fcmService).dispose();
    }
  }
}