import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';

class RecallListPage extends StatelessWidget {
  const RecallListPage({this.onRefresh, super.key});

  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      usePagePadding: false,
      appBar: const AppAppBar(title: 'Recall list'),
      body: RefreshIndicator(
        color: colors.brandPrimary,
        backgroundColor: colors.surface,
        onRefresh: () async => onRefresh?.call(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.s16,
            AppSpacing.pageMargin,
            AppSpacing.s32,
          ),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: colors.textSubtle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s8),
                  Expanded(
                    child: Text(
                      'Shows patients with no visit for 14 days or a missed appointment. Snoozed for 7 days after a call.',
                      style: (textTheme.bodySmall ?? const TextStyle())
                          .copyWith(color: colors.textSecondary, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s32),
            const EmptyState(
              icon: Icons.check_circle_outline_rounded,
              title: 'All caught up',
              message:
                  'Nobody to call back. Everyone under treatment has a visit booked.',
            ),
          ],
        ),
      ),
    );
  }
}
