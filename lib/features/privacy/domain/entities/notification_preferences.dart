import 'package:equatable/equatable.dart';

/// Domain entity representing user's per-category notification preferences.
class NotificationPreferencesEntity extends Equatable {
  final Map<String, bool> preferences;

  const NotificationPreferencesEntity({this.preferences = const {}});

  bool isEnabled(String category, {bool defaultValue = true}) {
    return preferences[category] ?? defaultValue;
  }

  @override
  List<Object?> get props => [preferences];
}
