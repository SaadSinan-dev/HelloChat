import 'package:hello_chat/core/error/app_exception.dart';
import 'package:hello_chat/features/contacts/domain/entities/contact.dart';

/// Storage representation of a [Contact].
final class ContactModel {
  const ContactModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.isOnline = false,
    this.avatarUrl,
    this.lastSeenAt,
  });

  factory ContactModel.fromJson(Map<String, dynamic> json) {
    try {
      final lastSeen = json['lastSeenAt'] as String?;
      return ContactModel(
        id: json['id']! as String,
        name: json['name']! as String,
        phoneNumber: json['phoneNumber']! as String,
        isOnline: json['isOnline'] as bool? ?? false,
        avatarUrl: json['avatarUrl'] as String?,
        lastSeenAt: lastSeen == null ? null : DateTime.parse(lastSeen),
      );
    } on Object catch (error, stackTrace) {
      throw CacheException(cause: error, stackTrace: stackTrace);
    }
  }

  final String id;
  final String name;
  final String phoneNumber;
  final bool isOnline;
  final String? avatarUrl;
  final DateTime? lastSeenAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phoneNumber': phoneNumber,
        'isOnline': isOnline,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
        if (lastSeenAt != null) 'lastSeenAt': lastSeenAt!.toIso8601String(),
      };

  Contact toEntity() => Contact(
        id: id,
        name: name,
        phoneNumber: phoneNumber,
        isOnline: isOnline,
        avatarUrl: avatarUrl,
        lastSeenAt: lastSeenAt,
      );
}
