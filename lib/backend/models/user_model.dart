class UserModel {
  final int? id;
  final String username;
  final String email;
  final String passwordHash;
  final String? phone;
  final String? avatar;
  final DateTime createdAt;
  final List<String> eventsAttended;
  final List<String> ticketIds;

  UserModel({
    this.id,
    required this.username,
    required this.email,
    required this.passwordHash,
    this.phone,
    this.avatar,
    required this.createdAt,
    this.eventsAttended = const [],
    this.ticketIds = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password_hash': passwordHash,
      'phone': phone,
      'avatar': avatar,
      'created_at': createdAt.toIso8601String(),
      'events_attended': eventsAttended.join(','),
      'ticket_ids': ticketIds.join(','),
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    try {
      print('Debug: Creating UserModel from map: $map'); // Debug log

      return UserModel(
        id: map['id'],
        username: map['username'] as String,
        email: map['email'] as String,
        passwordHash: map['password_hash'] as String,
        phone: map['phone'] as String?,
        avatar: map['avatar'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
        eventsAttended: map['events_attended'] != null
            ? (map['events_attended'] as String)
                .split(',')
                .where((s) => s.isNotEmpty)
                .toList()
            : [],
        ticketIds: map['ticket_ids'] != null
            ? (map['ticket_ids'] as String)
                .split(',')
                .where((s) => s.isNotEmpty)
                .toList()
            : [],
      );
    } catch (e) {
      print('Debug: Error in UserModel.fromMap: $e'); // Debug log
      rethrow;
    }
  }

  UserModel copyWith({
    int? id,
    String? username,
    String? email,
    String? passwordHash,
    String? phone,
    String? avatar,
    DateTime? createdAt,
    List<String>? eventsAttended,
    List<String>? ticketIds,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
      eventsAttended: eventsAttended ?? this.eventsAttended,
      ticketIds: ticketIds ?? this.ticketIds,
    );
  }
}
