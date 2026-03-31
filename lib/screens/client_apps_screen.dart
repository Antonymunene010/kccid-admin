import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/user_service.dart';
import '../services/client_app_service.dart';

class ClientAppsScreen extends ConsumerStatefulWidget {
  const ClientAppsScreen({super.key});

  @override
  ConsumerState<ClientAppsScreen> createState() => _ClientAppsScreenState();
}

class _ClientAppsScreenState extends ConsumerState<ClientAppsScreen> {
  @override
  Widget build(BuildContext context) {
    final clientsAsync = ref.watch(clientAppListProvider);
    final params = ref.watch(clientAppListParamsProvider);

    return Column(
      children: [
        SearchFilterBar(
          searchHint: 'Search client apps...',
          onSearchChanged: (value) {
            ref.read(clientAppListParamsProvider.notifier).state =
                params.copyWith(search: value, page: 1);
          },
          filters: [
            FilterDropdown(
              label: 'Status',
              value: params.status,
              items: const [
                DropdownMenuItem(value: 'active', child: Text('Active')),
                DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                DropdownMenuItem(value: 'suspended', child: Text('Suspended')),
              ],
              onChanged: (value) {
                ref.read(clientAppListParamsProvider.notifier).state =
                    params.copyWith(status: value, page: 1);
              },
            ),
            FilterDropdown(
              label: 'Environment',
              value: params.environment,
              items: const [
                DropdownMenuItem(value: 'production', child: Text('Production')),
                DropdownMenuItem(value: 'staging', child: Text('Staging')),
                DropdownMenuItem(value: 'development', child: Text('Development')),
              ],
              onChanged: (value) {
                ref.read(clientAppListParamsProvider.notifier).state =
                    params.copyWith(environment: value, page: 1);
              },
            ),
          ],
          onClearFilters: () {
            ref.read(clientAppListParamsProvider.notifier).state =
                ClientAppListParams();
          },
          trailing: ElevatedButton.icon(
            onPressed: () => _showCreateClientDialog(context),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('New Client'),
          ),
        ),
        Expanded(
          child: clientsAsync.when(
            data: (response) => _buildClientsGrid(context, response),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _buildError(context, e),
          ),
        ),
      ],
    );
  }

  Widget _buildClientsGrid(
      BuildContext context, PaginatedResponse<ClientApp> response) {
    final params = ref.watch(clientAppListParamsProvider);

    if (response.data.isEmpty) {
      return _buildEmptyState(context);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = 3;
              if (constraints.maxWidth < 600) {
                crossAxisCount = 1;
              } else if (constraints.maxWidth < 900) {
                crossAxisCount = 2;
              }

              return Wrap(
                spacing: 16,
                runSpacing: 16,
                children: response.data.map((client) {
                  final width = (constraints.maxWidth -
                          (16 * (crossAxisCount - 1))) /
                      crossAxisCount;
                  return SizedBox(
                    width: width,
                    child: _buildClientCard(context, client),
                  );
                }).toList(),
              );
            },
          ),
          if (response.lastPage > 1) ...[
            const SizedBox(height: 24),
            _buildPagination(response, params),
          ],
        ],
      ),
    );
  }

  Widget _buildClientCard(BuildContext context, ClientApp client) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final numberFormat = NumberFormat('#,###');

    return Card(
      child: InkWell(
        onTap: () => _showClientDetail(context, client),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        client.name[0].toUpperCase(),
                        style: const TextStyle(
                          color: AppTheme.primaryBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          client.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppTheme.darkTextPrimary
                                : AppTheme.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          client.clientId,
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? AppTheme.darkTextSecondary
                                : AppTheme.textSecondary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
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
                        value: 'rotate',
                        child: Row(
                          children: [
                            Icon(Icons.refresh, size: 18),
                            SizedBox(width: 8),
                            Text('Rotate Secret'),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18, color: AppTheme.error),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: AppTheme.error)),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      if (value == 'view') {
                        _showClientDetail(context, client);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  UserStatusBadge(status: client.status),
                  const SizedBox(width: 8),
                  EnvironmentBadge(environment: client.environment),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildMetric(
                      context,
                      'Active Users',
                      numberFormat.format(client.activeUsers),
                      Icons.people_outline,
                    ),
                  ),
                  Expanded(
                    child: _buildMetric(
                      context,
                      'Requests Today',
                      numberFormat.format(client.authRequestsToday),
                      Icons.login,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    client.failureRate > 5
                        ? Icons.warning
                        : Icons.check_circle,
                    size: 14,
                    color: client.failureRate > 5
                        ? AppTheme.warning
                        : AppTheme.success,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${client.failureRate.toStringAsFixed(1)}% failure rate',
                    style: TextStyle(
                      fontSize: 12,
                      color: client.failureRate > 5
                          ? AppTheme.warning
                          : AppTheme.success,
                    ),
                  ),
                ],
              ),
              if (client.scopes.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: client.scopes
                      .take(3)
                      .map((scope) => StatusBadge(label: scope, small: true))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetric(
      BuildContext context, String label, String value, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: isDark ? AppTheme.darkTextMuted : AppTheme.textMuted,
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? AppTheme.darkTextMuted : AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPagination(
      PaginatedResponse<ClientApp> response, ClientAppListParams params) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: response.page > 1
              ? () {
                  ref.read(clientAppListParamsProvider.notifier).state =
                      params.copyWith(page: response.page - 1);
                }
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Text('Page ${response.page} of ${response.lastPage}'),
        IconButton(
          onPressed: response.page < response.lastPage
              ? () {
                  ref.read(clientAppListParamsProvider.notifier).state =
                      params.copyWith(page: response.page + 1);
                }
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.apps_outlined,
            size: 64,
            color: isDark ? AppTheme.darkTextMuted : AppTheme.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            'No client apps found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first client app to get started',
            style: TextStyle(
              color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showCreateClientDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Create Client App'),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, Object error) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: AppTheme.error),
          const SizedBox(height: 16),
          Text(
            'Failed to load client apps',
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
            onPressed: () => ref.invalidate(clientAppListProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showCreateClientDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const _CreateClientDialog(),
    );
  }

  void _showClientDetail(BuildContext context, ClientApp client) {
    showDialog(
      context: context,
      builder: (context) => _ClientDetailDialog(client: client),
    );
  }
}

class _CreateClientDialog extends ConsumerStatefulWidget {
  const _CreateClientDialog();

  @override
  ConsumerState<_CreateClientDialog> createState() => _CreateClientDialogState();
}

class _CreateClientDialogState extends ConsumerState<_CreateClientDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _redirectUriController = TextEditingController();
  String _environment = 'development';
  final List<String> _selectedScopes = ['openid', 'profile', 'email'];

  bool _isCreated = false;
  bool _isLoading = false;
  String _generatedClientId = '';
  String _generatedClientSecret = '';

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _redirectUriController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isCreated) {
      return AlertDialog(
        title: const Text('Client App Created'),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.success.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: AppTheme.success),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Successfully created! Please copy your credentials now. You will not be able to see the secret again.',
                        style: TextStyle(
                          color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              _buildCodeSnippet('KCC ID URL (Issuer)', 'https://kccid.plenor.com/kccid/v1', isDark),
              const SizedBox(height: 16),
              _buildCodeSnippet('Client ID', _generatedClientId, isDark),
              const SizedBox(height: 16),
              _buildCodeSnippet('Client Secret', _generatedClientSecret, isDark),
              const SizedBox(height: 24),
              Text(
                '⚠️ Important Next Step',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Add this Client ID to your KCC_ID_AUDIENCES environment variable in the identity server configuration for it to be fully active and authorized.',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      );
    }

    return AlertDialog(
      title: const Text('Create Client App'),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'App Name',
                    hintText: 'My Application',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter an app name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description (optional)',
                    hintText: 'Brief description of your app',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _environment,
                  decoration: const InputDecoration(
                    labelText: 'Environment',
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'development', child: Text('Development')),
                    DropdownMenuItem(value: 'staging', child: Text('Staging')),
                    DropdownMenuItem(
                        value: 'production', child: Text('Production')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _environment = value!;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _redirectUriController,
                  decoration: const InputDecoration(
                    labelText: 'Redirect URI',
                    hintText: 'https://myapp.com/callback',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a redirect URI';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Scopes',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color:
                        isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ['openid', 'profile', 'email', 'phone', 'offline_access']
                      .map((scope) => FilterChip(
                            label: Text(scope),
                            selected: _selectedScopes.contains(scope),
                            onSelected: (selected) {
                              setState(() {
                                if (selected) {
                                  _selectedScopes.add(scope);
                                } else {
                                  _selectedScopes.remove(scope);
                                }
                              });
                            },
                          ))
                      .toList(),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : () async {
            if (_formKey.currentState!.validate()) {
              setState(() => _isLoading = true);
              try {
                final response = await ClientAppService().createClientApp({
                  'name': _nameController.text,
                  'description': _descriptionController.text,
                  'redirect_uris': [_redirectUriController.text],
                  'scopes': _selectedScopes,
                  'environment': _environment,
                });
                
                final clientData = response['client'] as Map<String, dynamic>;
                
                setState(() {
                  _generatedClientId = clientData['client_id'] as String;
                  _generatedClientSecret = response['raw_secret'] as String;
                  _isCreated = true;
                  _isLoading = false;
                });

                // Refresh the list
                ref.invalidate(clientAppListProvider);
              } catch (e) {
                setState(() => _isLoading = false);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to create client: $e')),
                  );
                }
              }
            }
          },
          child: _isLoading 
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
            : const Text('Create'),
        ),
      ],
    );
  }

  Widget _buildCodeSnippet(String label, String value, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard.withValues(alpha: 0.5) : AppTheme.lightBackground,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: isDark ? AppTheme.darkBorder : AppTheme.border),
          ),
          child: SelectableText(
            value,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _ClientDetailDialog extends StatelessWidget {
  final ClientApp client;

  const _ClientDetailDialog({required this.client});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dateFormat = DateFormat('MMM d, yyyy HH:mm');

    return AlertDialog(
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Center(
              child: Text(
                client.name[0].toUpperCase(),
                style: const TextStyle(
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(client.name)),
        ],
      ),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Client ID', client.clientId, isDark),
              _buildDetailRow('Status', null, isDark,
                  widget: UserStatusBadge(status: client.status)),
              _buildDetailRow('Environment', null, isDark,
                  widget: EnvironmentBadge(environment: client.environment)),
              if (client.description != null)
                _buildDetailRow('Description', client.description!, isDark),
              _buildDetailRow(
                  'Created', dateFormat.format(client.createdAt), isDark),
              _buildDetailRow(
                  'Updated', dateFormat.format(client.updatedAt), isDark),
              if (client.lastUsedAt != null)
                _buildDetailRow(
                    'Last Used', dateFormat.format(client.lastUsedAt!), isDark),
              const SizedBox(height: 16),
              Text(
                'Redirect URIs',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              ...client.redirectUris.map((uri) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      uri,
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark
                            ? AppTheme.darkTextPrimary
                            : AppTheme.textPrimary,
                      ),
                    ),
                  )),
              const SizedBox(height: 16),
              Text(
                'Scopes',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppTheme.darkTextSecondary
                      : AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: client.scopes
                    .map((scope) => StatusBadge.info(scope, small: true))
                    .toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        ElevatedButton(
          onPressed: () {},
          child: const Text('Edit'),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String? value, bool isDark,
      {Widget? widget}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color:
                    isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: widget ??
                Text(
                  value ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color:
                        isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
                  ),
                ),
          ),
        ],
      ),
    );
  }
}
