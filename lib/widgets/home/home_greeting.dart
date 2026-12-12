import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';

/// "مرحبا، يوسف" and the delivery address under it.
/// Used as the title of Home's transparent AppBar.
///
/// Tapping the address (or its arrow) opens a BottomSheet with the saved
/// addresses; choosing one changes the address shown (setState).
class HomeGreeting extends StatefulWidget {
  const HomeGreeting({super.key});

  @override
  State<HomeGreeting> createState() => _HomeGreetingState();
}

class _HomeGreetingState extends State<HomeGreeting> {
  static const List<String> _addresses = [
    'ريحانة بنت زيد، حي العارض، الرياض',
    'طريق الملك فهد، حي العليا، الرياض',
    'شارع التحلية، حي الروضة، جدة',
  ];

  int _selected = 0;

  Future<void> _chooseAddress() async {
    // showModalBottomSheet returns the value given to Navigator.pop
    final chosen = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) =>
          _AddressSheet(addresses: _addresses, selected: _selected),
    );
    if (chosen != null) {
      setState(() {
        _selected = chosen;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'مرحبا، يوسف',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: _chooseAddress,
          child: Row(
            children: [
              Image.asset(
                'assets/images/icons/Address.png',
                width: 24,
                height: 24,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _addresses[_selected],
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
              Image.asset(
                'assets/images/icons/Caret_Down.png',
                width: 24,
                height: 24,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The content of the BottomSheet: a title and one row per address.
/// Tapping a row closes the sheet and sends back its index.
class _AddressSheet extends StatelessWidget {
  final List<String> addresses;
  final int selected;

  const _AddressSheet({required this.addresses, required this.selected});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Small grey handle at the top of the sheet
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'اختر عنوان التوصيل',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            for (int i = 0; i < addresses.length; i++)
              _buildAddressTile(context, i),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressTile(BuildContext context, int index) {
    final isSelected = index == selected;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primarySoft : AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
      ),
      child: ListTile(
        onTap: () => Navigator.pop(context, index),
        leading: const Icon(
          Icons.location_on_outlined,
          color: AppColors.primary,
        ),
        title: Text(
          addresses[index],
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: AppColors.primary)
            : null,
      ),
    );
  }
}
