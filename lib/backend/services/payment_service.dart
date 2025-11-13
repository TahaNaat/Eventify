import 'dart:async';

/// Lightweight mockable payment service.
///
/// This file provides a local mock implementation that simulates a Stripe
/// payment flow so you can test payments with fake credentials locally.
/// To switch to real Stripe later:
/// - Implement the server-side endpoint to create PaymentIntents and return
///   the client_secret.
/// - Set `useMock = false` and provide a real publishableKey to
///   `PaymentService.instance.init(...)`.

class PaymentService {
  PaymentService._internal();

  static final PaymentService instance = PaymentService._internal();

  /// When true, the service will simulate Stripe responses locally.
  bool useMock = true;

  /// Optional publishable key (used only when not mocking).
  String? publishableKey;

  Future<void> init({bool useMock = true, String? publishableKey}) async {
    this.useMock = useMock;
    this.publishableKey = publishableKey;

    // If we were integrating real Stripe we would call:
    // Stripe.publishableKey = publishableKey;
    // await Stripe.instance.applySettings();

    // For the mock we just delay a bit to simulate setup time.
    await Future.delayed(const Duration(milliseconds: 200));
  }

  /// Create a payment intent on backend (mocked). Returns a clientSecret-like
  /// token in mock mode so the client can continue the flow.
  Future<String> createPaymentIntent({required int amountCents, String currency = 'usd'}) async {
    if (useMock) {
      // Return a fake client secret
      await Future.delayed(const Duration(milliseconds: 300));
      return 'pi_fake_client_secret_${DateTime.now().millisecondsSinceEpoch}';
    }

    // TODO: Implement real network call to your server that creates a
    // PaymentIntent using your Stripe secret key and returns client_secret.
    throw UnimplementedError('createPaymentIntent should call your server in production');
  }

  /// Process a payment. In mock mode this simulates the Stripe confirm flow and
  /// returns a map containing success and transactionId. In production you would
  /// use the client secret and the Stripe SDK to confirm the payment.
  Future<Map<String, dynamic>> processPayment({
    required int amountCents,
    String currency = 'usd',
    String? paymentMethod,
    Map<String, String>? cardDetails,
  }) async {
    if (useMock) {
      // Simulate network + processing
      await Future.delayed(const Duration(seconds: 2));

      // Validate test card number if provided
      if (cardDetails != null && cardDetails['cardNumber'] != null) {
        final cardNum = cardDetails['cardNumber']!.replaceAll(' ', '');
        // Accept Stripe's test cards (4242..., 4000..., 5555...)
        if (!_isValidTestCard(cardNum)) {
          return {
            'success': false,
            'error': 'Invalid test card. Use 4242 4242 4242 4242',
          };
        }
      }

      final tx = 'txn_mock_${paymentMethod ?? 'stripe'}_${DateTime.now().millisecondsSinceEpoch}';
      return {
        'success': true,
        'transactionId': tx,
        'amount': amountCents,
        'currency': currency,
      };
    }


    throw UnimplementedError('processPayment implemented for real Stripe');
  }

  bool _isValidTestCard(String cardNumber) {
    // Accept common Stripe test cards
    return cardNumber.startsWith('4242') || // Visa
        cardNumber.startsWith('4000') || // Various test scenarios
        cardNumber.startsWith('5555') || // Mastercard
        cardNumber.startsWith('378') || // Amex
        cardNumber.startsWith('6011'); // Discover
  }
}
