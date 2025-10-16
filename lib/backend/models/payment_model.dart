enum PaymentStatus {
  pending,
  completed,
  failed,
  refunded,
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
        (status) => status.name == map['payment_status'],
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
