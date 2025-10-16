enum TicketStatus { paid, pending, cancelled }

enum PaymentMethod { stripe, paypal, cash, other }

class Ticket {
  final String id;
  final String eventId;
  final String userId;
  final double price;
  final TicketStatus status;
  final PaymentMethod? paymentMethod;
  final DateTime purchasedAt;
  final String? qrCode;

  Ticket({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.price,
    required this.status,
    this.paymentMethod,
    required this.purchasedAt,
    this.qrCode,
  });
}

class Payment {
  final String id;
  final String ticketId;
  final String transactionId;
  final double amount;
  final String currency;
  final DateTime paymentDate;
  final String paymentStatus;

  Payment({
    required this.id,
    required this.ticketId,
    required this.transactionId,
    required this.amount,
    required this.currency,
    required this.paymentDate,
    required this.paymentStatus,
  });
}

