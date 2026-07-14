import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/breakpoints.dart';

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
    final pad = context.isMobile ? 12.0 : 16.0;

    return Container(
      padding: EdgeInsets.all(pad),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkSurface : AppTheme.lightSurface,
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppTheme.darkBorder : AppTheme.border,
          ),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final stack = constraints.maxWidth < Breakpoints.tablet;

          final searchField = onSearchChanged == null
              ? null
              : TextField(
                  decoration: InputDecoration(
                    hintText: searchHint ?? searchLabel,
                    prefixIcon: const Icon(Icons.search, size: 20),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    isDense: true,
                  ),
                  onChanged: onSearchChanged,
                );

          final filterWidgets = filters
              .map(
                (filter) => stack
                    ? SizedBox(
                        width: constraints.maxWidth < Breakpoints.mobile
                            ? constraints.maxWidth
                            : (constraints.maxWidth - 12) / 2,
                        child: filter.copyWith(width: double.infinity),
                      )
                    : filter,
              )
              .toList();

          final clearBtn = onClearFilters == null
              ? null
              : TextButton.icon(
                  onPressed: onClearFilters,
                  icon: const Icon(Icons.clear_all, size: 18),
                  label: Text(clearLabel),
                );

          if (stack) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (searchField != null) searchField,
                if (filterWidgets.isNotEmpty) ...[
                  if (searchField != null) const SizedBox(height: 12),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: filterWidgets,
                  ),
                ],
                if (clearBtn != null || trailing != null) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      if (clearBtn != null) clearBtn,
                      if (trailing != null) trailing!,
                    ],
                  ),
                ],
              ],
            );
          }

          return Row(
            children: [
              if (searchField != null)
                Expanded(
                  flex: 2,
                  child: searchField,
                ),
              if (filterWidgets.isNotEmpty) ...[
                const SizedBox(width: 16),
                ...filterWidgets.map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: f,
                  ),
                ),
              ],
              if (clearBtn != null) clearBtn,
              if (trailing != null) ...[
                const Spacer(),
                trailing!,
              ],
            ],
          );
        },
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

  FilterDropdown copyWith({
    String? label,
    String? value,
    List<DropdownMenuItem<String>>? items,
    ValueChanged<String?>? onChanged,
    String? allLabel,
    double? width,
  }) {
    return FilterDropdown(
      key: key,
      label: label ?? this.label,
      value: value ?? this.value,
      items: items ?? this.items,
      onChanged: onChanged ?? this.onChanged,
      allLabel: allLabel ?? this.allLabel,
      width: width ?? this.width,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveWidth = width.isInfinite ? null : width;

    final field = DropdownButtonFormField<String>(
      key: ValueKey('filter-$label-$value'),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        isDense: true,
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
        ...items.map(
          (item) => DropdownMenuItem<String>(
            value: item.value,
            child: Text(
              (item.child as Text).data ?? '',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
      onChanged: onChanged,
    );

    if (effectiveWidth == null) {
      return field;
    }

    return SizedBox(
      width: effectiveWidth,
      child: field,
    );
  }
}
