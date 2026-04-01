import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../config/l10n.dart';

class ActivityItem {
  final String title;
  final String? subtitle;
  final String? description;
  final DateTime timestamp;
  final IconData icon;
  final Color? iconColor;
  final bool success;

  const ActivityItem({
    required this.title,
    this.subtitle,
    this.description,
    required this.timestamp,
    required this.icon,
    this.iconColor,
    this.success = true,
  });
}

class ActivityList extends StatelessWidget {
  final String title;
  final List<ActivityItem> items;
  final bool isLoading;
  final VoidCallback? onViewAll;
  final String viewAllLabel;
  final String emptyStateLabel;
  final int maxItems;
  final String lang;

  const ActivityList({
    super.key,
    required this.title,
    required this.items,
    this.isLoading = false,
    this.onViewAll,
    this.viewAllLabel = 'View all',
    this.emptyStateLabel = 'No recent activity',
    this.maxItems = 5,
    this.lang = 'en',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayItems = items.take(maxItems).toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color:
                        isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
                if (onViewAll != null)
                  TextButton(
                    onPressed: onViewAll,
                    child: Text(viewAllLabel),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (displayItems.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    emptyStateLabel,
                    style: TextStyle(
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.textSecondary,
                    ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: displayItems.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _ActivityItemWidget(item: displayItems[index], lang: lang);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _ActivityItemWidget extends StatelessWidget {
  final ActivityItem item;
  final String lang;

  const _ActivityItemWidget({required this.item, required this.lang});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = item.iconColor ??
        (item.success ? AppTheme.success : AppTheme.error);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            item.icon,
            size: 18,
            color: iconColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color:
                      isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                ),
              ),
              if (item.subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  item.subtitle!,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
              ],
              if (item.description != null) ...[
                const SizedBox(height: 2),
                Text(
                  item.description!,
                  style: TextStyle(
                    fontSize: 12,
                    color:
                        isDark ? AppTheme.darkTextMuted : AppTheme.textMuted,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          _formatTimestamp(item.timestamp, lang),
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppTheme.darkTextMuted : AppTheme.textMuted,
          ),
        ),
      ],
    );
  }

  String _formatTimestamp(DateTime timestamp, String lang) {
    final now = DateTime.now();
    final diff = now.difference(timestamp);

    if (diff.inMinutes < 1) {
      return L10n.get('Just now', lang);
    } else if (diff.inMinutes < 60) {
      return '${diff.inMinutes}${L10n.get('m ago', lang)}';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}${L10n.get('h ago', lang)}';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}${L10n.get('d ago', lang)}';
    } else {
      return DateFormat('MMM d').format(timestamp);
    }
  }
}
