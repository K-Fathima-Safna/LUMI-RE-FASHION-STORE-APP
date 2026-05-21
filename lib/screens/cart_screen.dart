import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final List<CartItem> cartItems;
  final VoidCallback onCartChanged;

  const CartScreen({super.key, required this.cartItems, required this.onCartChanged});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const double _delivery = 350;

  double get _sub => widget.cartItems.fold(0, (s, i) => s + i.totalPrice);
  double get _total => _sub + _delivery;

  void _remove(CartItem item) {
    setState(() => widget.cartItems.remove(item));
    widget.onCartChanged();
  }

  void _qty(CartItem item, int d) {
    setState(() {
      item.quantity += d;
      if (item.quantity <= 0) widget.cartItems.remove(item);
    });
    widget.onCartChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('My Cart (${widget.cartItems.fold(0, (s, i) => s + i.quantity)})'),
      ),
      body: widget.cartItems.isEmpty ? _empty() : Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(Sp.page),
              itemCount: widget.cartItems.length,
              separatorBuilder: (_, __) => const AppDivider(),
              itemBuilder: (_, i) => _CartTile(
                item: widget.cartItems[i],
                onRemove: () => _remove(widget.cartItems[i]),
                onQty: (d) => _qty(widget.cartItems[i], d),
              ),
            ),
          ),
          _summary(context),
        ],
      ),
    );
  }

  Widget _empty() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Container(
      width: 80, height: 80,
      decoration: BoxDecoration(color: AppColors.blushBg, shape: BoxShape.circle,
          border: Border.all(color: AppColors.border)),
      child: const Icon(Icons.shopping_bag_outlined, size: 36, color: AppColors.mocha),
    ),
    const SizedBox(height: 16),
    Text('Your cart is empty', style: AppTextStyles.h2),
    const SizedBox(height: 6),
    Text('Add something beautiful', style: AppTextStyles.caption),
  ]));

  Widget _summary(BuildContext context) => Container(
    padding: const EdgeInsets.all(Sp.page),
    decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 0.5))),
    child: Column(children: [
      BlushCard(
        child: Column(children: [
          _row('Subtotal', 'LKR ${_sub.toStringAsFixed(0)}'),
          const SizedBox(height: 6),
          _row('Delivery', 'LKR ${_delivery.toStringAsFixed(0)}'),
          const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: AppDivider()),
          _row('Total', 'LKR ${_total.toStringAsFixed(0)}', bold: true),
        ]),
      ),
      const SizedBox(height: 12),
      PrimaryButton(
        label: 'Proceed to Checkout',
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => CheckoutScreen(cartItems: widget.cartItems, total: _total, onOrderPlaced: () {
            widget.cartItems.clear();
            widget.onCartChanged();
          })),
        ),
      ),
    ]),
  );

  Widget _row(String l, String v, {bool bold = false}) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(l, style: bold ? AppTextStyles.h3 : AppTextStyles.body.copyWith(color: AppColors.mocha)),
      Text(v, style: bold ? AppTextStyles.price : AppTextStyles.body),
    ],
  );
}

class _CartTile extends StatelessWidget {
  final CartItem item;
  final VoidCallback onRemove;
  final void Function(int) onQty;
  const _CartTile({required this.item, required this.onRemove, required this.onQty});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 68, height: 68,
          color: AppColors.blush.withOpacity(0.35),
          child: const Center(child: Icon(Icons.image_outlined, size: 24, color: AppColors.mocha)),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(item.product.name, style: AppTextStyles.h3, maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: 2),
        Text('Size: ${item.selectedSize}', style: AppTextStyles.caption),
        const SizedBox(height: 4),
        Text('LKR ${item.product.price.toStringAsFixed(0)}', style: AppTextStyles.price),
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        GestureDetector(
          onTap: onRemove,
          child: const Icon(Icons.close_rounded, size: 16, color: AppColors.mocha)),
        const SizedBox(height: 8),
        QuantityStepper(
          value: item.quantity,
          onIncrement: () => onQty(1),
          onDecrement: () => onQty(-1),
        ),
      ]),
    ]),
  );
}