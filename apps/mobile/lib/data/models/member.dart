import 'package:flutter/foundation.dart';

enum MemberRole { leader, member }

@immutable
final class Member {
  const Member({
    required this.id,
    required this.name,
    required this.initials,
    required this.role,
    required this.skills,
    required this.phone,
    required this.upiId,
    required this.avatarColorIndex,
  });

  factory Member.fromJson(Map<String, Object?> json) => Member(
    id: json['id']! as String,
    name: json['name']! as String,
    initials: json['initials']! as String,
    role: MemberRole.values.byName(json['role']! as String),
    skills: ((json['skills'] as List<Object?>?) ?? const <Object?>[])
        .map((e) => '$e')
        .toList(growable: false),
    phone: json['phone']! as String,
    upiId: json['upiId']! as String,
    avatarColorIndex: (json['avatarColorIndex']! as num).toInt(),
  );

  final String id;
  final String name;
  final String initials;
  final MemberRole role;
  final List<String> skills;
  final String phone;
  final String upiId;
  final int avatarColorIndex;

  Member copyWith({
    String? id,
    String? name,
    String? initials,
    MemberRole? role,
    List<String>? skills,
    String? phone,
    String? upiId,
    int? avatarColorIndex,
  }) {
    return Member(
      id: id ?? this.id,
      name: name ?? this.name,
      initials: initials ?? this.initials,
      role: role ?? this.role,
      skills: skills ?? this.skills,
      phone: phone ?? this.phone,
      upiId: upiId ?? this.upiId,
      avatarColorIndex: avatarColorIndex ?? this.avatarColorIndex,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'initials': initials,
    'role': role.name,
    'skills': skills,
    'phone': phone,
    'upiId': upiId,
    'avatarColorIndex': avatarColorIndex,
  };
}
