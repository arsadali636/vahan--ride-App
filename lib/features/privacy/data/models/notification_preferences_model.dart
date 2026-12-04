import 'package:equatable/equatable.dart';

import '../../domain/entities/notification_preferences.dart';

/// Wire model for `NotifPrefsUpdate`.
class NotificationPreferencesModel extends Equatable {
  final Map<String, bool> preferences;

  const NotificationPreferencesModel({this.preferences = const {}});

  factory NotificationPreferencesModel.fromJson(Map<String, dynamic> json) {
    final raw = json['preferences'] is Map
        ? (json['preferences'] as Map).cast<String, dynamic>()
        : json;
    final map = <String, bool>{};
    for (final entry in raw.entries) {
      if (entry.value is bool) {
        map[entry.key] = entry.value as bool;
      }
    }
    return NotificationPreferencesModel(preferences: map);
  }

  Map<String, dynamic> toJson() {
    return {'preferences': preferences};
  }

  NotificationPreferencesEntity toEntity() {
    return NotificationPreferencesEntity(preferences: preferences);
  }

  @override
  List<Object?> get props => [preferences];
}
