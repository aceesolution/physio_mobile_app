import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../utils/money.dart';

/// Semantic financial emphasis for [MoneyText].
enum MoneyEmphasis {
  /// Standard primary text color (`#111827`).
  normal,

  /// Outstanding / overdue balance rendered in clinical danger (`#DC2626`).
  due,

  /// Paid / credit balance rendered in clinical success (`#16A34A`).
  credit,

  /// Pending / attention amount rendered in clinical warning (`#D97706`).
  warning,
}

/// Formatted Nepali currency display using Indian/Nepali digit grouping
/// (`12,34,567.00`) and tabular figures.
class MoneyText extends StatelessWidget {
  /// Creates a [MoneyText].
  const MoneyText({
    required this.amount,
    this.currencySymbol,
    this.showDecimals = true,
    this.emphasis = MoneyEmphasis.normal,
    this.style,
    this.textAlign,
    this.maxLines = 1,
    super.key,
  });

  /// Monetary amount in rupees.
  final num amount;

  /// Optional currency prefix passed by caller (e.g. `"Rs."`).
  final String? currencySymbol;

  /// Whether to render two decimal places (defaults to true).
  final bool showDecimals;

  /// Clinical color emphasis (`normal`, `due`, or `credit`).
  final MoneyEmphasis emphasis;

  /// Optional base text style; tabular figures are always enforced.
  final TextStyle? style;

  /// Optional text alignment.
  final TextAlign? textAlign;

  /// Maximum lines before ellipsis (defaults to `1`).
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final Color color = switch (emphasis) {
      MoneyEmphasis.normal => colors.textPrimary,
      MoneyEmphasis.due => colors.danger.text,
      MoneyEmphasis.credit => colors.success.text,
      MoneyEmphasis.warning => colors.warning.text,
    };

    final formatted = currencySymbol != null && currencySymbol!.isNotEmpty
        ? Money.format(
            amount,
            symbol: currencySymbol!,
            showDecimals: showDecimals,
          )
        : Money.formatPlain(amount, showDecimals: showDecimals);

    final baseStyle =
        style ??
        (textTheme.bodyMedium ?? const TextStyle()).copyWith(
          fontWeight: FontWeight.w500,
        );

    return Text(
      formatted,
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      textAlign: textAlign,
      style: AppTextStyles.tabular(baseStyle.copyWith(color: color)),
    );
  }
}
