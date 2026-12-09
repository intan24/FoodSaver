import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/colors.dart';
import '../repositories/food_repository.dart';
import '../services/notification_service.dart';
import 'login_page.dart';
import 'profile_page.dart';

class SettingsPage extends StatefulWidget {
  final String userName;
  final int totalItems;
  final int expiringSoonItems;
  final ValueChanged<String>? onNameChanged;

  const SettingsPage({
    super.key,
    required this.userName,
    required this.totalItems,
    required this.expiringSoonItems,
    this.onNameChanged,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  static const Color _primaryTextColor = Color(0xFF1E293B);
  static const Color _softGreenBg = Color(0xFFEDF6F1);
  static const Color _dangerBg = Color(0xFFFBECEB);
  static const Color _dangerText = Color(0xFFD45858);

  static const List<String> _reminderOptions = ['1 Day', '2 Days', '3 Days'];
  static const List<String> _storageLocations = [
    'Shared Fridge',
    'Room Cabinet',
    'Desk',
  ];

  static const String _prefExpirationAlerts = 'settings_expiration_alerts';
  static const String _prefReminder = 'settings_remind_before';
  static const String _prefAutoRemove = 'settings_auto_remove_expired';

  static bool _cachedExpirationAlerts = true;
  static String _cachedReminder = '2 Days';
  static bool _cachedAutoRemoveExpired = false;

  bool _expirationAlerts = _cachedExpirationAlerts;
  String _selectedReminder = _cachedReminder;
  bool _autoRemoveExpired = _cachedAutoRemoveExpired;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _cachedExpirationAlerts = prefs.getBool(_prefExpirationAlerts) ?? true;
        _expirationAlerts = _cachedExpirationAlerts;
        final savedReminder = prefs.getString(_prefReminder);
        if (savedReminder != null && _reminderOptions.contains(savedReminder)) {
          _cachedReminder = savedReminder;
          _selectedReminder = savedReminder;
        }
        _cachedAutoRemoveExpired = prefs.getBool(_prefAutoRemove) ?? false;
        _autoRemoveExpired = _cachedAutoRemoveExpired;
      });
    } catch (_) {
      // Abaikan pada lingkungan test tanpa platform channel.
    }
  }

  Future<void> _saveBoolPref(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (_) {}
  }

  Future<void> _saveStringPref(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (_) {}
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProfilePage(
          userName: widget.userName,
          totalItems: widget.totalItems,
          expiringSoonItems: widget.expiringSoonItems,
          onNameChanged: widget.onNameChanged,
        ),
      ),
    );
  }

  void _showStorageLocationsDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Storage Locations',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _primaryTextColor,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _storageLocations
              .map(
                (location) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: _buildIconBox(Icons.kitchen_outlined),
                  title: Text(
                    location,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: _primaryTextColor,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Close',
              style: TextStyle(
                color: kPrimaryGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Log Out',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: _primaryTextColor,
          ),
        ),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (Route<dynamic> route) => false,
              );
            },
            child: const Text(
              'Log Out',
              style: TextStyle(
                color: _dangerText,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconBox(IconData icon) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: _softGreenBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 20, color: kPrimaryGreen),
    );
  }

  Widget _buildSectionCard(List<Widget> children) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: children,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: _primaryTextColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Manage your preferences and notifications.',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionCard([
            SwitchListTile(
              value: _expirationAlerts,
              onChanged: (value) {
                _cachedExpirationAlerts = value;
                setState(() => _expirationAlerts = value);
                _saveBoolPref(_prefExpirationAlerts, value);
              },
              activeThumbColor: Colors.white,
              activeTrackColor: kPrimaryGreen,
              secondary: _buildIconBox(Icons.notifications_none),
              title: const Text(
                'Expiration Alerts',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _primaryTextColor,
                ),
              ),
              subtitle: Text(
                'Get notified before food expires',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
              ),
            ),
            Divider(height: 1, color: Colors.grey.shade200),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Remind Me Before',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _primaryTextColor,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: _reminderOptions.map((option) {
                      final isSelected = _selectedReminder == option;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () {
                            _cachedReminder = option;
                            setState(() => _selectedReminder = option);
                            _saveStringPref(_prefReminder, option);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? kPrimaryGreen
                                  : const Color(0xFFF8F9FA),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              option,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.grey.shade600,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Pengingat dikirim pukul '
                    '${NotificationService.reminderHour.toString().padLeft(2, '0')}.'
                    '${NotificationService.reminderMinute.toString().padLeft(2, '0')} '
                    'pada hari yang dipilih',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard([
            ListTile(
              onTap: _showStorageLocationsDialog,
              leading: _buildIconBox(Icons.inventory_2_outlined),
              title: const Text(
                'Storage Locations',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _primaryTextColor,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${_storageLocations.length} Places',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade500,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right, color: Colors.grey.shade400),
                ],
              ),
            ),
            Divider(height: 1, color: Colors.grey.shade200),
            SwitchListTile(
              value: _autoRemoveExpired,
              onChanged: (value) {
                _cachedAutoRemoveExpired = value;
                setState(() => _autoRemoveExpired = value);
                _saveBoolPref(_prefAutoRemove, value);
              },
              activeThumbColor: Colors.white,
              activeTrackColor: kPrimaryGreen,
              secondary: _buildIconBox(Icons.auto_delete_outlined),
              title: const Text(
                'Auto-Remove Expired',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _primaryTextColor,
                ),
              ),
              subtitle: Text(
                'Clear items after expiration date',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          _buildSectionCard([
            ListTile(
              onTap: _openProfile,
              leading: _buildIconBox(Icons.person_outline),
              title: const Text(
                'View Profile',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _primaryTextColor,
                ),
              ),
              trailing: Icon(Icons.chevron_right, color: Colors.grey.shade400),
            ),
            Divider(height: 1, color: Colors.grey.shade200),
            ListTile(
              leading: _buildIconBox(Icons.info_outline),
              title: const Text(
                'App Version',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: _primaryTextColor,
                ),
              ),
              trailing: Text(
                '1.0.0',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade500,
                ),
              ),
            ),
            if (kDebugMode) ...[
              Divider(height: 1, color: Colors.grey.shade200),
              ListTile(
                onTap: () async {
                  final scheduled = await FoodRepository.instance
                      .scheduleDebugTestNotification();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          scheduled
                              ? 'Notifikasi uji dijadwalkan untuk 1 menit dari sekarang.'
                              : 'Izin notifikasi ditolak.',
                        ),
                      ),
                    );
                },
                leading: _buildIconBox(Icons.notifications_active_outlined),
                title: const Text(
                  'Test Notification (Debug)',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: _primaryTextColor,
                  ),
                ),
                subtitle: Text(
                  'Kirim notifikasi uji 1 menit lagi',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                ),
                trailing: Icon(Icons.chevron_right, color: Colors.grey.shade400),
              ),
            ],
          ]),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              onPressed: _showLogoutDialog,
              icon: const Icon(Icons.logout, color: _dangerText, size: 20),
              label: const Text(
                'Log Out',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: _dangerText,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _dangerBg,
                foregroundColor: _dangerText,
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
