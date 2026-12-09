import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../services/auth_service.dart';

class ProfilePage extends StatefulWidget {
  final String userName;
  final int totalItems;
  final int expiringSoonItems;
  final String? email;
  final String defaultStorage;
  final ValueChanged<String>? onNameChanged;

  const ProfilePage({
    super.key,
    required this.userName,
    required this.totalItems,
    required this.expiringSoonItems,
    this.email,
    this.defaultStorage = 'Shared Fridge',
    this.onNameChanged,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static const Color _primaryTextColor = Color(0xFF1E293B);
  static const Color _softGreenAvatar = Color(0xFFEDF6F1);
  static const Color _softGreenCard = Color(0xFFF0F7F3);

  late String _currentName;

  @override
  void initState() {
    super.initState();
    _currentName = widget.userName;
  }

  String get _displayEmail {
    if (widget.email != null && widget.email!.trim().isNotEmpty) {
      return widget.email!.trim();
    }
    final registeredEmail = AuthService.instance.currentUserEmail;
    if (registeredEmail != null && registeredEmail.trim().isNotEmpty) {
      return registeredEmail.trim();
    }
    final sanitized = _currentName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '');
    final prefix = sanitized.isEmpty ? 'user' : sanitized;
    return '$prefix@example.com';
  }

  Future<void> _showEditNameDialog() async {
    final updatedName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => _EditNameDialog(initialName: _currentName),
    );

    if (!mounted || updatedName == null || updatedName.isEmpty) return;

    setState(() {
      _currentName = updatedName;
    });
    widget.onNameChanged?.call(updatedName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primaryTextColor),
          onPressed: () => Navigator.of(context).pop(_currentName),
        ),
        title: const Text(
          'Profile',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _primaryTextColor,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              const CircleAvatar(
                radius: 48,
                backgroundColor: _softGreenAvatar,
                child: Icon(
                  Icons.person_outline,
                  size: 48,
                  color: kPrimaryGreen,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _currentName,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _primaryTextColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _displayEmail,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: _SummaryStatCard(
                      value: '${widget.totalItems}',
                      label: 'Total Items',
                      backgroundColor: _softGreenCard,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryStatCard(
                      value: '${widget.expiringSoonItems}',
                      label: 'Expiring Soon',
                      backgroundColor: _softGreenCard,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    _ProfileInfoTile(
                      icon: Icons.person_outline,
                      label: 'Full Name',
                      value: _currentName,
                    ),
                    Divider(height: 1, color: Colors.grey.shade200),
                    _ProfileInfoTile(
                      icon: Icons.email_outlined,
                      label: 'Email Address',
                      value: _displayEmail,
                    ),
                    Divider(height: 1, color: Colors.grey.shade200),
                    _ProfileInfoTile(
                      icon: Icons.kitchen_outlined,
                      label: 'Default Storage',
                      value: widget.defaultStorage,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _showEditNameDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Edit Name',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color backgroundColor;

  const _SummaryStatCard({
    required this.value,
    required this.label,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFEDF6F1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: kPrimaryGreen),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E293B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  final String initialName;

  const _EditNameDialog({required this.initialName});

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'Edit Name',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF1E293B),
        ),
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          hintText: 'Enter your name',
          filled: true,
          fillColor: kBgColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: kPrimaryGreen, width: 1.5),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            'Cancel',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ),
        ElevatedButton(
          onPressed: () {
            final trimmed = _controller.text.trim();
            if (trimmed.isNotEmpty) {
              Navigator.of(context).pop(trimmed);
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimaryGreen,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
