import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      _FAQ('How can I track my order?', 'You can check your order status under Profile > Order History.'),
      _FAQ('What is the return policy?', 'We offer a flexible 14-day return policy for unused products with original tags.'),
      _FAQ('How long does delivery take?', 'Delivery usually takes 2-4 business days depending on your location.'),
      _FAQ('Which payment methods are accepted?', 'We accept Card payments and Cash on Delivery (COD).'),
    ];

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.espresso),
        titleTextStyle: AppTextStyles.h2.copyWith(color: AppColors.espresso),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Sp.page),
        children: [
          Text('Frequently Asked Questions', style: AppTextStyles.h2),
          const SizedBox(height: 12),
          ...faqs.map((faq) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppColors.blushBg,
                  borderRadius: BorderRadius.circular(Rd.card),
                  border: Border.all(color: AppColors.border, width: 0.5),
                ),
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    title: Text(faq.q, style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.w600)),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    iconColor: AppColors.coral,
                    collapsedIconColor: AppColors.mocha,
                    children: [
                      Text(faq.a, style: AppTextStyles.body.copyWith(color: AppColors.mocha)),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 24),
          Text('Still need help?', style: AppTextStyles.h2),
          const SizedBox(height: 12),
          _contactTile(Icons.email_outlined, 'Email Support', 'support@lumiere.com'),
          const SizedBox(height: 12),
          _contactTile(Icons.phone_outlined, 'Call Support', '+94 11 234 5678'),
        ],
      ),
    );
  }

  Widget _contactTile(IconData icon, String title, String val) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(Rd.card),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(color: AppColors.blushBg, shape: BoxShape.circle),
            child: Icon(icon, color: AppColors.coral, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.caption),
                Text(val, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.mocha),
        ],
      ),
    );
  }
}

class _FAQ {
  final String q, a;
  _FAQ(this.q, this.a);
}
