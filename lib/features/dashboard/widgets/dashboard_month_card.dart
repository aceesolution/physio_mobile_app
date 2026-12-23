import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';

class DashboardMonthCard extends StatelessWidget {
  const DashboardMonthCard({
    required this.title,
    required this.collectedLabel,
    required this.collectedAmount,
    required this.visitsLabel,
    required this.visitsValue,
    required this.newPatientsLabel,
    required this.newPatientsValue,
    required this.currencySymbol,
    required this.topConditionsTitle,
    required this.topConditionsEmptyText,
    required this.topReferrersTitle,
    required this.topReferrersEmptyText,
    required this.visitsPerPhysioTitle,
    required this.visitsPerPhysioEmptyText,
    this.subtitle,
    this.topConditions = const <MapEntry<String, String>>[],
    this.topReferrers = const <MapEntry<String, String>>[],
    this.visitsPerPhysio = const <MapEntry<String, String>>[],
    super.key,
  });

  final String title;
  final String? subtitle;
  final String collectedLabel;
  final num collectedAmount;
  final String visitsLabel;
  final String visitsValue;
  final String newPatientsLabel;
  final String newPatientsValue;
  final String currencySymbol;
  final String topConditionsTitle;
  final String topConditionsEmptyText;
  final List<MapEntry<String, String>> topConditions;
  final String topReferrersTitle;
  final String topReferrersEmptyText;
  final List<MapEntry<String, String>> topReferrers;
  final String visitsPerPhysioTitle;
  final String visitsPerPhysioEmptyText;
  final List<MapEntry<String, String>> visitsPerPhysio;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          SectionHeader(title: title, subtitle: subtitle),
          const SizedBox(height: AppSpacing.s16),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final collectedTile = _MonthMetricTile(
                label: collectedLabel,
                valueWidget: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: MoneyText(
                    amount: collectedAmount,
                    currencySymbol: currencySymbol,
                    showDecimals: true,
                    emphasis: MoneyEmphasis.normal,
                    style: textTheme.headlineSmall ?? const TextStyle(),
                  ),
                ),
              );
              final visitsTile = _MonthMetricTile(
                label: visitsLabel,
                valueWidget: _TabularMetricText(value: visitsValue),
              );
              final newPatientsTile = _MonthMetricTile(
                label: newPatientsLabel,
                valueWidget: _TabularMetricText(value: newPatientsValue),
              );

              if (constraints.maxWidth < 300 || textScale > 1.15) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    collectedTile,
                    const SizedBox(height: AppSpacing.s8),
                    Row(
                      children: <Widget>[
                        Expanded(child: visitsTile),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(child: newPatientsTile),
                      ],
                    ),
                  ],
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(child: collectedTile),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(child: visitsTile),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(child: newPatientsTile),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.s20),
          const AppDivider(),
          const SizedBox(height: AppSpacing.s16),
          _RankingSection(
            title: topConditionsTitle,
            emptyText: topConditionsEmptyText,
            entries: topConditions,
          ),
          const SizedBox(height: AppSpacing.s16),
          _RankingSection(
            title: topReferrersTitle,
            emptyText: topReferrersEmptyText,
            entries: topReferrers,
          ),
          const SizedBox(height: AppSpacing.s16),
          _RankingSection(
            title: visitsPerPhysioTitle,
            emptyText: visitsPerPhysioEmptyText,
            entries: visitsPerPhysio,
          ),
        ],
      ),
    );
  }
}

class _MonthMetricTile extends StatelessWidget {
  const _MonthMetricTile({required this.label, required this.valueWidget});

  final String label;
  final Widget valueWidget;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s12),
      decoration: BoxDecoration(
        color: colors.canvas,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          valueWidget,
        ],
      ),
    );
  }
}

class _TabularMetricText extends StatelessWidget {
  const _TabularMetricText({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    return Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyles.tabular(
        (textTheme.headlineSmall ?? const TextStyle()).copyWith(
          color: colors.textPrimary,
        ),
      ),
    );
  }
}

class _RankingSection extends StatelessWidget {
  const _RankingSection({
    required this.title,
    required this.emptyText,
    required this.entries,
  });

  final String title;
  final String emptyText;
  final List<MapEntry<String, String>> entries;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          title.toUpperCase(),
          style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
            color: colors.textSecondary,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: AppSpacing.s8),
        if (entries.isEmpty)
          Text(
            emptyText,
            style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
              color: colors.textSubtle,
            ),
          )
        else
          ...List<Widget>.generate(entries.length, (index) {
            final entry = entries[index];
            return Padding(
              padding: EdgeInsets.only(
                bottom: index < entries.length - 1 ? AppSpacing.s8 : 0,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      entry.key,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.bodyMedium ?? const TextStyle())
                          .copyWith(color: colors.textPrimary),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Text(
                    entry.value,
                    style: AppTextStyles.tabular(
                      (textTheme.labelLarge ?? const TextStyle()).copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
