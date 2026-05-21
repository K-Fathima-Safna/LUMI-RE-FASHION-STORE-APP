import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import '../product_screens.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _idx = 0;
  final List<CartItem> _cart = [];

  void _addToCart(Product p, String size) {
    setState(() {
      final existing = _cart.where(
          (i) => i.product.id == p.id && i.selectedSize == size).firstOrNull;
      if (existing != null) {
        existing.quantity++;
      } else {
        _cart.add(CartItem(product: p, selectedSize: size));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${p.name} added to cart')),
    );
  }

  int get _cartCount => _cart.fold(0, (s, i) => s + i.quantity);

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(cartCount: _cartCount, onAddToCart: _addToCart, onNavigateToShop: () => setState(() => _idx = 1)),
      ProductListingScreen(onAddToCart: _addToCart),
      CartScreen(cartItems: _cart, onCartChanged: () => setState(() {})),
      ProfileScreen(onAddToCart: _addToCart),
    ];

    return Scaffold(
        body: IndexedStack(index: _idx, children: screens),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
          ),
          child: BottomNavigationBar(
            currentIndex: _idx,
            onTap: (i) => setState(() => _idx = i),
            items: [
              const BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home_rounded),
                  label: 'Home'),
              const BottomNavigationBarItem(
                  icon: Icon(Icons.grid_view_outlined),
                  activeIcon: Icon(Icons.grid_view_rounded),
                  label: 'Shop'),
              BottomNavigationBarItem(
                icon: Badge(
                  isLabelVisible: _cartCount > 0,
                  label: Text('$_cartCount'),
                  backgroundColor: AppColors.coral,
                  child: const Icon(Icons.shopping_bag_outlined),
                ),
                activeIcon: const Icon(Icons.shopping_bag_rounded),
                label: 'Cart',
              ),
              const BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline),
                  activeIcon: Icon(Icons.person_rounded),
                  label: 'Profile'),
            ],
          ),
        ),
      );
  }
}