import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/user_service.dart';
import '../config/l10n.dart';
import '../screens/settings_screen.dart';

class UsersScreen extends ConsumerStatefulWidget {
  final ValueChanged<String>? onUserSelected;

  const UsersScreen({super.key, this.onUserSelected});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final statsAsync = ref.watch(userListProvider);
    final params = ref.watch(userListParamsProvider);
    final settingsState = ref.watch(settingsProvider);
    final lang = settingsState.settings['default_language'] as String? ?? 'en';

    return Column(
      children: [
        SearchFilterBar(
          searchHint: L10n.get('Search users by email, name, or ID...', lang),
          onSearchChanged: (value) {
            ref.read(userListParamsProvider.notifier).state =
                params.copyWith(search: value, page: 1);
          },
          filters: [
            FilterDropdown(
              label: L10n.get('Status', lang),
              value: params.status,
              items: [
                DropdownMenuItem(value: 'active', child: Text(L10n.get('Active', lang))),
              ],
              onChanged: (value) {
                ref.read(userListParamsProvider.notifier).state =
                    params.copyWith(status: value, page: 1);
              },
            ),
          ],
          onClearFilters: () {
            ref.read(userListParamsProvider.notifier).state = UserListParams();
          },
        ),
        Expanded(
          child: statsAsync.when(
            data: (response) => _buildUsersTable(context, response, lang),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _buildError(context, e, lang),
          ),
        ),
      ],
    );
  }

  Widget _buildUsersTable(BuildContext context, PaginatedResponse<User> response, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM d, yyyy');
    final params = ref.watch(userListParamsProvider);

    Color chipBackgroundColor() => isDark
        ? AppTheme.primaryBlue.withValues(alpha: 0.18)
        : AppTheme.primaryBlue.withValues(alpha: 0.08);

    Color chipTextColor() => isDark
        ? AppTheme.darkTextPrimary
        : AppTheme.primaryBlue;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: DataTableCard(
        title: L10n.get('Users', lang),
        subtitle: '${response.total} ${L10n.get('total users', lang)}',
        onRefresh: () => ref.invalidate(userListProvider),
        currentPage: response.page,
        totalPages: response.lastPage,
        onPageChanged: (page) {
          ref.read(userListParamsProvider.notifier).state =
              params.copyWith(page: page);
        },
        columns: [
          DataColumn(label: Text(L10n.get('User', lang))),
          DataColumn(label: Text(L10n.get('Status', lang))),
          DataColumn(label: Text(L10n.get('Last Login', lang))),
          DataColumn(label: Text(L10n.get('Created', lang))),
          DataColumn(label: Text(L10n.get('Actions', lang))),
        ],
        rows: response.data.map((user) {
          return DataRow(
            cells: [
              DataCell(
                InkWell(
                  onTap: () => widget.onUserSelected?.call(user.id),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
                        child: Text(
                          user.displayName[0].toUpperCase(),
                          style: const TextStyle(
                            color: AppTheme.primaryBlue,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            user.displayName,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? AppTheme.darkTextPrimary
                                  : AppTheme.textPrimary,
                            ),
                          ),
                          if (user.email != null)
                            Text(
                              user.email!,
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? AppTheme.darkTextSecondary
                                    : AppTheme.textSecondary,
                              ),
                            ),
                          if (user.clients.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: user.clients
                                  .take(3)
                                  .map(
                                    (client) => Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: chipBackgroundColor(),
                                        borderRadius: BorderRadius.circular(999),
                                      ),
                                      child: Text(
                                        client.name,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: chipTextColor(),
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                          if (user.clientCount > 3)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '+${user.clientCount - 3} more',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? AppTheme.darkTextSecondary
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              DataCell(UserStatusBadge(status: user.status, lang: lang)),
              DataCell(
                Text(
                  user.lastLoginAt != null
                      ? dateFormat.format(user.lastLoginAt!)
                      : L10n.get('Never', lang),
                  style: TextStyle(
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
              ),
              DataCell(
                Text(
                  dateFormat.format(user.createdAt),
                  style: TextStyle(
                    color: isDark
                        ? AppTheme.darkTextSecondary
                        : AppTheme.textSecondary,
                  ),
                ),
              ),
              DataCell(
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, size: 20),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'view',
                      child: Row(
                        children: [
                          const Icon(Icons.visibility, size: 18),
                          const SizedBox(width: 8),
                          Text(L10n.get('View Details', lang)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          const Icon(Icons.edit, size: 18),
                          const SizedBox(width: 8),
                          Text(L10n.get('Edit', lang)),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'sessions',
                      child: Row(
                        children: [
                          const Icon(Icons.devices, size: 18),
                          const SizedBox(width: 8),
                          Text(L10n.get('Sessions', lang)),
                        ],
                      ),
                    ),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: user.status == 'suspended' ? 'activate' : 'suspend',
                      child: Row(
                        children: [
                          Icon(
                            user.status == 'suspended'
                                ? Icons.check_circle
                                : Icons.block,
                            size: 18,
                            color: user.status == 'suspended'
                                ? AppTheme.success
                                : AppTheme.error,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            L10n.get(
                                user.status == 'suspended' ? 'Activate' : 'Suspend',
                                lang),
                            style: TextStyle(
                              color: user.status == 'suspended'
                                  ? AppTheme.success
                                  : AppTheme.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'view') {
                      widget.onUserSelected?.call(user.id);
                    }
                  },
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildError(BuildContext context, Object error, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: AppTheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            L10n.get('Failed to load users', lang),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: TextStyle(
              fontSize: 13,
              color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => ref.invalidate(userListProvider),
            icon: const Icon(Icons.refresh),
            label: Text(L10n.get('Retry', lang)),
          ),
        ],
      ),
    );
  }
}
