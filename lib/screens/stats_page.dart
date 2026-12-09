import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:flutter_application_1/constants/colors.dart';
import 'package:flutter_application_1/models/history_entry.dart';
import 'package:flutter_application_1/widgets/info_row.dart';

/// Halaman Stats dan riwayat makanan (Used, Deleted, Expired).
class StatsPage extends StatefulWidget {
  final List<HistoryEntry> historyEntries;
  final ValueChanged<HistoryEntry>? onAddAgain;
  final ValueChanged<HistoryStatus?>? onClearHistory;

  const StatsPage({
    super.key,
    required this.historyEntries,
    this.onAddAgain,
    this.onClearHistory,
  });

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  static const List<String> _filters = ['All', 'Used', 'Deleted', 'Expired'];
  String _activeFilter = 'All';

  List<HistoryEntry> get _sortedEntries {
    // Balik urutan dulu agar entri yang dicatat belakangan tetap di atas jika timestamp sama.
    final sorted = List<HistoryEntry>.from(widget.historyEntries.reversed);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return sorted;
  }

  List<HistoryEntry> _filterEntries(List<HistoryEntry> entries) {
    switch (_activeFilter) {
      case 'Used':
        return entries.where((e) => e.status == HistoryStatus.used).toList();
      case 'Deleted':
        return entries.where((e) => e.status == HistoryStatus.deleted).toList();
      case 'Expired':
        return entries.where((e) => e.status == HistoryStatus.expired).toList();
      default:
        return entries;
    }
  }

  ({String label, Color background, Color foreground}) _statusStyle(
    HistoryStatus status,
  ) {
    switch (status) {
      case HistoryStatus.used:
        return (
          label: 'Used',
          background: kLightGreen,
          foreground: kPrimaryGreen,
        );
      case HistoryStatus.deleted:
        return (
          label: 'Deleted',
          background: const Color(0xFFF3F4F6),
          foreground: const Color(0xFF6B7280),
        );
      case HistoryStatus.expired:
        return (
          label: 'Expired',
          background: kDangerBg,
          foreground: kDanger,
        );
    }
  }

  HistoryStatus? get _activeFilterStatus {
    switch (_activeFilter) {
      case 'Used':
        return HistoryStatus.used;
      case 'Deleted':
        return HistoryStatus.deleted;
      case 'Expired':
        return HistoryStatus.expired;
      default:
        return null;
    }
  }

  Future<void> _confirmClearHistory(BuildContext context, int count) async {
    final filterLabel = _activeFilter == 'All' ? 'All' : _activeFilter;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Clear $filterLabel History',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: kDarkGreen,
          ),
        ),
        content: Text(
          _activeFilter == 'All'
              ? 'Remove all $count ${count == 1 ? 'item' : 'items'} from history?'
              : 'Remove all $count ${_activeFilter.toLowerCase()} ${count == 1 ? 'item' : 'items'} from history?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel', style: TextStyle(color: kGreyText)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Clear',
              style: TextStyle(color: kDanger, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      widget.onClearHistory?.call(_activeFilterStatus);
    }
  }

  String _formatDate(DateTime date) => DateFormat('MMM d, y').format(date);

  void _showEntryDetails(BuildContext context, HistoryEntry entry) {
    final style = _statusStyle(entry.status);
    final hasEmoji = entry.item.emoji.trim().isNotEmpty;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasEmoji) ...[
                Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    entry.item.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                entry.item.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kDarkGreen,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: style.background,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  style.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: style.foreground,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              InfoRow(
                icon: Icons.event_available_outlined,
                label: 'Action Date',
                value: _formatDate(entry.date),
              ),
              const SizedBox(height: 12),
              InfoRow(
                icon: Icons.kitchen_outlined,
                label: 'Storage Location',
                value: entry.item.location,
              ),
              const SizedBox(height: 12),
              InfoRow(
                icon: Icons.calendar_today_outlined,
                label: 'Expiration Date',
                value: _formatDate(entry.item.expiry),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text(
              'Close',
              style: TextStyle(color: kGreyText, fontWeight: FontWeight.w600),
            ),
          ),
          if (widget.onAddAgain != null)
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                widget.onAddAgain!(entry);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryGreen,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Add again'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sortedEntries = _sortedEntries;
    final filteredEntries = _filterEntries(sortedEntries);
    final usedCount = sortedEntries
        .where((e) => e.status == HistoryStatus.used)
        .length;
    final expiredCount = sortedEntries
        .where((e) => e.status == HistoryStatus.expired)
        .length;
    final deletedCount = sortedEntries
        .where((e) => e.status == HistoryStatus.deleted)
        .length;
    final itemCountLabel =
        '${filteredEntries.length} ${filteredEntries.length == 1 ? 'item' : 'items'}';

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
                    const Text(
                      'Food Stats',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: kDarkGreen,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'See how much food you used, expired, or deleted.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const CircleAvatar(
                radius: 24,
                backgroundColor: Color(0xFFEDF6F1),
                child: Icon(Icons.bar_chart_rounded, color: kPrimaryGreen),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  icon: Icons.check_circle_outline,
                  label: 'Used',
                  count: usedCount,
                  background: kLightGreen,
                  borderColor: const Color(0xFFCDE9D6),
                  foreground: kPrimaryGreen,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryCard(
                  icon: Icons.schedule_outlined,
                  label: 'Expired',
                  count: expiredCount,
                  background: kDangerBg,
                  borderColor: const Color(0xFFF6CACA),
                  foreground: kDanger,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSummaryCard(
                  icon: Icons.delete_outline,
                  label: 'Deleted',
                  count: deletedCount,
                  background: const Color(0xFFF3F4F6),
                  borderColor: kBorderGrey,
                  foreground: const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'History',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: kDarkGreen,
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (filteredEntries.isNotEmpty &&
                      widget.onClearHistory != null) ...[
                    TextButton.icon(
                      onPressed: () => _confirmClearHistory(
                        context,
                        filteredEntries.length,
                      ),
                      icon: const Icon(
                        Icons.delete_sweep_outlined,
                        size: 18,
                        color: kDanger,
                      ),
                      label: Text(
                        _activeFilter == 'All'
                            ? 'Clear All'
                            : 'Clear $_activeFilter',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: kDanger,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    itemCountLabel,
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _filters.map(_buildFilterChip).toList(),
            ),
          ),
          const SizedBox(height: 20),
          if (sortedEntries.isEmpty)
            _buildEmptyState()
          else if (filteredEntries.isEmpty)
            _buildFilteredEmptyState()
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredEntries.length,
              itemBuilder: (context, index) {
                return _buildHistoryCard(context, filteredEntries[index]);
              },
            ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String label,
    required int count,
    required Color background,
    required Color borderColor,
    required Color foreground,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      decoration: BoxDecoration(
        color: background,
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: foreground),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: foreground,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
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

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7F3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.history_rounded,
              color: kPrimaryGreen,
              size: 30,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'No food history yet',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: kDarkGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Items you mark as used, delete, or let expire will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Tap any food on Home to update its status',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: kPrimaryGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilteredEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(Icons.filter_list_off, size: 28, color: Colors.grey.shade400),
          const SizedBox(height: 10),
          Text(
            'No history items in this filter',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, HistoryEntry entry) {
    final style = _statusStyle(entry.status);
    final hasEmoji = entry.item.emoji.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _showEntryDetails(context, entry),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade200),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                if (hasEmoji) ...[
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F9FA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      entry.item.emoji,
                      style: const TextStyle(fontSize: 30),
                    ),
                  ),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: kDarkGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        entry.item.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 13,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              _formatDate(entry.date),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: style.background,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    style.label,
                    style: TextStyle(
                      color: style.foreground,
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
