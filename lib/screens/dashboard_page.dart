import 'package:flutter/material.dart';
import '../constants/colors.dart';
import 'login_page.dart';
import 'package:flutter_application_1/models/food_item.dart';
import 'package:flutter_application_1/screens/add_food_page.dart';
import 'package:flutter_application_1/screens/food_details_page.dart';

class DashboardPage extends StatefulWidget {
  final String userName;

  const DashboardPage({super.key, required this.userName});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _bottomNavIndex = 0;
  String _activeFilter = 'All';

  static DateTime _inDays(int days) => DateTime.now().add(Duration(days: days));

  // Data contoh. Tanggalnya relatif terhadap hari ini.
  final List<FoodItem> _foodItems = [
    FoodItem(
      name: 'Whole milk',
      location: 'Shared Fridge',
      expiry: _inDays(2),
      emoji: '🥛',
    ),
    FoodItem(
      name: 'Sliced bread',
      location: 'Room Cabinet',
      expiry: _inDays(1),
      emoji: '🍞',
    ),
    FoodItem(
      name: 'Instant noodles',
      location: 'Desk',
      expiry: _inDays(8),
      emoji: '🍜',
    ),
  ];

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(); // tutup dialog
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (Route<dynamic> route) => false,
              );
            },
            child: const Text('Logout', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddFoodPage() async {
    final FoodItem? item = await Navigator.of(context).push<FoodItem>(
      MaterialPageRoute<FoodItem>(
        builder: (context) => const AddFoodPage(),
      ),
    );

    if (!mounted) return;
    if (item == null) return;

    setState(() => _foodItems.add(item));
  }

  Future<void> _openFoodDetails(FoodItem item) async {
    final Object? result = await Navigator.of(context).push<Object?>(
      MaterialPageRoute<Object?>(
        builder: (context) => FoodDetailsPage(item: item),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      final int index = _foodItems.indexOf(item);

      if (result is FoodItem) {
        // Hasil edit: ganti item lama di posisi yang sama.
        if (index == -1) {
          _foodItems.add(result);
        } else {
          _foodItems[index] = result;
        }
      } else if (result == kFoodDetailsUsed || result == kFoodDetailsDeleted) {
        _foodItems.remove(item);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredItems = _activeFilter == 'All'
        ? _foodItems
        : _foodItems.where((item) => item.location == _activeFilter).toList();
    final int itemCount = filteredItems.length;
    final String itemCountLabel =
        '$itemCount ${itemCount == 1 ? 'item' : 'items'}';

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hi, ${widget.userName}! 👋',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'A little less waste. A little more saved.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: _showLogoutDialog,
                    customBorder: const CircleBorder(),
                    child: const CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xFFEDF6F1),
                      child: Icon(Icons.person_outline, color: kPrimaryGreen),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildAlertCard(),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'Your food',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    itemCountLabel,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildChip('All'),
                    _buildChip('Shared Fridge'),
                    _buildChip('Room Cabinet'),
                    _buildChip('Desk'),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              filteredItems.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(child: Text('No items in this category')),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredItems.length,
                      itemBuilder: (context, index) {
                        return _buildFoodCard(filteredItems[index]);
                      },
                    ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddFoodPage,
        backgroundColor: kPrimaryGreen,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _bottomNavIndex,
        onTap: (index) => setState(() => _bottomNavIndex = index),
        selectedItemColor: kPrimaryGreen,
        unselectedItemColor: Colors.grey.shade400,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Stats'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard() {
    final urgentItems = _foodItems.where((item) => item.isUrgent).length;
    final title = urgentItems == 0
        ? 'Nothing is expiring soon'
        : '$urgentItems ${urgentItems == 1 ? 'item is' : 'items are'} expiring soon!';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7F3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.schedule, color: kPrimaryGreen, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Enjoy them before they're gone.",
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
              ),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryGreen,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Check'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label) {
    final isSelected = _activeFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _activeFilter = label;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? kPrimaryGreen : const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade600,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildFoodCard(FoodItem item) {
    final isUrgent = item.isUrgent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _openFoodDetails(item),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(item.emoji, style: const TextStyle(fontSize: 32)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.location,
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.expiryLabel,
                        style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isUrgent
                        ? const Color(0xFFFBECEB)
                        : const Color(0xFFEDF6F1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    item.daysLabel,
                    style: TextStyle(
                      color: isUrgent ? const Color(0xFFD45858) : kPrimaryGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
