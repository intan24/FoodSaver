import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:flutter_application_1/constants/colors.dart';
import 'package:flutter_application_1/models/food_item.dart';
import 'package:flutter_application_1/screens/add_food_page.dart';
import 'package:flutter_application_1/widgets/info_row.dart';
import 'package:flutter_application_1/widgets/outlined_action_button.dart';
import 'package:flutter_application_1/widgets/primary_button.dart';
import 'package:flutter_application_1/widgets/tip_card.dart';

/// Hasil yang dikirim balik ke dashboard lewat Navigator.pop.
const String kFoodDetailsUsed = 'used';
const String kFoodDetailsDeleted = 'deleted';

class FoodDetailsPage extends StatelessWidget {
  final FoodItem item;

  const FoodDetailsPage({super.key, required this.item});

  String get _dateLabel => DateFormat('MMM d, y').format(item.expiry);

  ({Color background, Color foreground}) get _badgeColors {
    final int days = item.daysLeft;
    if (days <= 3) return (background: kDangerBg, foreground: kDanger);
    if (days <= 7) return (background: kWarningBg, foreground: kWarning);
    return (background: kLightGreen, foreground: kPrimaryGreen);
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this item?'),
        content: Text('${item.name} will be removed from your food list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: kGreyText, fontWeight: FontWeight.w600),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Delete',
              style: TextStyle(color: kDanger, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    Navigator.of(context).pop(kFoodDetailsDeleted);
  }

  Future<void> _editFood(BuildContext context) async {
    final FoodItem? edited = await Navigator.of(context).push<FoodItem>(
      MaterialPageRoute<FoodItem>(
        builder: (context) => AddFoodPage(initialItem: item),
      ),
    );

    if (edited == null || !context.mounted) return;

    // Dashboard yang mengganti item lama dengan versi hasil edit.
    Navigator.of(context).pop(edited);
  }

  @override
  Widget build(BuildContext context) {
    final ({Color background, Color foreground}) badge = _badgeColors;

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          tooltip: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Food Details',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: kDarkGreen,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: kGreyText),
            tooltip: 'Delete',
            onPressed: () => _confirmDelete(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: kLightGreen,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.emoji,
                      style: const TextStyle(fontSize: 40),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    item.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: kDarkGreen,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.location,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: kGreyText),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: badge.background,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item.daysLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: badge.foreground,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: kBorderGrey),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        InfoRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Expiration Date',
                          value: _dateLabel,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Divider(
                            height: 1,
                            thickness: 1,
                            color: kBorderGrey,
                          ),
                        ),
                        InfoRow(
                          icon: Icons.kitchen_outlined,
                          label: 'Storage Location',
                          value: item.location,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const TipCard(
                    title: 'Make the most of it',
                    message:
                        'Store it where it stays freshest and use it before the '
                        'date on the packaging to keep it at its best.',
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Mark as Used',
                    icon: Icons.check,
                    onPressed: () => Navigator.of(context).pop(kFoodDetailsUsed),
                  ),
                  if (!item.isExpired) ...[
                    const SizedBox(height: 12),
                    OutlinedActionButton(
                      label: 'Edit Food',
                      icon: Icons.edit_outlined,
                      onPressed: () => _editFood(context),
                    ),
                  ],
                  const SizedBox(height: 12),
                  OutlinedActionButton(
                    label: 'Delete Food',
                    icon: Icons.delete_outline,
                    foregroundColor: kDanger,
                    borderColor: kDanger,
                    onPressed: () => _confirmDelete(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
