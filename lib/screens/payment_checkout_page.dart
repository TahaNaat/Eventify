import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/safe_image.dart';
import '../router.dart';
import '../main.dart';
import '../backend/services/payment_service.dart';
import '../backend/services/email_service.dart';
import '../models/ticket.dart';

class PaymentCheckoutPage extends StatefulWidget {
  final String eventId;

  const PaymentCheckoutPage({super.key, required this.eventId});

  @override
  State<PaymentCheckoutPage> createState() => _PaymentCheckoutPageState();
}

class _PaymentCheckoutPageState extends State<PaymentCheckoutPage> {
  PaymentMethod _selectedPaymentMethod = PaymentMethod.stripe;
  bool _processing = false;

  // Card input fields (for Stripe test cards)
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _handlePayment() async {
    // Validate card form if Stripe is selected
    if (_selectedPaymentMethod == PaymentMethod.stripe) {
      if (!_formKey.currentState!.validate()) {
        return;
      }
    }

    setState(() {
      _processing = true;
    });

    final appState = AppState.of(context);
    if (appState == null || appState.currentUser == null) return;

    final event = appState.events.firstWhere((e) => e.id == widget.eventId);

    try {
      final serviceFee = event.price * 0.05;
      final totalAmount = event.price + serviceFee;

      if (_selectedPaymentMethod == PaymentMethod.stripe) {
        // Use PaymentService (mocked by default) to process the payment.
        final amountCents = (totalAmount * 100).round();
        
        // Collect card details from form
        final cardDetails = {
          'cardNumber': _cardNumberController.text,
          'expiry': _expiryController.text,
          'cvv': _cvvController.text,
        };
        
        final result = await PaymentService.instance.processPayment(
          amountCents: amountCents,
          currency: 'usd',
          paymentMethod: _selectedPaymentMethod.name,
          cardDetails: cardDetails,
        );

        if (result['success'] != true) {
          throw Exception(result['error'] ?? 'Payment failed');
        }

        final txId = result['transactionId'] as String? ?? 'txn_unknown';

        // Create ticket and payment through backend (same as before)
        final newTicket = Ticket(
          id: 'ticket-${DateTime.now().millisecondsSinceEpoch}',
          eventId: widget.eventId,
          userId: appState.currentUser!.id,
          price: event.price,
          status: TicketStatus.paid,
          paymentMethod: _selectedPaymentMethod,
          purchasedAt: DateTime.now(),
          qrCode:
              'QR-${widget.eventId}-${appState.currentUser!.id}-${DateTime.now().millisecondsSinceEpoch}',
        );

        final newPayment = Payment(
          id: 'pay-${DateTime.now().millisecondsSinceEpoch}',
          ticketId: newTicket.id,
          transactionId: txId,
          amount: totalAmount,
          currency: 'USD',
          paymentDate: DateTime.now(),
          paymentStatus: 'completed',
        );

        // Add to backend database
        appState.addTicket(newTicket);
        appState.addPayment(newPayment);

        // Update user's attended events and ticket IDs
        final user = appState.currentUser!;
        if (!user.eventsAttended.contains(widget.eventId)) {
          user.eventsAttended.add(widget.eventId);
          user.ticketIds.add(newTicket.id);
        }

        // Send ticket confirmation email
        _sendTicketConfirmationEmail(
          user: user,
          ticket: newTicket,
          event: event,
          totalAmount: totalAmount,
        );
      } else {
        // Non-Stripe methods keep the original simulated behavior
        await Future.delayed(const Duration(seconds: 2));

        final newTicket = Ticket(
          id: 'ticket-${DateTime.now().millisecondsSinceEpoch}',
          eventId: widget.eventId,
          userId: appState.currentUser!.id,
          price: event.price,
          status: TicketStatus.paid,
          paymentMethod: _selectedPaymentMethod,
          purchasedAt: DateTime.now(),
          qrCode:
              'QR-${widget.eventId}-${appState.currentUser!.id}-${DateTime.now().millisecondsSinceEpoch}',
        );

        final newPayment = Payment(
          id: 'pay-${DateTime.now().millisecondsSinceEpoch}',
          ticketId: newTicket.id,
          transactionId:
              'TXN-${_selectedPaymentMethod.name.toUpperCase()}-${DateTime.now().millisecondsSinceEpoch}',
          amount: event.price * 1.05,
          currency: 'USD',
          paymentDate: DateTime.now(),
          paymentStatus: 'completed',
        );

        // Add to backend database
        appState.addTicket(newTicket);
        appState.addPayment(newPayment);

        // Update user's attended events and ticket IDs
        final user = appState.currentUser!;
        if (!user.eventsAttended.contains(widget.eventId)) {
          user.eventsAttended.add(widget.eventId);
          user.ticketIds.add(newTicket.id);
        }

        // Send ticket confirmation email
        _sendTicketConfirmationEmail(
          user: user,
          ticket: newTicket,
          event: event,
          totalAmount: event.price * 1.05,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _processing = false;
        });
        return;
      }
    }

    if (mounted) {
      setState(() {
        _processing = false;
      });

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.green, Colors.greenAccent],
                  ),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: const Icon(
                  Icons.check_circle,
                  size: 48,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Payment Successful!',
                style: AppTheme.heading2.copyWith(
                  color: AppTheme.violetPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Your ticket has been confirmed.',
                style: AppTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushReplacementNamed(AppRouter.tickets);
              },
              child: const Text('View Tickets'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppState.of(context);
    if (appState == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final event = appState.events.firstWhere((e) => e.id == widget.eventId);
    final serviceFee = event.price * 0.05;
    final totalAmount = event.price + serviceFee;

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Checkout')),
      body: Container(
        decoration: AppTheme.gradientBackground,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Event Details', style: AppTheme.heading3),
                      const SizedBox(height: 16),
                      if (event.imageUrl != null)
                        SafeImage(
                          imageUrl: event.imageUrl,
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          borderRadius: BorderRadius.circular(12),
                          errorWidget: const Icon(
                            Icons.image,
                            size: 64,
                            color: AppTheme.violetPrimary,
                          ),
                        ),
                      const SizedBox(height: 16),
                      Text(
                        event.title,
                        style: AppTheme.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 16,
                            color: AppTheme.violetPrimary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('MMMM d, yyyy').format(event.date),
                            style: AppTheme.bodyMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 16,
                            color: AppTheme.purpleSecondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              event.location,
                              style: AppTheme.bodyMedium,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order Summary', style: AppTheme.heading3),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Ticket Price', style: AppTheme.bodyMedium),
                          Text(
                            '\$${event.price.toStringAsFixed(2)}',
                            style: AppTheme.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Service Fee', style: AppTheme.bodyMedium),
                          Text(
                            '\$${serviceFee.toStringAsFixed(2)}',
                            style: AppTheme.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total',
                            style: AppTheme.bodyLarge.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '\$${totalAmount.toStringAsFixed(2)}',
                            style: AppTheme.heading3.copyWith(
                              color: AppTheme.violetPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Payment Method', style: AppTheme.heading3),
                      const SizedBox(height: 16),
                      _buildPaymentOption(
                        PaymentMethod.stripe,
                        'Credit Card (Stripe)',
                        Icons.credit_card,
                      ),
                      const SizedBox(height: 8),
                      _buildPaymentOption(
                        PaymentMethod.paypal,
                        'PayPal',
                        Icons.payment,
                      ),
                      const SizedBox(height: 8),
                      _buildPaymentOption(
                        PaymentMethod.cash,
                        'Cash',
                        Icons.money,
                      ),
                      // Show card input form when Stripe is selected
                      if (_selectedPaymentMethod == PaymentMethod.stripe) ...[
                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 16),
                        Text(
                          'Card Details',
                          style: AppTheme.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildCardInputForm(),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _processing ? null : _handlePayment,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _processing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          event.price == 0
                              ? 'Get Free Ticket'
                              : 'Complete Payment',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: _processing
                      ? null
                      : () {
                          Navigator.of(context).pop();
                        },
                  child: const Text('Cancel'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption(
    PaymentMethod method,
    String label,
    IconData icon,
  ) {
    final isSelected = _selectedPaymentMethod == method;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedPaymentMethod = method;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.violet50 : Colors.white,
          border: Border.all(
            color: isSelected ? AppTheme.violetPrimary : Colors.grey.shade300,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.violetPrimary : Colors.grey,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTheme.bodyMedium.copyWith(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected
                      ? AppTheme.violetPrimary
                      : Colors.grey.shade700,
                ),
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppTheme.violetPrimary)
            else
              Icon(Icons.radio_button_unchecked, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildCardInputForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Test card helper text
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.violet50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.violetPrimary.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 20,
                  color: AppTheme.violetPrimary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Use test card: 4242 4242 4242 4242',
                    style: AppTheme.caption.copyWith(
                      color: AppTheme.violetPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Card number field
          TextFormField(
            controller: _cardNumberController,
            decoration: InputDecoration(
              labelText: 'Card Number',
              hintText: '4242 4242 4242 4242',
              prefixIcon: const Icon(Icons.credit_card),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            keyboardType: TextInputType.number,
            maxLength: 19,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter card number';
              }
              final digitsOnly = value.replaceAll(' ', '');
              if (digitsOnly.length < 13 || digitsOnly.length > 19) {
                return 'Card number must be 13-19 digits';
              }
              return null;
            },
            onChanged: (value) {
              // Auto-format card number with spaces
              final digitsOnly = value.replaceAll(' ', '');
              if (digitsOnly.length <= 16) {
                final formatted = _formatCardNumber(digitsOnly);
                if (formatted != value) {
                  _cardNumberController.value = TextEditingValue(
                    text: formatted,
                    selection: TextSelection.collapsed(offset: formatted.length),
                  );
                }
              }
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              // Expiry date field
              Expanded(
                child: TextFormField(
                  controller: _expiryController,
                  decoration: InputDecoration(
                    labelText: 'Expiry',
                    hintText: 'MM/YY',
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 5,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(value)) {
                      return 'Use MM/YY';
                    }
                    return null;
                  },
                  onChanged: (value) {
                    // Auto-format expiry with slash
                    if (value.length == 2 && !value.contains('/')) {
                      _expiryController.value = TextEditingValue(
                        text: '$value/',
                        selection: TextSelection.collapsed(offset: 3),
                      );
                    }
                  },
                ),
              ),
              const SizedBox(width: 16),
              // CVV field
              Expanded(
                child: TextFormField(
                  controller: _cvvController,
                  decoration: InputDecoration(
                    labelText: 'CVV',
                    hintText: '123',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 4,
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Required';
                    }
                    if (value.length < 3 || value.length > 4) {
                      return 'Invalid CVV';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatCardNumber(String digits) {
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  /// Send ticket confirmation email to the user
  void _sendTicketConfirmationEmail({
    required user,
    required Ticket ticket,
    required event,
    required double totalAmount,
  }) async {
    try {
      await EmailService.instance.sendTicketConfirmation(
        recipientEmail: user.email,
        recipientName: user.name,
        ticket: ticket,
        eventTitle: event.title,
        eventDate: DateFormat('MMMM d, yyyy - h:mm a').format(event.date),
        eventLocation: event.location,
        totalAmount: totalAmount,
      );
    } catch (e) {
      // Email sending is non-blocking - we log the error but don't fail the payment
      print('⚠️ Failed to send confirmation email: $e');
    }
  }
}

