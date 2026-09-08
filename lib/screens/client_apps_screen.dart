import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import '../data/providers/providers.dart';
import '../data/models/models.dart';
import '../services/user_service.dart';
import '../services/client_app_service.dart';
import '../config/l10n.dart';
import '../screens/settings_screen.dart';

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
    final settingsState = ref.watch(settingsProvider);
    final lang = settingsState.settings['default_language'] as String? ?? 'en';
    final currentUser = ref.watch(currentUserProvider);
    final canManageClients = currentUser?.canManageClients ?? false;

    return Column(
      children: [
        SearchFilterBar(
          searchHint: L10n.get('Search client apps...', lang),
          searchLabel: L10n.get('Search', lang),
          clearLabel: L10n.get('Clear', lang),
          onSearchChanged: (value) {
            ref.read(clientAppListParamsProvider.notifier).state =
                params.copyWith(search: value, page: 1);
          },
          filters: [
            FilterDropdown(
              label: L10n.get('Status', lang),
              value: params.status,
              allLabel: L10n.get('All', lang),
              items: [
                DropdownMenuItem(value: 'active', child: Text(L10n.get('Active', lang))),
                DropdownMenuItem(value: 'inactive', child: Text(L10n.get('Inactive', lang))),
                DropdownMenuItem(value: 'suspended', child: Text(L10n.get('Suspended', lang))),
              ],
              onChanged: (value) {
                ref.read(clientAppListParamsProvider.notifier).state =
                    params.copyWith(status: value, page: 1);
              },
            ),
            FilterDropdown(
              label: L10n.get('Environment', lang),
              value: params.environment,
              allLabel: L10n.get('All', lang),
              items: [
                DropdownMenuItem(value: 'production', child: Text(L10n.get('Production', lang))),
                DropdownMenuItem(value: 'staging', child: Text(L10n.get('Staging', lang))),
                DropdownMenuItem(value: 'development', child: Text(L10n.get('Development', lang))),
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
          trailing: canManageClients
              ? ElevatedButton.icon(
                  onPressed: () => _showCreateClientDialog(context, lang),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(L10n.get('New Client', lang)),
                )
              : null,
        ),
        Expanded(
          child: clientsAsync.when(
            data: (response) => _buildClientsGrid(context, response, lang),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => _buildError(context, e, lang),
          ),
        ),
      ],
    );
  }

  Widget _buildClientsGrid(
      BuildContext context, PaginatedResponse<ClientApp> response, String lang) {
    final params = ref.watch(clientAppListParamsProvider);
    final currentUser = ref.watch(currentUserProvider);
    final canManageClients = currentUser?.canManageClients ?? false;
    final canRotateClientSecret = currentUser?.canRotateClientSecret ?? false;

    if (response.data.isEmpty) {
      return _buildEmptyState(context, lang, canManageClients);
    }

    return SingleChildScrollView(
      padding: context.pagePadding,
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
                  final cardWidth = (constraints.maxWidth -
                          ((crossAxisCount - 1) * 16)) /
                      crossAxisCount;

                  final menuItems = <PopupMenuEntry<String>>[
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
                  ];

                  if (canManageClients) {
                    menuItems.add(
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
                    );
                  }

                  if (canRotateClientSecret) {
                    menuItems.add(
                      PopupMenuItem(
                        value: 'rotate',
                        child: Row(
                          children: [
                            const Icon(Icons.refresh, size: 18),
                            const SizedBox(width: 8),
                            Text(L10n.get('Rotate Secret', lang)),
                          ],
                        ),
                      ),
                    );
                  }

                  if (canManageClients) {
                    menuItems.add(const PopupMenuDivider());
                    menuItems.add(
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete, size: 18, color: AppTheme.error),
                            const SizedBox(width: 8),
                            Text(L10n.get('Delete', lang),
                                style: const TextStyle(color: AppTheme.error)),
                          ],
                        ),
                      ),
                    );
                  }

                  return SizedBox(
                    width: cardWidth,
                    child: _buildClientCard(context, client, lang, menuItems),
                  );
                }).toList(),
              );
            },
          ),
          if (response.lastPage > 1) ...[
            const SizedBox(height: 24),
            _buildPagination(response, params, lang),
          ],
        ],
      ),
    );
  }

  Widget _buildClientCard(BuildContext context, ClientApp client, String lang, List<PopupMenuEntry<String>> menuItems) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final numberFormat = NumberFormat('#,###');

    return Card(
      child: InkWell(
        onTap: () => _showClientDetail(context, client, lang),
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
                    itemBuilder: (context) => menuItems,
                    onSelected: (value) {
                      if (value == 'view') {
                        _showClientDetail(context, client, lang);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  UserStatusBadge(status: client.status, lang: lang),
                  const SizedBox(width: 8),
                  EnvironmentBadge(environment: client.environment, lang: lang),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildMetric(
                      context,
                      L10n.get('Active Users', lang),
                      numberFormat.format(client.activeUsers),
                      Icons.people_outline,
                    ),
                  ),
                  Expanded(
                    child: _buildMetric(
                      context,
                      L10n.get('Requests Today', lang),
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
                  '${client.failureRate.toStringAsFixed(1)}% ${L10n.get('failure rate', lang)}',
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
      PaginatedResponse<ClientApp> response, ClientAppListParams params, String lang) {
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
        Text('${L10n.get('Page', lang)} ${response.page} ${L10n.get('of', lang)} ${response.lastPage}'),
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

  Widget _buildEmptyState(BuildContext context, String lang, bool canManageClients) {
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
            L10n.get('No data available', lang),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
            ),
          ),
          if (canManageClients) ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showCreateClientDialog(context, lang),
              icon: const Icon(Icons.add),
              label: Text(L10n.get('New Client', lang)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, Object error, String lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: AppTheme.error),
          const SizedBox(height: 16),
          Text(
            L10n.get('Failed to load dashboard stats', lang),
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
            label: Text(L10n.get('Retry', lang)),
          ),
        ],
      ),
    );
  }

  void _showCreateClientDialog(BuildContext context, String lang) {
    showDialog(
      context: context,
      builder: (context) => _CreateClientDialog(lang: lang),
    );
  }

  void _showClientDetail(BuildContext context, ClientApp client, String lang) {
    showDialog(
      context: context,
      builder: (context) => _ClientDetailDialog(client: client, lang: lang),
    );
  }
}

class _CreateClientDialog extends ConsumerStatefulWidget {
  final String lang;
  const _CreateClientDialog({required this.lang});

  @override
  ConsumerState<_CreateClientDialog> createState() => _CreateClientDialogState();
}

class _CreateClientDialogState extends ConsumerState<_CreateClientDialog> {
  final _formKey = GlobalKey<FormState>();
  final _clientIdController = TextEditingController();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _redirectUriController = TextEditingController();
  final List<String> _selectedScopes = ['openid', 'profile', 'email'];

  bool _isCreated = false;
  bool _isLoading = false;
  String _generatedClientId = '';
  String _generatedClientSecret = '';

  @override
  void dispose() {
    _clientIdController.dispose();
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
        title: Text(L10n.get('Client App Created', widget.lang)),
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
                        L10n.get('Successfully created! Please copy your credentials now. You will not be able to see the secret again.', widget.lang),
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
              _buildCodeSnippet(L10n.get('KCC ID URL (Issuer)', widget.lang), 'https://kccid.plenor.com/kccid/v1', isDark),
              const SizedBox(height: 16),
              _buildCodeSnippet(L10n.get('Client ID', widget.lang), _generatedClientId, isDark),
              const SizedBox(height: 16),
              _buildCodeSnippet(L10n.get('Client Secret', widget.lang), _generatedClientSecret, isDark),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.success.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.success.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.verified_user_outlined, color: AppTheme.success, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            L10n.get('Status: Active & Live', widget.lang),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.success,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            L10n.get('This client is immediately authorized and ready for OAuth authentication across KCC ID.', widget.lang),
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(L10n.get('Done', widget.lang)),
          ),
        ],
      );
    }

    return AlertDialog(
      title: Text(L10n.get('Create Client App', widget.lang)),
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
                  decoration: InputDecoration(
                    labelText: L10n.get('App Name', widget.lang),
                    hintText: 'My Application',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter an app name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _clientIdController,
                  decoration: InputDecoration(
                    labelText: L10n.get('Client ID (optional)', widget.lang),
                    hintText: 'e.g. senti (leave blank to auto-generate)',
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: InputDecoration(
                    labelText: L10n.get('Description (optional)', widget.lang),
                    hintText: 'Brief description of your app',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _redirectUriController,
                  decoration: InputDecoration(
                    labelText: L10n.get('Redirect URI (optional)', widget.lang),
                    hintText: 'https://myapp.com/callback',
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  L10n.get('Scopes', widget.lang),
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
                  children: ['openid', 'profile', 'email', 'phone']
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
          child: Text(L10n.get('Cancel', widget.lang)),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : () async {
            if (_formKey.currentState!.validate()) {
              setState(() => _isLoading = true);
              final messenger = ScaffoldMessenger.of(context);
              try {
                final payload = <String, dynamic>{
                  'name': _nameController.text.trim(),
                  'description': _descriptionController.text.trim(),
                  'redirect_uris': _redirectUriController.text.trim().isNotEmpty
                      ? [_redirectUriController.text.trim()]
                      : [],
                  'scopes': _selectedScopes,
                  'environment': 'production',
                };
                if (_clientIdController.text.trim().isNotEmpty) {
                  payload['client_id'] = _clientIdController.text.trim().toLowerCase();
                }

                final response = await ClientAppService().createClientApp(payload);
                
                final clientData = response['client'] as Map<String, dynamic>;
                
                if (!mounted) return;
                setState(() {
                  _generatedClientId = clientData['client_id'] as String;
                  _generatedClientSecret = response['raw_secret'] as String;
                  _isCreated = true;
                  _isLoading = false;
                });

                // Refresh the list
                ref.invalidate(clientAppListProvider);
              } catch (e) {
                if (!mounted) return;
                setState(() => _isLoading = false);
                messenger.showSnackBar(
                  SnackBar(content: Text('Failed to create client: $e')),
                );
              }
            }
          },
          child: _isLoading 
            ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
            : Text(L10n.get('Create', widget.lang)),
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

class _ClientDetailDialog extends ConsumerWidget {
  final ClientApp client;
  final String lang;

  const _ClientDetailDialog({required this.client, required this.lang});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    ref.watch(timezoneProvider);
    final tzNotifier = ref.read(timezoneProvider.notifier);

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
              _buildMetricDetailRow(L10n.get('Client ID', lang), client.clientId, isDark),
              _buildMetricDetailRow(L10n.get('Status', lang), null, isDark,
                  widget: UserStatusBadge(status: client.status, lang: lang)),
              _buildMetricDetailRow(L10n.get('Environment', lang), null, isDark,
                  widget: EnvironmentBadge(environment: client.environment, lang: lang)),
              if (client.description != null)
                _buildMetricDetailRow(L10n.get('Description', lang), client.description!, isDark),
              _buildMetricDetailRow(
                  L10n.get('Created', lang), tzNotifier.format(client.createdAt), isDark),
              _buildMetricDetailRow(
                  L10n.get('Updated', lang), tzNotifier.format(client.updatedAt), isDark),
              if (client.lastUsedAt != null)
                _buildMetricDetailRow(
                    L10n.get('Last Active', lang), tzNotifier.format(client.lastUsedAt), isDark),
              const SizedBox(height: 16),
              Text(
                L10n.get('Redirect URIs', lang),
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
                L10n.get('Scopes', lang),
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
          child: Text(L10n.get('Close', lang)),
        ),
        ElevatedButton(
          onPressed: () {},
          child: Text(L10n.get('Edit', lang)),
        ),
      ],
    );
  }

  Widget _buildMetricDetailRow(String label, String? value, bool isDark,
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
