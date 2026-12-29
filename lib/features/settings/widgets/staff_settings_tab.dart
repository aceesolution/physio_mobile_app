import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';

class StaffSettingsTab extends StatelessWidget {
  const StaffSettingsTab({
    this.staffCards = const <Widget>[],
    this.emptyTitle = 'No staff members yet',
    this.emptyMessage = 'Staff accounts and roles will appear here.',
    this.addStaffLabel = 'Add staff',
    this.onAddStaff,
    super.key,
  });

  final List<Widget> staffCards;
  final String emptyTitle;
  final String emptyMessage;
  final String addStaffLabel;
  final VoidCallback? onAddStaff;

  @override
  Widget build(BuildContext context) {
    if (staffCards.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          child: EmptyState(
            icon: Icons.groups_outlined,
            title: emptyTitle,
            message: emptyMessage,
            actionLabel: onAddStaff != null ? addStaffLabel : null,
            onAction: onAddStaff,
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
        ...List<Widget>.generate(staffCards.length, (index) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: index < staffCards.length - 1 ? AppSpacing.s12 : 0,
            ),
            child: staffCards[index],
          );
        }),
        if (onAddStaff != null) ...<Widget>[
          const SizedBox(height: AppSpacing.s20),
          AppButton(
            label: addStaffLabel,
            variant: AppButtonVariant.secondary,
            leadingIcon: Icons.person_add_alt_1_outlined,
            isFullWidth: true,
            onPressed: onAddStaff,
          ),
        ],
      ],
    );
  }
}
