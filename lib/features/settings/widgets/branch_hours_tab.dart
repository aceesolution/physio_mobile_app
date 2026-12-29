import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';

class BranchHoursTab extends StatelessWidget {
  const BranchHoursTab({
    this.branchCards = const <Widget>[],
    this.emptyTitle = 'No branches yet',
    this.emptyMessage = 'Clinic branches and operating hours will appear here.',
    this.addBranchLabel = 'Add branch',
    this.onAddBranch,
    super.key,
  });

  final List<Widget> branchCards;
  final String emptyTitle;
  final String emptyMessage;
  final String addBranchLabel;
  final VoidCallback? onAddBranch;

  @override
  Widget build(BuildContext context) {
    if (branchCards.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          child: EmptyState(
            icon: Icons.store_mall_directory_outlined,
            title: emptyTitle,
            message: emptyMessage,
            actionLabel: onAddBranch != null ? addBranchLabel : null,
            onAction: onAddBranch,
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.s16,
        AppSpacing.pageMargin,
        AppSpacing.s32,
      ),
      children: <Widget>[
        ...List<Widget>.generate(branchCards.length, (index) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: index < branchCards.length - 1 ? AppSpacing.s12 : 0,
            ),
            child: branchCards[index],
          );
        }),
        if (onAddBranch != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s20),
          AppButton(
            label: addBranchLabel,
            variant: AppButtonVariant.secondary,
            leadingIcon: Icons.add_rounded,
            isFullWidth: true,
            onPressed: onAddBranch,
          ),
        ],
      ],
    );
  }
}
