//lib/models/user.dart

class User {
  final String phoneNumber;
  final String? displayName;
  final bool isOnline;
  final DateTime lastSeen;

  User({
    required this.phoneNumber,
    this.displayName,
    this.isOnline = false,
    required this.lastSeen,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      phoneNumber: json['phoneNumber'],
      displayName: json['displayName'],
      isOnline: json['isOnline'] ?? false,
      lastSeen: DateTime.parse(json['lastSeen']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phoneNumber': phoneNumber,
      'displayName': displayName,
      'isOnline': isOnline,
      'lastSeen': lastSeen.toIso8601String(),
    };
  }
}