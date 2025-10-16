import 'dart:math';
import '../database/database_helper.dart';
import '../models/ticket_model.dart';
import '../models/payment_model.dart';

class TicketService {
  static final TicketService _instance = TicketService._internal();
  factory TicketService() => _instance;
  TicketService._internal();

  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Get all tickets
  Future<List<TicketModel>> getAllTickets() async {
    try {
      final tickets = await _dbHelper.query(
        'tickets',
        orderBy: 'purchased_at DESC',
      );
      return tickets.map((t) => TicketModel.fromMap(t)).toList();
    } catch (e) {
      throw Exception('Failed to fetch all tickets: $e');
    }
  }

  // Get all tickets for a user
  Future<List<TicketModel>> getTicketsByUser(int userId) async {
    try {
      final tickets = await _dbHelper.query(
        'tickets',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'purchased_at DESC',
      );
      return tickets.map((t) => TicketModel.fromMap(t)).toList();
    } catch (e) {
      throw Exception('Failed to fetch user tickets: $e');
    }
  }

  // Get tickets for an event
  Future<List<TicketModel>> getTicketsByEvent(int eventId) async {
    try {
      final tickets = await _dbHelper.query(
        'tickets',
        where: 'event_id = ?',
        whereArgs: [eventId],
        orderBy: 'purchased_at DESC',
      );
      return tickets.map((t) => TicketModel.fromMap(t)).toList();
    } catch (e) {
      throw Exception('Failed to fetch event tickets: $e');
    }
  }

  // Get ticket by ID
  Future<TicketModel?> getTicketById(int id) async {
    try {
      final tickets = await _dbHelper.query(
        'tickets',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (tickets.isEmpty) return null;
      return TicketModel.fromMap(tickets.first);
    } catch (e) {
      throw Exception('Failed to fetch ticket: $e');
    }
  }

  // Create new ticket
  Future<TicketModel> createTicket(TicketModel ticket) async {
    try {
      final ticketId = await _dbHelper.insert('tickets', ticket.toMap());
      return ticket.copyWith(id: ticketId);
    } catch (e) {
      throw Exception('Failed to create ticket: $e');
    }
  }

  // Update ticket status
  Future<TicketModel?> updateTicketStatus(int id, TicketStatus status) async {
    try {
      await _dbHelper.update(
        'tickets',
        {'status': status.name},
        where: 'id = ?',
        whereArgs: [id],
      );

      return await getTicketById(id);
    } catch (e) {
      throw Exception('Failed to update ticket status: $e');
    }
  }

  // Cancel ticket
  Future<bool> cancelTicket(int id) async {
    try {
      final result = await _dbHelper.update(
        'tickets',
        {'status': TicketStatus.cancelled.name},
        where: 'id = ?',
        whereArgs: [id],
      );

      return result > 0;
    } catch (e) {
      throw Exception('Failed to cancel ticket: $e');
    }
  }

  // Generate QR code
  String _generateQRCode(int eventId, int userId) {
    final random = Random();
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final randomNum = random.nextInt(9999).toString().padLeft(4, '0');
    return 'QR-$eventId-$userId-$timestamp-$randomNum';
  }

  // Purchase ticket
  Future<TicketModel> purchaseTicket({
    required int eventId,
    required int userId,
    required double price,
    required String paymentMethod,
  }) async {
    try {
      final ticket = TicketModel(
        eventId: eventId,
        userId: userId,
        price: price,
        status: TicketStatus.paid,
        paymentMethod: paymentMethod,
        purchasedAt: DateTime.now(),
        qrCode: _generateQRCode(eventId, userId),
      );

      return await createTicket(ticket);
    } catch (e) {
      throw Exception('Failed to purchase ticket: $e');
    }
  }

  // Get all payments
  Future<List<PaymentModel>> getAllPayments() async {
    try {
      final payments = await _dbHelper.query(
        'payments',
        orderBy: 'payment_date DESC',
      );
      return payments.map((p) => PaymentModel.fromMap(p)).toList();
    } catch (e) {
      throw Exception('Failed to fetch all payments: $e');
    }
  }

  // Get payment by ticket ID
  Future<PaymentModel?> getPaymentByTicketId(int ticketId) async {
    try {
      final payments = await _dbHelper.query(
        'payments',
        where: 'ticket_id = ?',
        whereArgs: [ticketId],
      );

      if (payments.isEmpty) return null;
      return PaymentModel.fromMap(payments.first);
    } catch (e) {
      throw Exception('Failed to fetch payment: $e');
    }
  }

  // Create payment record
  Future<PaymentModel> createPayment(PaymentModel payment) async {
    try {
      final paymentId = await _dbHelper.insert('payments', payment.toMap());
      return payment.copyWith(id: paymentId);
    } catch (e) {
      throw Exception('Failed to create payment: $e');
    }
  }

  // Complete payment process
  Future<Map<String, dynamic>> completePayment({
    required int ticketId,
    required String paymentMethod,
    required double amount,
  }) async {
    try {
      // Generate transaction ID
      final random = Random();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final randomNum = random.nextInt(999999).toString().padLeft(6, '0');
      final transactionId =
          'TXN-${paymentMethod.toUpperCase()}-$timestamp-$randomNum';

      // Create payment record
      final payment = PaymentModel(
        ticketId: ticketId,
        transactionId: transactionId,
        amount: amount,
        currency: 'USD',
        paymentDate: DateTime.now(),
        paymentStatus: PaymentStatus.completed,
      );

      final createdPayment = await createPayment(payment);

      // Update ticket status
      await updateTicketStatus(ticketId, TicketStatus.paid);

      return {
        'payment': createdPayment,
        'ticket': await getTicketById(ticketId),
      };
    } catch (e) {
      throw Exception('Failed to complete payment: $e');
    }
  }

  // Get user's ticket count for an event
  Future<int> getUserTicketCount(int eventId, int userId) async {
    try {
      final tickets = await _dbHelper.query(
        'tickets',
        where: 'event_id = ? AND user_id = ? AND status = ?',
        whereArgs: [eventId, userId, TicketStatus.paid.name],
      );

      return tickets.length;
    } catch (e) {
      throw Exception('Failed to get user ticket count: $e');
    }
  }
}
