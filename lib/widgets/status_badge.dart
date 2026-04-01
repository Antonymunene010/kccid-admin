import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../config/l10n.dart';

enum BadgeVariant { success, warning, error, info, neutral }

class StatusBadge extends StatelessWidget {
  final String label;
  final BadgeVariant variant;
  final IconData? icon;
  final bool small;

  const StatusBadge({
    super.key,
    required this.label,
    this.variant = BadgeVariant.neutral,
    this.icon,
    this.small = false,
  });

  factory StatusBadge.success(String label, {IconData? icon, bool small = false}) {
    return StatusBadge(
      label: label,
      variant: BadgeVariant.success,
      icon: icon,
      small: small,
    );
  }

  factory StatusBadge.warning(String label, {IconData? icon, bool small = false}) {
    return StatusBadge(
      label: label,
      variant: BadgeVariant.warning,
      icon: icon,
      small: small,
    );
  }

  factory StatusBadge.error(String label, {IconData? icon, bool small = false}) {
    return StatusBadge(
      label: label,
      variant: BadgeVariant.error,
      icon: icon,
      small: small,
    );
  }

  factory StatusBadge.info(String label, {IconData? icon, bool small = false}) {
    return StatusBadge(
      label: label,
      variant: BadgeVariant.info,
      icon: icon,
      small: small,
    );
  }

  Color get _backgroundColor {
    switch (variant) {
      case BadgeVariant.success:
        return AppTheme.success.withValues(alpha: 0.1);
      case BadgeVariant.warning:
        return AppTheme.warning.withValues(alpha: 0.1);
      case BadgeVariant.error:
        return AppTheme.error.withValues(alpha: 0.1);
      case BadgeVariant.info:
        return AppTheme.info.withValues(alpha: 0.1);
      case BadgeVariant.neutral:
        return AppTheme.textMuted.withValues(alpha: 0.1);
    }
  }

  Color get _textColor {
    switch (variant) {
      case BadgeVariant.success:
        return AppTheme.success;
      case BadgeVariant.warning:
        return AppTheme.warning;
      case BadgeVariant.error:
        return AppTheme.error;
      case BadgeVariant.info:
        return AppTheme.info;
      case BadgeVariant.neutral:
        return AppTheme.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: small ? 6 : 10,
        vertical: small ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(small ? 4 : 6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: small ? 12 : 14,
              color: _textColor,
            ),
            SizedBox(width: small ? 4 : 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: small ? 11 : 12,
              fontWeight: FontWeight.w600,
              color: _textColor,
            ),
          ),
        ],
      ),
    );
  }
}

class UserStatusBadge extends StatelessWidget {
  final String status;
  final String lang;

  const UserStatusBadge({super.key, required this.status, this.lang = 'en'});

  @override
  Widget build(BuildContext context) {
    switch (status.toLowerCase()) {
      case 'active':
        return StatusBadge.success(L10n.get('Active', lang), icon: Icons.check_circle_outline);
      case 'suspended':
        return StatusBadge.error(L10n.get('Suspended', lang), icon: Icons.block);
      case 'pending':
        return StatusBadge.warning(L10n.get('Pending', lang), icon: Icons.schedule);
      default:
        return StatusBadge(label: status);
    }
  }
}

class EnvironmentBadge extends StatelessWidget {
  final String environment;
  final String lang;

  const EnvironmentBadge({super.key, required this.environment, this.lang = 'en'});

  @override
  Widget build(BuildContext context) {
    switch (environment.toLowerCase()) {
      case 'production':
        return StatusBadge.success(L10n.get('Production', lang));
      case 'staging':
        return StatusBadge.warning(L10n.get('Staging', lang));
      case 'development':
        return StatusBadge.info(L10n.get('Development', lang));
      default:
        return StatusBadge(label: environment);
    }
  }
}

class SeverityBadge extends StatelessWidget {
  final String severity;
  final String lang;

  const SeverityBadge({super.key, required this.severity, this.lang = 'en'});

  @override
  Widget build(BuildContext context) {
    switch (severity.toLowerCase()) {
      case 'critical':
        return StatusBadge.error(L10n.get('Critical', lang), icon: Icons.error);
      case 'high':
        return StatusBadge.error(L10n.get('High', lang));
      case 'medium':
        return StatusBadge.warning(L10n.get('Medium', lang));
      case 'low':
        return StatusBadge.info(L10n.get('Low', lang));
      default:
        return StatusBadge(label: severity);
    }
  }
}
