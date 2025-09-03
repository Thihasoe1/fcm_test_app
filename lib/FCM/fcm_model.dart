

import 'package:firebase_messaging/firebase_messaging.dart';

class FCMMessage {
  final String? messageId;
  final String? title;
  final String? body;
  final Map<String, dynamic>? data;
  final DateTime timestamp;

  FCMMessage({
    this.messageId,
    this.title,
    this.body,
    this.data,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  factory FCMMessage.fromRemoteMessage(RemoteMessage message) {
    return FCMMessage(
      messageId: message.messageId,
      title: message.notification?.title,
      body: message.notification?.body,
      data: message.data,
      timestamp: DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'FCMMessage(id: $messageId, title: $title, body: $body, data: $data)';
  }
}