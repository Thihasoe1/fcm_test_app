
class FCMConfig {
  final String androidChannelId;
  final String androidChannelName;
  final String androidChannelDescription;
  final bool enableForegroundNotification;
  final bool enableBackgroundNotification;
  final List<String> defaultTopics;

  const FCMConfig({
    this.androidChannelId = 'high_importance_channel',
    this.androidChannelName = 'High Importance Notifications',
    this.androidChannelDescription = 'This channel is used for important notifications.',
    this.enableForegroundNotification = true,
    this.enableBackgroundNotification = true,
    this.defaultTopics = const [],
  });
}