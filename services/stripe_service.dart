import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/stripe_config.dart';

class StripeService {
  // Test card number → Stripe test token mapping
  static const Map<String, String> _testTokens = {
    '0897867564533421': 'tok_visa',
    '0000000000000000': 'tok_visa_debit',
    '2518530214651551': 'tok_mastercard',
    '1684984081815181': 'tok_mastercard_debit',
    '5414156130819131': 'tok_chargeDeclined',
    '1111111111111111': 'tok_chargeDeclinedInsufficientFunds',
  };

  static Future<Map<String, dynamic>> processPayment({
    required double amount,
    required String cardNumber,
    required String expMonth,
    required String expYear,
    required String cvc,
  }) async {
    // Strip spaces from card number
    final cleanCard = cardNumber.replaceAll(' ', '');
    final token = _testTokens[cleanCard];

    if (token == null) {
      return {
        'success': false,
        'error': 'Unrecognized test card number.',
      };
    }

    if (StripeConfig.secretKey.isEmpty) {
      return {
        'success': false,
        'error': 'Stripe secret key is not configured. Add it to stripe_config.dart.',
      };
    }

    // Amount in centavos (PHP smallest unit)
    final amountInCentavos = (amount * 100).round().toString();

    try {
      final response = await http.post(
        Uri.parse('${StripeConfig.apiUrl}/payment_intents'),
        headers: {
          'Authorization': 'Bearer ${StripeConfig.secretKey}',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'amount': amountInCentavos,
          'currency': 'php',
          'payment_method_types[]': 'card',
          'payment_method_data[type]': 'card',
          'payment_method_data[card][token]': token,
          'confirm': 'true',
        },
      );

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200 && data['status'] == 'succeeded') {
        final paidAmount = (data['amount'] as num) / 100;
        return {
          'success': true,
          'id': data['id'].toString(),
          'amount': paidAmount,
          'status': data['status'].toString(),
        };
      } else {
        // Extract Stripe error message properly
        final errorMsg = data['error'] is Map
            ? (data['error'] as Map)['message']?.toString() ?? 'Payment failed.'
            : 'Payment failed.';
        return {
          'success': false,
          'error': errorMsg,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'error': 'Network error: ${e.toString()}',
      };
    }
  }
}
