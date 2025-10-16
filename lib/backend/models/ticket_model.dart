enum TicketStatus {
  pending,
  paid,
  cancelled,
}

class TicketModel {
  final int? id;
  final int eventId;
  final int userId;
  final double price;
  final TicketStatus status;
  final String? paymentMethod;
  final DateTime purchasedAt;
  final String qrCode;

  TicketModel({
    this.id,
    required this.eventId,
    required this.userId,
    required this.price,
    required this.status,
    this.paymentMethod,
    required this.purchasedAt,
    required this.qrCode,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'event_id': eventId,
      'user_id': userId,
      'price': price,
      'status': status.name,
      'payment_method': paymentMethod,
      'purchased_at': purchasedAt.toIso8601String(),
      'qr_code': qrCode,
    };
  }

  factory TicketModel.fromMap(Map<String, dynamic> map) {
    return TicketModel(
      id: map['id'],
      eventId: map['event_id'],
      userId: map['user_id'],
      price: map['price'].toDouble(),
      status: TicketStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => TicketStatus.pending,
      ),
      paymentMethod: map['payment_method'],
      purchasedAt: DateTime.parse(map['purchased_at']),
      qrCode: map['qr_code'],
    );
  }

  TicketModel copyWith({
    int? id,
    int? eventId,
    int? userId,
    double? price,
    TicketStatus? status,
    String? paymentMethod,
    DateTime? purchasedAt,
    String? qrCode,
  }) {
    return TicketModel(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      userId: userId ?? this.userId,
      price: price ?? this.price,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      purchasedAt: purchasedAt ?? this.purchasedAt,
      qrCode: qrCode ?? this.qrCode,
    );
  }
}
