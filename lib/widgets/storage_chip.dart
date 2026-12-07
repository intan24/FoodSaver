import 'package:flutter/material.dart';

import 'package:flutter_application_1/constants/colors.dart';

/// Chip pilihan lokasi penyimpanan (single selection).
class StorageChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const StorageChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(999);

    return Material(
      color: selected ? kPrimaryGreen : kLightGreen,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: selected ? kPrimaryGreen : kBorderGrey,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              color: selected ? Colors.white : kGreyText,
            ),
          ),
        ),
      ),
    );
  }
}
