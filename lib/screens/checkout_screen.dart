import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'main_shell.dart';
import '../services/order_service.dart';
class CheckoutScreen extends StatefulWidget {
  final List<CartItem> cartItems;
  final double total;
  final VoidCallback onOrderPlaced;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.total,
    required this.onOrderPlaced,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _step = 0;
  bool _isPlacingOrder = false;
  final _deliveryKey = GlobalKey<FormState>();

  final _name = TextEditingController(text: 'Katheer Safna');
  final _phone = TextEditingController(text: '+94 77 55 69 659');
  final _addr1 = TextEditingController();
  final _addr2 = TextEditingController();
  final _city = TextEditingController();
  final _postal = TextEditingController();

  String _payment = 'Card';

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _addr1.dispose();
    _addr2.dispose();
    _city.dispose();
    _postal.dispose();
    super.dispose();
  }

  void _showSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Rd.card)),
        child: Padding(
          padding: const EdgeInsets.all(Sp.xxl),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                  color: AppColors.blushBg, shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border)),
              child: const Icon(Icons.check_rounded, color: AppColors.sage, size: 32),
            ),
            const SizedBox(height: 16),
            Text('Order placed!', style: AppTextStyles.h1),
            const SizedBox(height: 8),
            Text(
              'Your order is confirmed.\nThank you for choosing LUMIÈRE.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: AppColors.mocha),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Back to Home',
              onPressed: () {
                widget.onOrderPlaced();
                Navigator.of(context).popUntil((route) => route.isFirst);
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const MainShell()),
                );
              },
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.white,
    appBar: AppBar(title: const Text('Checkout')),
    body: Column(children: [
      _StepBar(current: _step),
      const AppDivider(),
      Expanded(child: IndexedStack(index: _step, children: [
        _delivery(),
        _paymentStep(),
        _review(),
      ])),
      _bottomBar(),
    ]),
  );

  Widget _delivery() => SingleChildScrollView(
    padding: const EdgeInsets.all(Sp.page),
    child: Form(
      key: _deliveryKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Delivery Details', style: AppTextStyles.h2),
        const SizedBox(height: 16),
        _tf(_name, 'Full name', Icons.person_outline),
        const SizedBox(height: 12),
        _tf(_phone, 'Phone', Icons.phone_outlined, kb: TextInputType.phone),
        const SizedBox(height: 12),
        _tf(_addr1, 'Address line 1', Icons.home_outlined),
        const SizedBox(height: 12),
        _tf(_addr2, 'Address line 2 (optional)', Icons.home_outlined, req: false),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _tf(_city, 'City', Icons.location_city_outlined)),
          const SizedBox(width: 12),
          SizedBox(width: 110, child: _tf(_postal, 'Postal code', Icons.markunread_mailbox_outlined)),
        ]),
        const SizedBox(height: 20),
        Text('Delivery options', style: AppTextStyles.h3),
        const SizedBox(height: 10),
        _DeliveryOption('Standard delivery', '3–5 business days', 'LKR 350', true),
        _DeliveryOption('Express delivery', '1–2 business days', 'LKR 700', false),
      ]),
    ),
  );

  Widget _paymentStep() => SingleChildScrollView(
    padding: const EdgeInsets.all(Sp.page),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Payment Method', style: AppTextStyles.h2),
      const SizedBox(height: 16),
      _PayOpt(Icons.credit_card_outlined, 'Credit / Debit Card', _payment == 'Card', () => setState(() => _payment = 'Card')),
      _PayOpt(Icons.delivery_dining_outlined, 'Cash on Delivery', _payment == 'COD', () => setState(() => _payment = 'COD')),
      _PayOpt(Icons.account_balance_outlined, 'Bank Transfer', _payment == 'Bank', () => setState(() => _payment = 'Bank')),
      if (_payment == 'Card') ...[
        const SizedBox(height: 20),
        Text('Card details', style: AppTextStyles.h3),
        const SizedBox(height: 12),
        TextFormField(decoration: const InputDecoration(labelText: 'Card number',
            prefixIcon: Icon(Icons.credit_card, color: AppColors.mocha, size: 18))),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: TextFormField(decoration: const InputDecoration(labelText: 'Expiry'))),
          const SizedBox(width: 12),
          SizedBox(width: 100, child: TextFormField(
              decoration: const InputDecoration(labelText: 'CVV'), obscureText: true)),
        ]),
        const SizedBox(height: 12),
        TextFormField(decoration: const InputDecoration(labelText: 'Cardholder name')),
      ],
    ]),
  );

  Widget _review() => SingleChildScrollView(
    padding: const EdgeInsets.all(Sp.page),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Order Review', style: AppTextStyles.h2),
      const SizedBox(height: 16),
      Text('Items', style: AppTextStyles.h3),
      const SizedBox(height: 8),
      ...widget.cartItems.map((item) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(child: Text(
              '${item.product.name} × ${item.quantity}  (${item.selectedSize})',
              style: AppTextStyles.body)),
          Text('LKR ${item.totalPrice.toStringAsFixed(0)}', style: AppTextStyles.body),
        ]),
      )),
      const SizedBox(height: 16),
      const AppDivider(),
      const SizedBox(height: 16),
      Text('Delivery', style: AppTextStyles.h3),
      const SizedBox(height: 6),
      Text('Katheer Safna  ·  Standard Delivery',
          style: AppTextStyles.body.copyWith(color: AppColors.mocha)),
      const SizedBox(height: 16),
      Text('Payment', style: AppTextStyles.h3),
      const SizedBox(height: 6),
      Text(_payment, style: AppTextStyles.body.copyWith(color: AppColors.mocha)),
      const SizedBox(height: 16),
      const AppDivider(),
      const SizedBox(height: 16),
      BlushCard(child: Column(children: [
        _sRow('Subtotal', 'LKR ${(widget.total - 350).toStringAsFixed(0)}'),
        const SizedBox(height: 6),
        _sRow('Delivery', 'LKR 350'),
        const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: AppDivider()),
        _sRow('Total', 'LKR ${widget.total.toStringAsFixed(0)}', bold: true),
      ])),
    ]),
  );

  Widget _sRow(String l, String v, {bool bold = false}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(l, style: bold ? AppTextStyles.h3 : AppTextStyles.body.copyWith(color: AppColors.mocha)),
      Text(v, style: bold ? AppTextStyles.price : AppTextStyles.body),
    ],
  );

  Widget _bottomBar() => Container(
    padding: const EdgeInsets.all(Sp.page),
    decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5))),
    child: Row(children: [
      if (_step > 0) ...[
        Expanded(child: SecondaryButton(label: 'Back',
            onPressed: _isPlacingOrder ? () {} : () => setState(() => _step--))),
        const SizedBox(width: 12),
      ],
      Expanded(flex: 2, child: _isPlacingOrder 
        ? const Center(child: CircularProgressIndicator()) 
        : PrimaryButton(
        label: _step == 2 ? 'Place Order' : 'Continue',
        onPressed: () async {
          if (_step == 0 && !(_deliveryKey.currentState?.validate() ?? false)) return;
          if (_step == 2) {
            setState(() => _isPlacingOrder = true);
            try {
              final order = OrderModel(
                name: _name.text,
                phone: _phone.text,
                addressLine1: _addr1.text,
                addressLine2: _addr2.text,
                city: _city.text,
                postalCode: _postal.text,
                paymentMethod: _payment,
                items: widget.cartItems,
                totalAmount: widget.total,
              );
              await OrderService().placeOrder(order);
              if (mounted) {
                setState(() => _isPlacingOrder = false);
                _showSuccess();
              }
            } catch (e) {
              if (mounted) {
                setState(() => _isPlacingOrder = false);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to place order: $e')),
                );
              }
            }
          } else {
            setState(() => _step++);
          }
        },
      )),
    ]),
  );

  TextFormField _tf(TextEditingController c, String label, IconData icon,
      {TextInputType kb = TextInputType.text, bool req = true}) =>
      TextFormField(
        controller: c,
        keyboardType: kb,
        decoration: InputDecoration(labelText: label,
            prefixIcon: Icon(icon, color: AppColors.mocha, size: 18)),
        validator: req ? (v) => (v == null || v.isEmpty) ? 'Required' : null : null,
      );
}

class _StepBar extends StatelessWidget {
  final int current;
  const _StepBar({required this.current});

  @override
  Widget build(BuildContext context) {
    const steps = ['Delivery', 'Payment', 'Review'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: List.generate(steps.length * 2 - 1, (i) {
          if (i.isOdd) return Expanded(
            child: Container(height: 0.5,
              color: i ~/ 2 < current ? AppColors.coral : AppColors.border),
          );
          final si = i ~/ 2;
          final done = si < current;
          final cur = si == current;
          return GestureDetector(
            child: Column(children: [
              Container(
                width: 26, height: 26,
                decoration: BoxDecoration(
                  color: done || cur ? AppColors.espresso : AppColors.blushBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: done || cur ? AppColors.espresso : AppColors.border),
                ),
                child: Center(child: done
                    ? const Icon(Icons.check_rounded, size: 13, color: AppColors.blushBg)
                    : Text('${si + 1}', style: TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600,
                        color: cur ? AppColors.blushBg : AppColors.mocha))),
              ),
              const SizedBox(height: 3),
              Text(steps[si], style: TextStyle(
                  fontSize: 9,
                  fontWeight: cur ? FontWeight.w600 : FontWeight.w400,
                  color: cur ? AppColors.espresso : AppColors.mocha)),
            ]),
          );
        }),
      ),
    );
  }
}

class _DeliveryOption extends StatelessWidget {
  final String title, sub, price;
  final bool selected;
  const _DeliveryOption(this.title, this.sub, this.price, this.selected);

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: selected ? AppColors.blushBg : AppColors.white,
      borderRadius: BorderRadius.circular(Rd.input),
      border: Border.all(color: selected ? AppColors.espresso : AppColors.border,
          width: selected ? 1 : 0.5),
    ),
    child: Row(children: [
      Icon(Icons.local_shipping_outlined,
          color: selected ? AppColors.espresso : AppColors.mocha, size: 18),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: AppTextStyles.h3),
        Text(sub, style: AppTextStyles.caption),
      ])),
      Text(price, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500)),
    ]),
  );
}

class _PayOpt extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool sel;
  final VoidCallback onTap;
  const _PayOpt(this.icon, this.label, this.sel, this.onTap);

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: sel ? AppColors.blushBg : AppColors.white,
        borderRadius: BorderRadius.circular(Rd.input),
        border: Border.all(color: sel ? AppColors.espresso : AppColors.border,
            width: sel ? 1 : 0.5),
      ),
      child: Row(children: [
        Icon(icon, color: sel ? AppColors.espresso : AppColors.mocha, size: 20),
        const SizedBox(width: 14),
        Expanded(child: Text(label, style: AppTextStyles.body)),
        Icon(sel ? Icons.radio_button_checked : Icons.radio_button_unchecked,
            color: sel ? AppColors.coral : AppColors.border, size: 18),
      ]),
    ),
  );
}