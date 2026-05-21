import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';
import 'auth/login_screen.dart';
import 'order_history_screen.dart';
import 'saved_addresses_screen.dart';
import 'wishlist_screen.dart';
import 'notifications_settings_screen.dart';
import 'change_password_screen.dart';
import 'help_support_screen.dart';

class ProfileScreen extends StatelessWidget {
  final void Function(Product, String)? onAddToCart;
  const ProfileScreen({super.key, this.onAddToCart});

  String _getInitials(String name) {
    if (name.isEmpty) return '??';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  Widget _buildContent(BuildContext context, String name, String email, String phone, String initials) {
    return SingleChildScrollView(
      child: Column(children: [
        _Header(name: name, email: email, initials: initials),
        _Section(title: 'ACCOUNT', items: [
          _Item(Icons.person_outline, 'Edit Profile', () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const EditProfileScreen()))),
          _Item(Icons.shopping_bag_outlined, 'Order History', () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OrderHistoryScreen()))),
          _Item(Icons.location_on_outlined, 'Saved Addresses', () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SavedAddressesScreen()))),
          _Item(Icons.favorite_border_rounded, 'Wishlist', () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => WishlistScreen(onAddToCart: onAddToCart)))),
        ]),
        _Section(title: 'SETTINGS', items: [
          _Item(Icons.notifications_none_rounded, 'Notifications', () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationsSettingsScreen()))),
          _Item(Icons.lock_outline, 'Change Password', () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ChangePasswordScreen()))),
          _Item(Icons.help_outline, 'Help & Support', () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HelpSupportScreen()))),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(Sp.page, 8, Sp.page, 32),
          child: ElevatedButton.icon(
            icon: const Icon(Icons.logout_rounded, size: 16),
            label: const Text('Sign Out'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFDE8E8),
              foregroundColor: AppColors.roseError,
              shape: const StadiumBorder(),
              minimumSize: const Size(double.infinity, 48),
              elevation: 0,
              textStyle: AppTextStyles.button,
            ),
            onPressed: () => showDialog(
              context: context,
              builder: (_) => AlertDialog(
                title: const Text('Sign out?'),
                content: const Text('Are you sure you want to sign out?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                  TextButton(
                    onPressed: () async {
                      await FirebaseAuth.instance.signOut();
                      if (context.mounted) {
                        Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
                      }
                    },
                    child: const Text('Sign Out',
                        style: TextStyle(color: AppColors.roseError)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, authSnapshot) {
          final user = authSnapshot.data;
          if (user == null) {
            return _buildContent(context, 'Katheer Safna', 'katheersafna@gmail.com', '+94 77 55 69 659', 'KS');
          }
          return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots(),
            builder: (context, userSnapshot) {
              String name = 'Katheer Safna';
              String email = user.email ?? 'katheersafna@gmail.com';
              String phone = '+94 77 55 69 659';
              String initials = 'KS';

              if (userSnapshot.hasData && userSnapshot.data!.exists) {
                final data = userSnapshot.data!.data();
                if (data != null) {
                  name = data['name'] ?? name;
                  email = data['email'] ?? email;
                  phone = data['phone'] ?? phone;
                  initials = _getInitials(name);
                }
              }

              return _buildContent(context, name, email, phone, initials);
            },
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String name, email, initials;
  const _Header({required this.name, required this.email, required this.initials});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.fromLTRB(
        Sp.page, MediaQuery.of(context).padding.top + 20, Sp.page, 24),
    color: AppColors.blushBg,
    child: Column(children: [
      AvatarCircle(initials: initials, size: 72),
      const SizedBox(height: 12),
      Text(name, style: AppTextStyles.h1),
      const SizedBox(height: 4),
      Text(email, style: AppTextStyles.caption.copyWith(color: AppColors.coral)),
      const SizedBox(height: 18),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _Stat('8', 'Orders'),
        _divider(),
        _Stat('12', 'Wishlist'),
        _divider(),
        _Stat('5', 'Reviews'),
      ]),
    ]),
  );

  Widget _divider() => Container(
      height: 28, width: 0.5, color: AppColors.border,
      margin: const EdgeInsets.symmetric(horizontal: 24));
}

class _Stat extends StatelessWidget {
  final String value, label;
  const _Stat(this.value, this.label);

  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: AppTextStyles.h2.copyWith(color: AppColors.espresso)),
    Text(label, style: AppTextStyles.caption),
  ]);
}

class _Section extends StatelessWidget {
  final String title;
  final List<_Item> items;
  const _Section({required this.title, required this.items});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(Sp.page, 20, Sp.page, 8),
        child: Text(title,
            style: AppTextStyles.label.copyWith(letterSpacing: 1.2)),
      ),
      ...items.map((item) => ListTile(
        leading: Container(
          width: 34, height: 34,
          decoration: BoxDecoration(
              color: AppColors.blushBg,
              borderRadius: BorderRadius.circular(Rd.input),
              border: Border.all(color: AppColors.border, width: 0.5)),
          child: Icon(item.icon, size: 16, color: AppColors.espresso),
        ),
        title: Text(item.label, style: AppTextStyles.body),
        trailing: const Icon(Icons.chevron_right, color: AppColors.mocha, size: 18),
        onTap: item.onTap,
      )),
    ],
  );
}

class _Item {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Item(this.icon, this.label, this.onTap);
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _name = TextEditingController(text: 'Katheer Safna');
  final _email = TextEditingController(text: 'katheersafna@gmail.com');
  final _phone = TextEditingController(text: '+94 77 55 69 659');

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.white,
    appBar: AppBar(title: const Text('Edit Profile')),
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(Sp.page),
      child: Column(children: [
        const SizedBox(height: 12),
        Stack(children: [
          const AvatarCircle(initials: 'KS', size: 80),
          Positioned(bottom: 0, right: 0, child: Container(
            width: 26, height: 26,
            decoration: BoxDecoration(
                color: AppColors.coral, shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 2)),
            child: const Icon(Icons.camera_alt_rounded, size: 13, color: Colors.white),
          )),
        ]),
        const SizedBox(height: 28),
        TextFormField(controller: _name,
            decoration: const InputDecoration(labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline, color: AppColors.mocha, size: 18))),
        const SizedBox(height: 12),
        TextFormField(controller: _email, keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined, color: AppColors.mocha, size: 18))),
        const SizedBox(height: 12),
        TextFormField(controller: _phone, keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone',
                prefixIcon: Icon(Icons.phone_outlined, color: AppColors.mocha, size: 18))),
        const SizedBox(height: 28),
        PrimaryButton(
          label: 'Save Changes',
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile updated')));
            Navigator.pop(context);
          },
        ),
      ]),
    ),
  );
}