import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_elevation.dart';
import '../../../app/theme/app_spacing.dart';
import 'app_loader.dart';

/// Full-screen loading overlay that blocks pointer interactions while an
/// asynchronous operation is in progress.
class AppBlockingOverlay extends StatelessWidget {
  /// Creates an [AppBlockingOverlay].
  const AppBlockingOverlay({
    required this.isLoading,
    required this.child,
    this.message,
    super.key,
  });

  /// Shows the modal scrim and spinner when true.
  final bool isLoading;

  /// Underlying page content.
  final Widget child;

  /// Optional localized status message shown inside the loading card.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Stack(
      children: <Widget>[
        child,
        if (isLoading)
          Positioned.fill(
            child: BlockSemantics(
              child: Semantics(
                label: message,
                child: AbsorbPointer(
                  absorbing: true,
                  child: ColoredBox(
                    color: colors.scrim,
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 260),
                        margin: const EdgeInsets.all(AppSpacing.s24),
                        padding: const EdgeInsets.all(AppSpacing.s20),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusCard,
                          ),
                          boxShadow: AppElevation.level3,
                        ),
                        child: AppLoader(message: message),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
