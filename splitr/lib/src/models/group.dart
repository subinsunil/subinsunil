import 'package:equatable/equatable.dart';
import 'package:splitr/src/models/member.dart';

class Group extends Equatable {
  final String id;
  final String name;
  final DateTime createdAt;
  final String ownerId;
  final List<GroupMember> members;

  const Group({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.ownerId,
    required this.members,
  });

  factory Group.fromMap(String id, Map<String, dynamic> map) {
    return Group(
      id: id,
      name: (map['name'] as String?) ?? '',
      createdAt: DateTime.parse(map['createdAt'] as String),
      ownerId: map['ownerId'] as String,
      members: ((map['members'] as List?) ?? [])
          .map((e) => GroupMember.fromMap((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'createdAt': createdAt.toIso8601String(),
    'ownerId': ownerId,
    'members': members.map((m) => m.toMap()).toList(),
  };

  @override
  List<Object?> get props => [id, name, createdAt, ownerId, members];
}
