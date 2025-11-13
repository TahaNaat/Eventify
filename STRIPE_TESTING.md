# Stripe Payment Testing Guide

## Overview
The Eventify app now includes a **mock Stripe payment integration** that allows you to test the full payment flow with fake card credentials locally—no real Stripe account or server required during development.

## Setup & Run

1. **Install dependencies:**
   ```powershell
   flutter pub get
   ```

2. **Run the app:**
   ```powershell
   flutter run
   ```

3. **Navigate to payment:**
   - Sign in with a mock user
   - Browse events and select a paid event
   - Tap "Buy Ticket" or similar to reach the checkout page

## Testing the Stripe Payment Flow

### When you reach the checkout page:

1. **Select "Credit Card (Stripe)"** as the payment method
2. **Card input form appears** below the payment method selection
3. **Enter test card details:**

### Stripe Test Cards (Mock Mode)

The mock payment service accepts these test card patterns:

| Card Number | Brand | Result |
|-------------|-------|--------|
| `4242 4242 4242 4242` | Visa | ✅ Success |
| `4000 0000 0000 0002` | Visa | ✅ Success |
| `5555 5555 5555 4444` | Mastercard | ✅ Success |
| Any other number | - | ❌ Rejected |

**Expiry:** Use any future date in `MM/YY` format (e.g., `12/25`)  
**CVV:** Use any 3-digit number (e.g., `123`)

### What Happens

- The form validates card number format (13-19 digits)
- The mock service simulates a 2-second payment processing delay
- On success: you'll see "Payment Successful!" and a ticket is created
- On failure: an error message appears (e.g., "Invalid test card")

## Code Architecture

### Files Modified

1. **`pubspec.yaml`**  
   Added `flutter_stripe: ^8.0.0` dependency

2. **`lib/backend/services/payment_service.dart`** (NEW)  
   Mockable payment service with `useMock` flag  
   - In mock mode: simulates Stripe responses locally
   - In production mode: will call your server for real PaymentIntents

3. **`lib/main.dart`**  
   Initializes PaymentService in mock mode with fake publishable key

4. **`lib/screens/payment_checkout_page.dart`**  
   - Displays card input form when Stripe is selected
   - Validates card number, expiry (MM/YY), and CVV
   - Passes card details to PaymentService
   - Handles success/error responses

## Switching to Real Stripe (Future)

When you're ready to use real Stripe:

1. **Get Stripe keys:**  
   Sign up at [stripe.com](https://stripe.com) and get your test publishable key

2. **Create a server endpoint:**  
   Build a backend endpoint (Node.js, Firebase Cloud Function, etc.) that:
   - Accepts amount and currency
   - Uses your Stripe **secret key** to create a PaymentIntent
   - Returns the `client_secret` to your Flutter app

3. **Update the code:**
   ```dart
   // In main.dart
   await PaymentService.instance.init(
     useMock: false,
     publishableKey: 'pk_test_YOUR_REAL_KEY',
   );
   ```

4. **Implement real payment flow in `payment_service.dart`:**
   - Call your server to create PaymentIntent
   - Use `flutter_stripe` SDK to confirm payment with card details
   - Handle webhooks for payment confirmation

## Testing Checklist

- [ ] Card form appears when Stripe is selected
- [ ] Test card `4242 4242 4242 4242` succeeds
- [ ] Invalid card shows error message
- [ ] Form validation works (empty fields, wrong format)
- [ ] Payment success dialog appears
- [ ] Ticket is created and visible in "My Tickets"
- [ ] PayPal and Cash methods still work (no card form)

## Notes

- The mock service **does not** make any network calls
- All payment processing is simulated locally
- Card data is **not stored** anywhere (only used for validation)
- QR codes are already generated for tickets (using `qr_flutter`)

---

**Need help?** Check the inline comments in `lib/backend/services/payment_service.dart` for implementation details.
