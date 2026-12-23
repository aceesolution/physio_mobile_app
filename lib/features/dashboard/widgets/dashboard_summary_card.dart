import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';

class DashboardSummaryCard extends StatelessWidget {
  const DashboardSummaryCard({
    required this.title,
    required this.rows,
    super.key,
  });

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      header: Text(
        title,
        style: (textTheme.headlineSmall ?? const TextStyle()).copyWith(
          color: colors.textPrimary,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(rows.length, (index) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: index < rows.length - 1 ? AppSpacing.s12 : 0,
            ),
            child: rows[index],
          );
        }),
      ),
    );
  }
}

class DashboardSummaryRow extends StatelessWidget {
  const DashboardSummaryRow({
    required this.label,
    required this.valueWidget,
    super.key,
  });

  factory DashboardSummaryRow.text({
    required String label,
    required String value,
    Key? key,
  }) {
    return DashboardSummaryRow(
      key: key,
      label: label,
      valueWidget: _SummaryValueText(value: value),
    );
  }

  factory DashboardSummaryRow.money({
    required String label,
    required num amount,
    required String currencySymbol,
    MoneyEmphasis emphasis = MoneyEmphasis.normal,
    Key? key,
  }) {
    return DashboardSummaryRow(
      key: key,
      label: label,
      valueWidget: MoneyText(
        amount: amount,
        currencySymbol: currencySymbol,
        showDecimals: true,
        emphasis: emphasis,
      ),
    );
  }

  final String label;
  final Widget valueWidget;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s12),
        Flexible(child: valueWidget),
      ],
    );
  }
}

class _SummaryValueText extends StatelessWidget {
  const _SummaryValueText({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Text(
      value,
      textAlign: TextAlign.end,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.tabular(
        (textTheme.titleMedium ?? const TextStyle()).copyWith(
          color: colors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
