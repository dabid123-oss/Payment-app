import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../services/stripe_service.dart';
import 'success_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _expController = TextEditingController();
  final _cvcController = TextEditingController();
  final _nameController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expController.dispose();
    _cvcController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  String _formatCardNumber(String value) {
    final digits = value.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  Future<void> _processPayment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final cart = context.read<CartProvider>();
    final expParts = _expController.text.split('/');
    final expMonth = expParts[0].trim();
    final expYear = expParts.length > 1 ? expParts[1].trim() : '';

    final result = await StripeService.processPayment(
      amount: cart.total,
      cardNumber: _cardNumberController.text,
      expMonth: expMonth,
      expYear: expYear.length == 2 ? '20$expYear' : expYear,
      cvc: _cvcController.text,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result['success'] == true) {
      cart.clear();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => SuccessPage(
            transactionId: result['id'] ?? 'N/A',
            amount: result['amount'] ?? cart.total,
          ),
        ),
        (route) => route.isFirst,
      );
    } else {
      setState(() {
        _errorMessage = result['error']?.toString() ?? 'Payment failed. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? const Color(0xFF9D94FF) : const Color(0xFF6C63FF);
    final subtleText = Theme.of(context).colorScheme.onSurface.withOpacity(0.5);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Checkout',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 20),
        ),
        leading: IconButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Order Summary Card
              _SectionLabel(label: 'Order Summary'),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ...cart.items.values.map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                Text(item.product.emoji,
                                    style: const TextStyle(fontSize: 18)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item.product.name,
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500),
                                  ),
                                ),
                                Text(
                                  'x${item.quantity}',
                                  style: TextStyle(
                                      fontSize: 12, color: subtleText),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  '₱${item.subtotal.toStringAsFixed(2)}',
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                          )),
                      const SizedBox(height: 8),
                      Divider(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.08)),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Total',
                              style: TextStyle(fontWeight: FontWeight.w700)),
                          Text(
                            '₱${cart.total.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: accent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),
              _SectionLabel(label: 'Card Details'),
              const SizedBox(height: 10),

              // Cardholder Name
              _CardholderField(controller: _nameController),
              const SizedBox(height: 12),

              // Card Number
              _CardNumberField(
                controller: _cardNumberController,
                onChanged: (val) {
                  final formatted = _formatCardNumber(
                      val.replaceAll(' ', ''));
                  if (formatted != val) {
                    _cardNumberController.value = TextEditingValue(
                      text: formatted,
                      selection: TextSelection.collapsed(
                          offset: formatted.length),
                    );
                  }
                },
              ),
              const SizedBox(height: 12),

              // Exp + CVC
              Row(
                children: [
                  Expanded(child: _ExpField(controller: _expController)),
                  const SizedBox(width: 12),
                  Expanded(child: _CvcField(controller: _cvcController)),
                ],
              ),

              const SizedBox(height: 16),

              // Test cards hint
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, size: 14, color: accent),
                        const SizedBox(width: 6),
                        Text(
                          'Test Card Numbers',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: accent),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...[
                      ('0897 8675 6453 3421', 'Visa — Success'),
                      ('2518 5302 1465 1551', 'Mastercard — Success'),
                      ('5414 1561 3081 9131', 'Declined'),
                      ('1111 1111 1111 1111', 'Insufficient Funds'),
                    ].map((e) => Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Row(
                            children: [
                              Text(
                                e.$1,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontFamily: 'monospace',
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withOpacity(0.7)),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                e.$2,
                                style: TextStyle(
                                    fontSize: 11, color: subtleText),
                              ),
                            ],
                          ),
                        )),
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Use any future date for expiry, any 3 digits for CVC.',
                        style: TextStyle(fontSize: 11, color: subtleText),
                      ),
                    ),
                  ],
                ),
              ),

              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: Colors.red.withOpacity(0.2), width: 1),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline,
                          size: 16, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                              color: Colors.red, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _processPayment,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Pay ₱${cart.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 15),
                        ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Subwidgets ──────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 13,
        letterSpacing: 0.4,
        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
      ),
    );
  }
}

class _CardholderField extends StatelessWidget {
  final TextEditingController controller;
  const _CardholderField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      textCapitalization: TextCapitalization.words,
      decoration: const InputDecoration(
        hintText: 'Cardholder Name',
        prefixIcon: Icon(Icons.person_outline, size: 18),
      ),
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Enter cardholder name';
        return null;
      },
    );
  }
}

class _CardNumberField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _CardNumberField(
      {required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(16),
      ],
      decoration: const InputDecoration(
        hintText: 'Card Number',
        prefixIcon: Icon(Icons.credit_card_outlined, size: 18),
      ),
      validator: (v) {
        if (v == null || v.replaceAll(' ', '').length < 16) {
          return 'Enter a valid 16-digit card number';
        }
        return null;
      },
    );
  }
}

class _ExpField extends StatelessWidget {
  final TextEditingController controller;
  const _ExpField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(4),
        _ExpiryFormatter(),
      ],
      decoration: const InputDecoration(
        hintText: 'MM / YY',
        prefixIcon: Icon(Icons.calendar_today_outlined, size: 16),
      ),
      validator: (v) {
        if (v == null || v.isEmpty) return 'Required';
        final parts = v.split('/');
        if (parts.length != 2) return 'Use MM/YY';
        final month = int.tryParse(parts[0].trim());
        if (month == null || month < 1 || month > 12) return 'Invalid month';
        return null;
      },
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    if (text.length == 2 && oldValue.text.length == 1) {
      text = '$text / ';
    }
    return newValue.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _CvcField extends StatelessWidget {
  final TextEditingController controller;
  const _CvcField({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.number,
      obscureText: true,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      decoration: const InputDecoration(
        hintText: 'CVC',
        prefixIcon: Icon(Icons.lock_outline, size: 16),
      ),
      validator: (v) {
        if (v == null || v.length < 3) return 'Required';
        return null;
      },
    );
  }
}
