import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({
    required this.clinicName,
    this.monogram,
    this.tagline,
    this.logo,
    super.key,
  });

  final String clinicName;
  final String? monogram;
  final String? tagline;
  final Widget? logo;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        logo ??
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: colors.brandPrimary,
                borderRadius: BorderRadius.circular(16),
                boxShadow: AppElevation.level1,
              ),
              alignment: Alignment.center,
              child: monogram != null && monogram!.isNotEmpty
                  ? Text(
                      monogram!,
                      maxLines: 1,
                      style: (textTheme.titleMedium ?? const TextStyle())
                          .copyWith(
                            color: colors.onBrand,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                    )
                  : Icon(
                      Icons.local_hospital_outlined,
                      size: 26,
                      color: colors.onBrand,
                    ),
            ),
        const SizedBox(height: AppSpacing.s16),
        Text(
          clinicName,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: (textTheme.headlineLarge ?? const TextStyle()).copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        if (tagline != null && tagline!.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.s8),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s12,
              vertical: AppSpacing.s4,
            ),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
              border: Border.all(color: colors.border),
            ),
            child: Text(
              tagline!,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
