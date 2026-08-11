import 'package:hello_chat/core/error/app_exception.dart';
import 'package:hello_chat/features/calls/domain/entities/call_log_entry.dart';

/// Storage representation of a [CallLogEntry].
final class CallLogModel {
  const CallLogModel({
    required this.id,
    required this.contactName,
    required this.direction,
    required this.medium,
    required this.occurredAt,
  });

  factory CallLogModel.fromJson(Map<String, dynamic> json) {
    try {
      return CallLogModel(
        id: json['id']! as String,
        contactName: json['contactName']! as String,
        direction: _enumByName(
          CallDirection.values,
          json['direction'] as String?,
          CallDirection.incoming,
        ),
        medium: _enumByName(
          CallMedium.values,
          json['medium'] as String?,
          CallMedium.voice,
        ),
        occurredAt: DateTime.parse(json['occurredAt']! as String),
      );
    } on Object catch (error, stackTrace) {
      throw CacheException(cause: error, stackTrace: stackTrace);
    }
  }

  final String id;
  final String contactName;
  final CallDirection direction;
  final CallMedium medium;
  final DateTime occurredAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'contactName': contactName,
        'direction': direction.name,
        'medium': medium.name,
        'occurredAt': occurredAt.toIso8601String(),
      };

  CallLogEntry toEntity() => CallLogEntry(
        id: id,
        contactName: contactName,
        direction: direction,
        medium: medium,
        occurredAt: occurredAt,
      );

  /// Unknown values fall back rather than throwing, so a record written by a
  /// newer build does not make the whole log unreadable.
  static T _enumByName<T extends Enum>(
    List<T> values,
    String? name,
    T fallback,
  ) =>
      values.firstWhere((value) => value.name == name, orElse: () => fallback);
}
