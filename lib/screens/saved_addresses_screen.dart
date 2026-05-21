import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SavedAddressesScreen extends StatelessWidget {
  const SavedAddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: const Text('Saved Addresses'),
        backgroundColor: AppColors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.espresso),
        titleTextStyle: AppTextStyles.h2.copyWith(color: AppColors.espresso),
      ),
      body: ListView(
        padding: const EdgeInsets.all(Sp.page),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.blushBg,
              borderRadius: BorderRadius.circular(Rd.card),
              border: Border.all(color: AppColors.coral),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Home', style: AppTextStyles.h3),
                    const Icon(Icons.check_circle, color: AppColors.coral, size: 20),
                  ],
                ),
                const SizedBox(height: 8),
                const Text('Katheer Safna', style: AppTextStyles.body),
                const Text('+94 77 55 69 659', style: AppTextStyles.body),
                const Text('123 Fashion Street', style: AppTextStyles.body),
                const Text('Colombo 00300, Sri Lanka', style: AppTextStyles.body),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add address not implemented yet')));
            },
            icon: const Icon(Icons.add),
            label: const Text('Add New Address'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.espresso,
              side: const BorderSide(color: AppColors.border),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Rd.pill)),
            ),
          ),
        ],
      ),
    );
  }
}
