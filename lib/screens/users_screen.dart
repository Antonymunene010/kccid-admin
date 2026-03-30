import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/user_service.dart';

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
    final usersAsync = ref.watch(userListProvider);
    final params = ref.watch(userListParamsProvider);

    return Column(
      children: [
        SearchFilterBar(
          searchHint: 'Search users by email, name, or ID...',
          onSearchChanged: (value) {
            ref.read(userListParamsProvider.notifier).state =
                params.copyWith(search: value, page: 1);
          },
          filters: [
            FilterDropdown(
              label: 'Status',
              value: params.status,
              items: const [
                DropdownMenuItem(value: 'active', child: Text('Active')),
                DropdownMenuItem(value: 'suspended', child: Text('Suspended')),
                DropdownMenuItem(value: 'pending', child: Text('Pending')),
              ],
              onChanged: (value) {
                ref.read(userListParamsProvider.notifier).state =
                    params.copyWith(status: value, page: 1);
              },
            ),
            FilterDropdown(
              label: 'Provider',
              value: params.provider,
              items: const [
                DropdownMenuItem(value: 'email', child: Text('Email')),
                DropdownMenuItem(value: 'google', child: Text('Google')),
                DropdownMenuItem(value: 'apple', child: Text('Apple')),
                DropdownMenuItem(value: 'shuyi', child: Text('Shuyi')),
              ],
              onChanged: (value) {
                ref.read(userListParamsProvider.notifier).state =
                    params.copyWith(provider: value, page: 1);
              },
            ),
          ],
          onClearFilters: () {
            ref.read(userListParamsProvider.notifier).state = UserListParams();
          },
          trailing: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add User'),
          ),
        ),
        Expanded(
          child: usersAsync.when(
            data: (response) => _buildUsersTable(context, response),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _buildError(context, e),
          ),
        ),
      ],
    );
  }

  Widget _buildUsersTable(BuildContext context, PaginatedResponse<User> response) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM d, yyyy');
    final params = ref.watch(userListParamsProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: DataTableCard(
        title: 'Users',
        subtitle: '${response.total} total users',
        onRefresh: () => ref.invalidate(userListProvider),
        currentPage: response.page,
        totalPages: response.lastPage,
        onPageChanged: (page) {
          ref.read(userListParamsProvider.notifier).state =
              params.copyWith(page: page);
        },
        columns: const [
          DataColumn(label: Text('User')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Provider')),
          DataColumn(label: Text('MFA')),
          DataColumn(label: Text('Last Login')),
          DataColumn(label: Text('Created')),
          DataColumn(label: Text('Actions')),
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
                        backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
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
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              DataCell(UserStatusBadge(status: user.status)),
              DataCell(
                Wrap(
                  spacing: 4,
                  children: user.identities.isEmpty
                      ? [const StatusBadge(label: 'None')]
                      : user.identities
                          .take(2)
                          .map((i) => StatusBadge.info(i.providerLabel, small: true))
                          .toList(),
                ),
              ),
              DataCell(
                user.mfaEnabled
                    ? StatusBadge.success('Enabled', icon: Icons.check, small: true)
                    : StatusBadge(label: 'Disabled', small: true),
              ),
              DataCell(
                Text(
                  user.lastLoginAt != null
                      ? dateFormat.format(user.lastLoginAt!)
                      : 'Never',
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
                    const PopupMenuItem(
                      value: 'view',
                      child: Row(
                        children: [
                          Icon(Icons.visibility, size: 18),
                          SizedBox(width: 8),
                          Text('View Details'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 18),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'sessions',
                      child: Row(
                        children: [
                          Icon(Icons.devices, size: 18),
                          SizedBox(width: 8),
                          Text('Sessions'),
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
                            user.status == 'suspended' ? 'Activate' : 'Suspend',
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

  Widget _buildError(BuildContext context, Object error) {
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
            'Failed to load users',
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
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
