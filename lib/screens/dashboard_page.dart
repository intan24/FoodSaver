import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../repositories/food_repository.dart';
import 'profile_page.dart';
import 'settings_page.dart';
import 'package:flutter_application_1/models/food_item.dart';
import 'package:flutter_application_1/models/history_entry.dart';
import 'package:flutter_application_1/screens/add_food_page.dart';
import 'package:flutter_application_1/screens/food_details_page.dart';
import 'package:flutter_application_1/screens/stats_page.dart';

class DashboardPage extends StatefulWidget {
  final String userName;
  final List<FoodItem>? initialItems;
  final ValueChanged<HistoryEntry>? onHistoryAdded;
  final DateTime Function()? nowProvider;

  const DashboardPage({
    super.key,
    required this.userName,
    this.initialItems,
    this.onHistoryAdded,
    this.nowProvider,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with WidgetsBindingObserver {
  int _bottomNavIndex = 0;
  String _activeFilter = 'All';
  late String _userName;

  DateTime get _now => (widget.nowProvider?.call() ?? DateTime.now()).toLocal();

  static DateTime _inDays(int days) => DateTime.now().add(Duration(days: days));

  static List<FoodItem> _defaultFoodItems() => [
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

  final List<FoodItem> _foodItems = [];
  final List<HistoryEntry> _historyEntries = [];

  @override
  void initState() {
    super.initState();
    _userName = widget.userName;
    WidgetsBinding.instance.addObserver(this);
    final rawItems = widget.initialItems ?? _defaultFoodItems();
    _foodItems.addAll(rawItems.map(FoodRepository.instance.ensureId));
    _checkExpiredItems();
    FoodRepository.instance.rescheduleAll(_foodItems);
    if (widget.initialItems == null) {
      _loadPersistedState();
    }
  }

  Future<void> _loadPersistedState() async {
    final saved = await FoodRepository.instance.loadState();
    if (!mounted) return;
    if (saved == null) {
      await FoodRepository.instance.saveState(_foodItems, _historyEntries);
      return;
    }
    setState(() {
      _foodItems
        ..clear()
        ..addAll(saved.items);
      _historyEntries
        ..clear()
        ..addAll(saved.history);
      _checkExpiredItems();
    });
    FoodRepository.instance.rescheduleAll(_foodItems);
  }

  @override
  void didUpdateWidget(covariant DashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userName != widget.userName) {
      _userName = widget.userName;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      setState(_checkExpiredItems);
    }
  }

  void _recordHistory(FoodItem item, HistoryStatus status) {
    final entry = HistoryEntry(
      item: item,
      status: status,
      date: _now,
    );
    _historyEntries.add(entry);
    widget.onHistoryAdded?.call(entry);
  }

  bool _isSameFoodItem(FoodItem a, FoodItem b) {
    return a.name == b.name &&
        a.location == b.location &&
        a.emoji == b.emoji &&
        a.expiry.year == b.expiry.year &&
        a.expiry.month == b.expiry.month &&
        a.expiry.day == b.expiry.day;
  }

  void _checkExpiredItems() {
    final now = _now;
    final expiredItems = _foodItems
        .where((item) => item.isExpiredOn(now))
        .toList();
    for (final item in expiredItems) {
      final alreadyRecorded = _historyEntries.any(
        (entry) =>
            entry.status == HistoryStatus.expired &&
            _isSameFoodItem(entry.item, item),
      );
      if (!alreadyRecorded) {
        _recordHistory(item, HistoryStatus.expired);
      }
      FoodRepository.instance.removeItem(item);
      _foodItems.remove(item);
    }
  }

  void _openProfilePage() {
    final urgentItems = _foodItems.where((item) => item.isUrgent).length;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProfilePage(
          userName: _userName,
          totalItems: _foodItems.length,
          expiringSoonItems: urgentItems,
          onNameChanged: (newName) {
            setState(() {
              _userName = newName;
            });
          },
        ),
      ),
    );
  }

  Future<void> _openAddFoodPage({FoodItem? initialItem}) async {
    final FoodItem? item = await Navigator.of(context).push<FoodItem>(
      MaterialPageRoute<FoodItem>(
        builder: (context) => AddFoodPage(initialItem: initialItem),
      ),
    );

    if (!mounted) return;
    if (item == null) return;

    final savedItem = FoodRepository.instance.ensureId(item);

    setState(() {
      _foodItems.add(savedItem);
      _checkExpiredItems();
    });
    FoodRepository.instance.saveState(_foodItems, _historyEntries);

    final addResult = await FoodRepository.instance.addItem(savedItem);
    if (!mounted) return;

    if (!addResult.notificationScheduled) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Bahan tersimpan, tetapi pengingat nonaktif karena izin notifikasi ditolak.',
            ),
          ),
        );
    }
  }

  Future<void> _addFoodAgain(HistoryEntry entry) async {
    final now = _now;
    final nextWeek = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(const Duration(days: 7));
    final prefillItem = FoodItem(
      name: entry.item.name,
      location: entry.item.location,
      expiry: entry.item.isExpiredOn(now) ? nextWeek : entry.item.expiry,
      emoji: entry.item.emoji,
    );

    await _openAddFoodPage(initialItem: prefillItem);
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
        final updatedItem = result.id != null
            ? FoodRepository.instance.ensureId(result)
            : result.copyWith(id: item.id);
        // Hasil edit: ganti item lama di posisi yang sama.
        if (index == -1) {
          _foodItems.add(updatedItem);
        } else {
          _foodItems[index] = updatedItem;
        }
        _checkExpiredItems();
        FoodRepository.instance.updateItem(item, updatedItem);
      } else if (result == kFoodDetailsUsed) {
        if (index != -1) {
          _recordHistory(item, HistoryStatus.used);
          _foodItems.removeAt(index);
          FoodRepository.instance.removeItem(item);
        }
      } else if (result == kFoodDetailsDeleted) {
        if (index != -1) {
          _recordHistory(item, HistoryStatus.deleted);
          _foodItems.removeAt(index);
          FoodRepository.instance.removeItem(item);
        }
      }
    });
    FoodRepository.instance.saveState(_foodItems, _historyEntries);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _buildCurrentTab(),
      ),
      floatingActionButton: _bottomNavIndex == 0
          ? FloatingActionButton(
              onPressed: () => _openAddFoodPage(),
              backgroundColor: kPrimaryGreen,
              shape: const CircleBorder(),
              child: const Icon(Icons.add, color: Colors.white, size: 28),
            )
          : null,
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

  Widget _buildCurrentTab() {
    switch (_bottomNavIndex) {
      case 1:
        return StatsPage(
          historyEntries: _historyEntries,
          onAddAgain: _addFoodAgain,
        );
      case 2:
        return SettingsPage(
          userName: _userName,
          totalItems: _foodItems.length,
          expiringSoonItems: _foodItems.where((item) => item.isUrgent).length,
          onNameChanged: (newName) {
            setState(() {
              _userName = newName;
            });
          },
        );
      default:
        return _buildHomeBody();
    }
  }

  Widget _buildHomeBody() {
    final filteredItems = _activeFilter == 'All'
        ? _foodItems
        : _foodItems.where((item) => item.location == _activeFilter).toList();
    final int itemCount = filteredItems.length;
    final String itemCountLabel =
        '$itemCount ${itemCount == 1 ? 'item' : 'items'}';

    return SingleChildScrollView(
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
                      'Hi, $_userName! 👋',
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
              GestureDetector(
                onTap: _openProfilePage,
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
    );
  }

  void _showExpiringSoonSheet() {
    final expiringItems =
        _foodItems.where((item) => item.isUrgent).toList()
          ..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Expiring Soon',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: expiringItems.isEmpty
                          ? const Color(0xFFEDF6F1)
                          : const Color(0xFFFBECEB),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${expiringItems.length} ${expiringItems.length == 1 ? 'item' : 'items'}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: expiringItems.isEmpty
                            ? kPrimaryGreen
                            : const Color(0xFFD45858),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                expiringItems.isEmpty
                    ? 'Nothing is expiring soon.'
                    : "Enjoy them before they're gone.",
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),
              if (expiringItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.check_circle_outline,
                          color: kPrimaryGreen,
                          size: 48,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'All your food items are still fresh!',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(sheetContext).size.height * 0.5,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: expiringItems.length,
                    itemBuilder: (context, index) {
                      final item = expiringItems[index];
                      return _buildFoodCard(
                        item,
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          _openFoodDetails(item);
                        },
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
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
                onPressed: _showExpiringSoonSheet,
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

  Widget _buildFoodCard(FoodItem item, {VoidCallback? onTap}) {
    final isUrgent = item.isUrgent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap ?? () => _openFoodDetails(item),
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
