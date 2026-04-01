import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SearchFilterBar extends StatelessWidget {
  final String? searchHint;
  final String? searchValue;
  final String searchLabel;
  final String clearLabel;
  final ValueChanged<String>? onSearchChanged;
  final List<FilterDropdown> filters;
  final VoidCallback? onClearFilters;
  final Widget? trailing;

  const SearchFilterBar({
    super.key,
    this.searchHint,
    this.searchValue,
    this.searchLabel = 'Search...',
    this.clearLabel = 'Clear',
    this.onSearchChanged,
    this.filters = const [],
    this.onClearFilters,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppTheme.darkBorder : AppTheme.border,
          ),
        ),
      ),
      child: Row(
        children: [
          if (onSearchChanged != null)
            Expanded(
              flex: 2,
              child: TextField(
                decoration: InputDecoration(
                  hintText: searchHint ?? searchLabel,
                  prefixIcon: const Icon(Icons.search, size: 20),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onChanged: onSearchChanged,
              ),
            ),
          if (filters.isNotEmpty) ...[
            const SizedBox(width: 16),
            ...filters.map((filter) => Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: filter,
                )),
          ],
          if (onClearFilters != null)
            TextButton.icon(
              onPressed: onClearFilters,
              icon: const Icon(Icons.clear_all, size: 18),
              label: Text(clearLabel),
            ),
          if (trailing != null) ...[
            const Spacer(),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class FilterDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?>? onChanged;
  final String allLabel;
  final double width;

  const FilterDropdown({
    super.key,
    required this.label,
    this.value,
    required this.items,
    this.onChanged,
    this.allLabel = 'All',
    this.width = 150,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      width: width,
      child: DropdownButtonFormField<String>(
        value: value,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
        ),
        items: [
          DropdownMenuItem<String>(
            value: null,
            child: Text(
              allLabel,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color:
                    isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
              ),
            ),
          ),
          ...items.map((item) => DropdownMenuItem<String>(
            value: item.value,
            child: Text(
              (item.child as Text).data ?? '',
              overflow: TextOverflow.ellipsis,
            ),
          )),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
