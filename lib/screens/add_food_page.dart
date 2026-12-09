import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:flutter_application_1/constants/colors.dart';
import 'package:flutter_application_1/models/food_item.dart';
import 'package:flutter_application_1/widgets/app_logo.dart';
import 'package:flutter_application_1/widgets/category_icon_tile.dart';
import 'package:flutter_application_1/widgets/primary_button.dart';
import 'package:flutter_application_1/widgets/storage_chip.dart';

/// Ikon kategori yang bisa dipilih di form.
class _FoodCategory {
  final String emoji;
  final String label;

  const _FoodCategory(this.emoji, this.label);
}

const List<_FoodCategory> _categories = [
  _FoodCategory('🥦', 'Vegetables'),
  _FoodCategory('🥩', 'Meat'),
  _FoodCategory('🐟', 'Seafood'),
  _FoodCategory('🥛', 'Dairy'),
  _FoodCategory('🍞', 'Bakery'),
];

/// Sama dengan chip filter di dashboard.
const List<String> _storageOptions = ['Shared Fridge', 'Room Cabinet', 'Desk'];

class AddFoodPage extends StatefulWidget {
  /// Kalau diisi, form dibuka dalam mode edit dengan data yang sudah ada.
  final FoodItem? initialItem;

  const AddFoodPage({super.key, this.initialItem});

  @override
  State<AddFoodPage> createState() => _AddFoodPageState();
}

class _AddFoodPageState extends State<AddFoodPage> {
  static const int _defaultCategoryIndex = 0;
  static const int _defaultExpiryDays = 7;

  late final TextEditingController _nameController;
  late final TextEditingController _dateController;

  int _selectedCategory = _defaultCategoryIndex;
  late String _selectedStorage;
  late DateTime _expiry;
  bool _nameHasError = false;

  @override
  void initState() {
    super.initState();
    final FoodItem? item = widget.initialItem;

    _nameController = TextEditingController(text: item?.name ?? '');

    final DateTime now = DateTime.now();
    _expiry =
        item?.expiry ??
        DateTime(now.year, now.month, now.day).add(
          const Duration(days: _defaultExpiryDays),
        );
    _dateController = TextEditingController(text: _formatDate(_expiry));

    _selectedStorage = (item != null && _storageOptions.contains(item.location))
        ? item.location
        : _storageOptions.first;

    if (item != null) {
      final int index = _categories.indexWhere((c) => c.emoji == item.emoji);
      if (index >= 0) _selectedCategory = index;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) => DateFormat('MMM d, y').format(date);

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime firstDate = DateTime(now.year - 1);
    final DateTime lastDate = DateTime(now.year + 5);
    final DateTime initialDate = _expiry.isBefore(firstDate)
        ? firstDate
        : (_expiry.isAfter(lastDate) ? lastDate : _expiry);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: kPrimaryGreen,
            ).copyWith(primary: kPrimaryGreen),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked == null) return;

    setState(() {
      _expiry = picked;
      _dateController.text = _formatDate(picked);
    });
  }

  void _handleSave() {
    final String name = _nameController.text.trim();

    if (name.isEmpty) {
      setState(() => _nameHasError = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Food name cannot be empty'),
          backgroundColor: kDanger,
        ),
      );
      return;
    }

    final FoodItem item = FoodItem(
      name: name,
      location: _selectedStorage,
      expiry: _expiry,
      emoji: _categories[_selectedCategory].emoji,
    );

    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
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
          'Add Food',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: kDarkGreen,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check, color: kPrimaryGreen, size: 26),
            tooltip: 'Save',
            onPressed: _handleSave,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: SizedBox(width: 64, height: 64, child: buildAppLogo()),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Keep track, waste less.',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: kDarkGreen,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add your food and choose an icon to make it easy to find.',
                    style: TextStyle(
                      fontSize: 13,
                      color: kGreyText,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const _SectionLabel('Food Name'),
                  const SizedBox(height: 8),
                  _buildNameField(),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      _SectionLabel('Category Icon'),
                      Text(
                        'Tap to choose',
                        style: TextStyle(fontSize: 12, color: kGreyText),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      for (int i = 0; i < _categories.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: CategoryIconTile(
                            emoji: _categories[i].emoji,
                            label: _categories[i].label,
                            selected: _selectedCategory == i,
                            onTap: () =>
                                setState(() => _selectedCategory = i),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${_categories[_selectedCategory].label} selected',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: kPrimaryGreen,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const _SectionLabel('Storage Location'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final String option in _storageOptions)
                        StorageChip(
                          label: option,
                          selected: _selectedStorage == option,
                          onTap: () =>
                              setState(() => _selectedStorage = option),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const _SectionLabel('Expiration Date'),
                  const SizedBox(height: 8),
                  _buildDateField(),
                  const SizedBox(height: 8),
                  const Text(
                    "Use the date on your food's packaging.",
                    style: TextStyle(fontSize: 12, color: kGreyText),
                  ),
                  const SizedBox(height: 32),
                  PrimaryButton(label: 'Save Food', onPressed: _handleSave),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextField(
      controller: _nameController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      onChanged: (_) {
        if (_nameHasError) setState(() => _nameHasError = false);
      },
      decoration: InputDecoration(
        hintText: 'e.g. Vegetables',
        hintStyle: TextStyle(color: Colors.grey.shade400),
        errorText: _nameHasError ? 'Food name cannot be empty' : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        enabledBorder: _fieldBorder(kBorderGrey),
        focusedBorder: _fieldBorder(kPrimaryGreen, width: 1.5),
        errorBorder: _fieldBorder(kDanger),
        focusedErrorBorder: _fieldBorder(kDanger, width: 1.5),
      ),
    );
  }

  Widget _buildDateField() {
    return TextField(
      controller: _dateController,
      readOnly: true,
      enableInteractiveSelection: false,
      onTap: _pickDate,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: kDarkGreen,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        suffixIcon: const Icon(
          Icons.calendar_today_outlined,
          size: 20,
          color: kPrimaryGreen,
        ),
        enabledBorder: _fieldBorder(kBorderGrey),
        focusedBorder: _fieldBorder(kPrimaryGreen, width: 1.5),
      ),
    );
  }

  OutlineInputBorder _fieldBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: kDarkGreen,
      ),
    );
  }
}
