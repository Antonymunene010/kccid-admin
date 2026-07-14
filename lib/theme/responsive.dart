import 'package:flutter/material.dart';
import 'app_theme.dart';
import 'breakpoints.dart';

/// Shared adaptive page scaffold padding for dashboard content.
class ResponsivePage extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool scrollable;
  final CrossAxisAlignment crossAxisAlignment;

  const ResponsivePage({
    super.key,
    required this.child,
    this.padding,
    this.scrollable = true,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding ?? context.pagePadding,
      child: child,
    );

    if (!scrollable) return content;

    return SingleChildScrollView(
      padding: padding ?? context.pagePadding,
      child: child,
    );
  }
}

/// Two-column layout that stacks below [Breakpoints.tablet].
class ResponsiveSplit extends StatelessWidget {
  final Widget primary;
  final Widget secondary;
  final double spacing;
  final double breakpoint;
  final int primaryFlex;
  final int secondaryFlex;

  const ResponsiveSplit({
    super.key,
    required this.primary,
    required this.secondary,
    this.spacing = AppSpacing.xxl,
    this.breakpoint = Breakpoints.tablet,
    this.primaryFlex = 2,
    this.secondaryFlex = 1,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stack = constraints.maxWidth < breakpoint;
        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              primary,
              SizedBox(height: spacing),
              secondary,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: primaryFlex, child: primary),
            SizedBox(width: spacing),
            Expanded(flex: secondaryFlex, child: secondary),
          ],
        );
      },
    );
  }
}

/// Header row that wraps actions under the title on narrow widths.
class ResponsiveSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final double wrapBelow;

  const ResponsiveSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.wrapBelow = Breakpoints.mobile,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleStyle = TextStyle(
      fontSize: context.isMobile ? 15 : 16,
      fontWeight: FontWeight.w600,
      color: isDark ? AppTheme.darkTextPrimary : AppTheme.textPrimary,
    );
    final subtitleStyle = TextStyle(
      fontSize: 13,
      color: isDark ? AppTheme.darkTextSecondary : AppTheme.textSecondary,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final wrap = constraints.maxWidth < wrapBelow || actions.length > 2;
        final titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: titleStyle),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: subtitleStyle),
            ],
          ],
        );

        if (actions.isEmpty) return titleBlock;

        if (wrap) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              titleBlock,
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: actions,
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: titleBlock),
            ...actions.expand((a) => [const SizedBox(width: AppSpacing.sm), a]),
          ],
        );
      },
    );
  }
}

/// Soft wrapping for metadata chips/labels in list rows.
class MetaWrap extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double runSpacing;

  const MetaWrap({
    super.key,
    required this.children,
    this.spacing = AppSpacing.md,
    this.runSpacing = AppSpacing.sm,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: children,
    );
  }
}
