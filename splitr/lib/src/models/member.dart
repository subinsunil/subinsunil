import 'package:equatable/equatable.dart';

class GroupMember extends Equatable {
  final String uid;
  final String displayName;
  final String? photoURL;
  final String? email;

  const GroupMember({
    required this.uid,
    required this.displayName,
    this.photoURL,
    this.email,
  });

  factory GroupMember.fromMap(Map<String, dynamic> map) {
    return GroupMember(
      uid: map['uid'] as String,
      displayName: (map['displayName'] as String?) ?? '',
      photoURL: map['photoURL'] as String?,
      email: map['email'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'displayName': displayName,
    'photoURL': photoURL,
    'email': email,
  };

  @override
  List<Object?> get props => [uid, displayName, photoURL, email];
}
