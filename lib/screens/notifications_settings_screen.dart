import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  State<NotificationsSettingsScreen> createState() => _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState extends State<NotificationsSettingsScreen> {
  bool _orders = true;
  bool _offers = false;
  bool _stock = true;
  bool _updates = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.espresso),
        titleTextStyle: AppTextStyles.h2.copyWith(color: AppColors.espresso),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Sp.page),
        children: [
          _tile('Order Updates', 'Receive notifications about order placement, shipping, and delivery.', _orders, (v) => setState(() => _orders = v)),
          const SizedBox(height: 12),
          _tile('Promotional Offers', 'Get notified about discount seasons, new arrivals, and special deals.', _offers, (v) => setState(() => _offers = v)),
          const SizedBox(height: 12),
          _tile('Stock Alerts', 'Get alerts when items in your wishlist or cart are back in stock.', _stock, (v) => setState(() => _stock = v)),
          const SizedBox(height: 12),
          _tile('App Updates', 'Get notified about new features and app improvements.', _updates, (v) => setState(() => _updates = v)),
        ],
      ),
    );
  }

  Widget _tile(String title, String subtitle, bool val, ValueChanged<bool> onChange) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.blushBg,
        borderRadius: BorderRadius.circular(Rd.card),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Switch(
            value: val,
            onChanged: onChange,
            activeColor: AppColors.coral,
            activeTrackColor: AppColors.blush,
            inactiveThumbColor: AppColors.mocha,
            inactiveTrackColor: AppColors.border,
          ),
        ],
      ),
    );
  }
}
