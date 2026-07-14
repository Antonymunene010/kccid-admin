import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/breakpoints.dart';

/// Optional mobile-friendly row model for card list mode.
class MobileTableRow {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> badges;
  final List<MapEntry<String, String>> fields;
  final Widget? trailing;
  final VoidCallback? onTap;

  const MobileTableRow({
    required this.title,
    this.subtitle,
    this.leading,
    this.badges = const [],
    this.fields = const [],
    this.trailing,
    this.onTap,
  });
}

class DataTableCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final List<DataColumn> columns;
  final List<DataRow> rows;
  final bool isLoading;
  final String? emptyMessage;
  final VoidCallback? onRefresh;
  final int? currentPage;
  final int? totalPages;
  final ValueChanged<int>? onPageChanged;

  /// When provided and viewport is compact, render cards instead of table.
  final List<MobileTableRow>? mobileRows;

  const DataTableCard({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.columns,
    required this.rows,
    this.isLoading = false,
    this.emptyMessage,
    this.onRefresh,
    this.currentPage,
    this.totalPages,
    this.onPageChanged,
    this.mobileRows,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final useMobileCards =
        context.isCompact && mobileRows != null && mobileRows!.isNotEmpty;

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context, isDark),
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (rows.isEmpty && (mobileRows == null || mobileRows!.isEmpty))
            _buildEmptyState(isDark)
          else if (useMobileCards)
            _buildMobileList(context, isDark)
          else
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minWidth: constraints.maxWidth,
                    ),
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(
                        isDark ? AppTheme.darkCard : AppTheme.lightBackground,
                      ),
                      columnSpacing: context.isMobile ? 16 : 24,
                      horizontalMargin: context.isMobile ? 12 : 24,
                      columns: columns,
                      rows: rows,
                    ),
                  ),
                );
              },
            ),
          if (currentPage != null && totalPages != null && totalPages! > 1)
            _buildPagination(isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    final pad = context.isMobile ? 14.0 : 20.0;
    return Container(
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppTheme.darkBorder : AppTheme.border,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: context.isMobile ? 15 : 16,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppTheme.darkTextPrimary
                        : AppTheme.textPrimary,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppTheme.darkTextSecondary
                          : AppTheme.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onRefresh != null)
            IconButton(
              onPressed: onRefresh,
              icon: Icon(
                Icons.refresh,
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.textSecondary,
              ),
              tooltip: 'Refresh',
            ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }

  Widget _buildMobileList(BuildContext context, bool isDark) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 4),
      itemCount: mobileRows!.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        color: isDark ? AppTheme.darkBorder : AppTheme.border,
      ),
      itemBuilder: (context, index) {
        final row = mobileRows![index];
        return InkWell(
          onTap: row.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (row.leading != null) ...[
                      row.leading!,
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            row.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: isDark
                                  ? AppTheme.darkTextPrimary
                                  : AppTheme.textPrimary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (row.subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              row.subtitle!,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppTheme.darkTextSecondary
                                    : AppTheme.textSecondary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (row.trailing != null) ...[
                      const SizedBox(width: 8),
                      row.trailing!,
                    ],
                  ],
                ),
                if (row.badges.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: row.badges,
                  ),
                ],
                if (row.fields.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  ...row.fields.map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 100,
                            child: Text(
                              f.key,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppTheme.darkTextMuted
                                    : AppTheme.textMuted,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              f.value,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: isDark
                                    ? AppTheme.darkTextPrimary
                                    : AppTheme.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(
            Icons.inbox_outlined,
            size: 48,
            color: isDark ? AppTheme.darkTextMuted : AppTheme.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            emptyMessage ?? 'No data available',
            style: TextStyle(
              fontSize: 14,
              color: isDark
                  ? AppTheme.darkTextSecondary
                  : AppTheme.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPagination(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: isDark ? AppTheme.darkBorder : AppTheme.border,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: currentPage! > 1
                ? () => onPageChanged?.call(currentPage! - 1)
                : null,
            icon: const Icon(Icons.chevron_left),
            iconSize: 20,
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Page $currentPage of $totalPages',
              style: TextStyle(
                fontSize: 13,
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: currentPage! < totalPages!
                ? () => onPageChanged?.call(currentPage! + 1)
                : null,
            icon: const Icon(Icons.chevron_right),
            iconSize: 20,
          ),
        ],
      ),
    );
  }
}
