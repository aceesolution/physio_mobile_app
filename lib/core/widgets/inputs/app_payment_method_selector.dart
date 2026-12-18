import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Fixed identity presets for Nepali payment gateways.
enum AppPaymentGatewayIdentity {
  /// eSewa brand badge (`#60BB46`).
  esewa,

  /// Khalti brand badge (`#5C2D91`).
  khalti,

  /// Fonepay brand badge (`#C8102E`).
  fonepay,

  /// Neutral identity badge for cash, card, bank transfer, or custom modes.
  neutral,
}

/// Selectable payment method option for [AppPaymentMethodSelector].
@immutable
class AppPaymentMethodOption<T> {
  /// Creates an [AppPaymentMethodOption].
  const AppPaymentMethodOption({
    required this.id,
    required this.label,
    this.subtitle,
    this.icon,
    this.gateway = AppPaymentGatewayIdentity.neutral,
    this.identityColor,
    this.enabled = true,
  });

  /// Unique typed identifier for this payment method.
  final T id;

  /// Localized method title (e.g., eSewa, Khalti, Cash).
  final String label;

  /// Optional short descriptor beneath [label].
  final String? subtitle;

  /// Optional logo or icon widget rendered inside the small identity badge.
  final Widget? icon;

  /// Gateway preset resolving to the fixed clinical palette badge color.
  final AppPaymentGatewayIdentity gateway;

  /// Optional custom identity badge color overriding [gateway].
  final Color? identityColor;

  /// Whether this option can be selected.
  final bool enabled;
}

/// Two-column phone-friendly payment method grid where gateway colors appear
/// strictly on each card's small identity badge and active selection uses a
/// 10% brand tint and brand border.
class AppPaymentMethodSelector<T> extends StatelessWidget {
  /// Creates an [AppPaymentMethodSelector].
  const AppPaymentMethodSelector({
    required this.options,
    required this.selectedId,
    required this.onChanged,
    this.label,
    this.errorText,
    this.enabled = true,
    super.key,
  });

  /// Payment modes rendered in a 2-column grid.
  final List<AppPaymentMethodOption<T>> options;

  /// Currently selected option [AppPaymentMethodOption.id].
  final T? selectedId;

  /// Called when the user selects a payment method.
  final ValueChanged<T> onChanged;

  /// Optional heading above the grid.
  final String? label;

  /// Optional clinical error message beneath the grid.
  final String? errorText;

  /// Enables selection across all options when true.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasError = errorText != null && errorText!.isNotEmpty;

    final rows = <Widget>[];
    for (var i = 0; i < options.length; i += 2) {
      final left = options[i];
      final right = i + 1 < options.length ? options[i + 1] : null;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: _PaymentCard<T>(
                  option: left,
                  selected: left.id == selectedId,
                  enabled: enabled && left.enabled,
                  onTap: () => onChanged(left.id),
                ),
              ),
              const SizedBox(width: AppSpacing.s8),
              Expanded(
                child: right != null
                    ? _PaymentCard<T>(
                        option: right,
                        selected: right.id == selectedId,
                        enabled: enabled && right.enabled,
                        onTap: () => onChanged(right.id),
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
      if (i + 2 < options.length) {
        rows.add(const SizedBox(height: AppSpacing.s8));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (label != null) ...<Widget>[
          Text(
            label!,
            style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
              color: enabled ? colors.textPrimary : colors.textSubtle,
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
        ...rows,
        if (hasError) ...<Widget>[
          const SizedBox(height: AppSpacing.s8),
          Text(
            errorText!,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.danger.text,
            ),
          ),
        ],
      ],
    );
  }
}

class _PaymentCard<T> extends StatelessWidget {
  const _PaymentCard({
    required this.option,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final AppPaymentMethodOption<T> option;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final Color badgeColor =
        option.identityColor ??
        switch (option.gateway) {
          AppPaymentGatewayIdentity.esewa => colors.esewa,
          AppPaymentGatewayIdentity.khalti => colors.khalti,
          AppPaymentGatewayIdentity.fonepay => colors.fonepay,
          AppPaymentGatewayIdentity.neutral => colors.neutral.text,
        };

    final background = !enabled
        ? colors.hoverSecondary
        : (selected ? colors.brandSelectedTint : colors.surface);
    final borderColor = !enabled
        ? colors.border
        : (selected ? colors.brandPrimary : colors.inputBorder);

    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: option.label,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.all(AppSpacing.s12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              border: Border.all(color: borderColor, width: selected ? 1.5 : 1),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusBadge),
                    border: Border.all(
                      color: badgeColor.withValues(alpha: 0.35),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: IconTheme(
                    data: IconThemeData(
                      size: AppSpacing.iconMd,
                      color: enabled ? badgeColor : colors.textSubtle,
                    ),
                    child:
                        option.icon ??
                        Icon(
                          Icons.account_balance_wallet_outlined,
                          size: AppSpacing.iconMd,
                          color: enabled ? badgeColor : colors.textSubtle,
                        ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        option.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: (textTheme.labelLarge ?? const TextStyle())
                            .copyWith(
                              color: enabled
                                  ? colors.textPrimary
                                  : colors.textSubtle,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                      ),
                      if (option.subtitle != null) ...<Widget>[
                        const SizedBox(height: 2),
                        Text(
                          option.subtitle!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(
                                color: enabled
                                    ? colors.textSecondary
                                    : colors.textSubtle,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
