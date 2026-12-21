import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';

/// Clinician and cabin group heading above appointment cards on the Today view.
class TodayDoctorQueueHeader extends StatelessWidget {
  /// Creates a [TodayDoctorQueueHeader].
  const TodayDoctorQueueHeader({
    required this.label,
    this.icon = Icons.medical_services_outlined,
    super.key,
  });

  /// Pre-formatted doctor and cabin string.
  final String label;

  /// Leading clinical icon.
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.s8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: AppSpacing.iconMd, color: colors.info.text),
          const SizedBox(width: AppSpacing.s8),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: (textTheme.titleMedium ?? const TextStyle()).copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
