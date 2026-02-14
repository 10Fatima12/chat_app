import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String uid;
  final String name;
  final String email;
  final String? profileImagePath;
  final DateTime createdAt;
  final bool isOnline;
  final DateTime? lastSeen;
  final DateTime? lastMessageTimestamp;


  User({

    this.lastMessageTimestamp,
    required this.uid,
    required this.name,
    required this.email,
    this.profileImagePath,
    required this.createdAt,
    this.isOnline = false,
    this.lastSeen,
  });

  // Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'name': name,
      'email': email,

      // Isay yahan rakhein taake agar kabhi future mein upload karein toh masla na ho
      'profileImagePath': profileImagePath,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'isOnline': isOnline,
      'lastSeen': lastSeen?.millisecondsSinceEpoch,
      'lastMessageTimestamp': lastMessageTimestamp != null
          ? Timestamp.fromDate(lastMessageTimestamp!)
          : null,
    };
  }

  // Create from Firestore
  factory User.fromFirestore(Map<String, dynamic> map, String uid) {
    return User(
      uid: uid,
      name: map['name'] as String,
      email: map['email'] as String,

      // Firestore mein path nahi bhi hai toh ye null handle kar lega
      profileImagePath: map['profileImagePath'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      isOnline: map['isOnline'] as bool? ?? false,
      lastSeen: map['lastSeen'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastSeen'] as int)
          : null,
      lastMessageTimestamp: map['lastMessageTimestamp'] != null
          ? (map['lastMessageTimestamp'] as Timestamp).toDate()
          : null,
    );
  }

  // Convert to local entity map
  Map<String, dynamic> toEntityMap() {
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

  // Create from local entity
  factory User.fromEntityMap(Map<String, dynamic> map) {
    return User(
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

  User copyWith({
    String? uid,
    String? name,
    String? email,
    String? profileImagePath,
    DateTime? createdAt,
    bool? isOnline,
    DateTime? lastSeen,
  }) {
    return User(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      createdAt: createdAt ?? this.createdAt,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is User && other.uid == uid;
  }

  @override
  int get hashCode => uid.hashCode;
}
