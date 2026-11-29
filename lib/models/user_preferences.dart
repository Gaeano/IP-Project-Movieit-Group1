class UserPreferences {
  bool notificationsEnabled;

  final int reminderLeadMinutes;
  final String region;
  final List<String> streamingPlatforms;

  UserPreferences({
    this.notificationsEnabled = true,
    this.reminderLeadMinutes = 30,
    this.region = 'US',
    this.streamingPlatforms = const [],
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) => UserPreferences(
        notificationsEnabled: json['notifications_enabled'] as bool? ?? true,
        reminderLeadMinutes: json['reminder_lead_minutes'] as int? ?? 30,
        region: json['region'] as String? ?? 'US',
        streamingPlatforms: List<String>.from(json['streaming_platforms'] ?? const []),
      );

  Map<String, dynamic> toJson() => {
    'notifications_enabled': notificationsEnabled,
    'reminder_lead_minutes': reminderLeadMinutes,
    'region': region,
    'streaming_platforms': streamingPlatforms,
  };
}
