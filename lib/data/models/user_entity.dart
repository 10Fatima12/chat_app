import 'package:objectbox/objectbox.dart';

@Entity()
class UserEntity {
  @Id()
  int id = 0;

  @Unique()
  String uid;

  String name;
  String email;
  String? profileImagePath; // Local path to profile image

  @Property(type: PropertyType.date)
  DateTime createdAt;

  bool isOnline;

  @Property(type: PropertyType.date)
  DateTime? lastSeen;

  UserEntity({
    required this.uid,
    required this.name,
    required this.email,
    this.profileImagePath,
    required this.createdAt,
    this.isOnline = false,
    this.lastSeen,
  });

  // Convert to domain model
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'profileImagePath': profileImagePath,
      'createdAt': createdAt.toIso8601String(),
      'isOnline': isOnline,
      'lastSeen': lastSeen?.toIso8601String(),
    };
  }

  // Create from domain model
  factory UserEntity.fromMap(Map<String, dynamic> map) {
    return UserEntity(
      uid: map['uid'] as String,
      name: map['name'] as String,
      email: map['email'] as String,
      profileImagePath: map['profileImagePath'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      isOnline: map['isOnline'] as bool? ?? false,
      lastSeen: map['lastSeen'] != null
          ? DateTime.parse(map['lastSeen'] as String)
          : null,
    );
  }

  UserEntity copyWith({
    String? uid,
    String? name,
    String? email,
    String? profileImagePath,
    DateTime? createdAt,
    bool? isOnline,
    DateTime? lastSeen,
  }) {
    return UserEntity(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      createdAt: createdAt ?? this.createdAt,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }
}
