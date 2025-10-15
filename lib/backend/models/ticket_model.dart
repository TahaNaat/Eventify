enum TicketStatus {
  pending,
  paid,
  cancelled,
}

enum PaymentStatus {
  pending,
  completed,
  failed,
  refunded,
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

class PaymentModel {
  final int? id;
  final int ticketId;
  final String transactionId;
  final double amount;
  final String currency;
  final DateTime paymentDate;
  final PaymentStatus paymentStatus;

  PaymentModel({
    this.id,
    required this.ticketId,
    required this.transactionId,
    required this.amount,
    required this.currency,
    required this.paymentDate,
    required this.paymentStatus,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ticket_id': ticketId,
      'transaction_id': transactionId,
      'amount': amount,
      'currency': currency,
      'payment_date': paymentDate.toIso8601String(),
      'payment_status': paymentStatus.name,
    };
  }

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id'],
      ticketId: map['ticket_id'],
      transactionId: map['transaction_id'],
      amount: map['amount'].toDouble(),
      currency: map['currency'],
      paymentDate: DateTime.parse(map['payment_date']),
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.name == map['payment_status'],
        orElse: () => PaymentStatus.pending,
      ),
    );
  }

  PaymentModel copyWith({
    int? id,
    int? ticketId,
    String? transactionId,
    double? amount,
    String? currency,
    DateTime? paymentDate,
    PaymentStatus? paymentStatus,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      ticketId: ticketId ?? this.ticketId,
      transactionId: transactionId ?? this.transactionId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      paymentDate: paymentDate ?? this.paymentDate,
      paymentStatus: paymentStatus ?? this.paymentStatus,
    );
  }
}
