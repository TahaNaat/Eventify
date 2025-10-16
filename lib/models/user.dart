class User {
  final String id;
  final String name;
  final String email;
  final String? password;
  final String? phone;
  final String? avatar;
  final DateTime createdAt;
  final List<String> eventsAttended;
  final List<String> ticketIds;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.password,
    this.phone,
    this.avatar,
    required this.createdAt,
    required this.eventsAttended,
    required this.ticketIds,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? password,
    String? phone,
    String? avatar,
    DateTime? createdAt,
    List<String>? eventsAttended,
    List<String>? ticketIds,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
      eventsAttended: eventsAttended ?? this.eventsAttended,
      ticketIds: ticketIds ?? this.ticketIds,
    );
  }
}

