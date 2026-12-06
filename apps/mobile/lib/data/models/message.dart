import 'package:flutter/foundation.dart';

enum MessageKind { direct, announcement }

@immutable
final class Message {
  const Message({
    required this.id,
    required this.senderName,
    required this.body,
    required this.sentAt,
    required this.isRead,
    required this.kind,
    this.recipientMemberId,
  });

  factory Message.fromJson(Map<String, Object?> json) => Message(
    id: json['id']! as String,
    senderName: json['senderName']! as String,
    recipientMemberId: json['recipientMemberId'] as String?,
    body: json['body']! as String,
    sentAt: DateTime.parse(json['sentAt']! as String),
    isRead: json['isRead']! as bool,
    kind: MessageKind.values.byName(json['kind']! as String),
  );

  final String id;
  final String senderName;
  final String? recipientMemberId;
  final String body;
  final DateTime sentAt;
  final bool isRead;
  final MessageKind kind;

  Message copyWith({
    String? id,
    String? senderName,
    String? recipientMemberId,
    String? body,
    DateTime? sentAt,
    bool? isRead,
    MessageKind? kind,
  }) {
    return Message(
      id: id ?? this.id,
      senderName: senderName ?? this.senderName,
      recipientMemberId: recipientMemberId ?? this.recipientMemberId,
      body: body ?? this.body,
      sentAt: sentAt ?? this.sentAt,
      isRead: isRead ?? this.isRead,
      kind: kind ?? this.kind,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'senderName': senderName,
    'recipientMemberId': recipientMemberId,
    'body': body,
    'sentAt': sentAt.toIso8601String(),
    'isRead': isRead,
    'kind': kind.name,
  };
}
