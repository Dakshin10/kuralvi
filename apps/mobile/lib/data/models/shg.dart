import 'package:flutter/foundation.dart';

@immutable
final class Shg {
  const Shg({
    required this.id,
    required this.name,
    required this.village,
    required this.district,
    required this.state,
    required this.leaderId,
  });

  factory Shg.fromJson(Map<String, Object?> json) => Shg(
    id: json['id']! as String,
    name: json['name']! as String,
    village: json['village']! as String,
    district: json['district']! as String,
    state: json['state']! as String,
    leaderId: json['leaderId']! as String,
  );

  final String id;
  final String name;
  final String village;
  final String district;
  final String state;
  final String leaderId;

  Shg copyWith({
    String? id,
    String? name,
    String? village,
    String? district,
    String? state,
    String? leaderId,
  }) {
    return Shg(
      id: id ?? this.id,
      name: name ?? this.name,
      village: village ?? this.village,
      district: district ?? this.district,
      state: state ?? this.state,
      leaderId: leaderId ?? this.leaderId,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'id': id,
    'name': name,
    'village': village,
    'district': district,
    'state': state,
    'leaderId': leaderId,
  };
}
