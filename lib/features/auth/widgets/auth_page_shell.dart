import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';
import 'auth_brand_header.dart';

class AuthPageShell extends StatelessWidget {
  const AuthPageShell({
    required this.clinicName,
    required this.child,
    this.monogram,
    this.tagline,
    this.brandLogo,
    this.banner,
    this.belowCard,
    this.footerNote,
    super.key,
  });

  final String clinicName;
  final String? monogram;
  final String? tagline;
  final Widget? brandLogo;
  final Widget? banner;
  final Widget child;
  final Widget? belowCard;
  final String? footerNote;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final screen = context.screenSize;
    final cardPadding = screen.isCompact ? AppSpacing.s16 : AppSpacing.s24;
    final verticalGap = screen.adaptiveSpacing(AppSpacing.s24);

    return AppScaffold(
      usePagePadding: false,
      banner: banner,
      resizeToAvoidBottomInset: true,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pageMargin,
              vertical: AppSpacing.s24,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - AppSpacing.s24 * 2).clamp(
                  0.0,
                  double.infinity,
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    builder: (context, t, content) {
                      return Opacity(
                        opacity: t,
                        child: Transform.translate(
                          offset: Offset(0, (1 - t) * 14),
                          child: content,
                        ),
                      );
                    },
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        AuthBrandHeader(
                          clinicName: clinicName,
                          monogram: monogram,
                          tagline: tagline,
                          logo: brandLogo,
                        ),
                        SizedBox(height: verticalGap),
                        AppCard(
                          padding: EdgeInsets.all(cardPadding),
                          child: child,
                        ),
                        if (belowCard != null) ...<Widget>[
                          const SizedBox(height: AppSpacing.s12),
                          belowCard!,
                        ],
                        if (footerNote != null &&
                            footerNote!.isNotEmpty) ...<Widget>[
                          const SizedBox(height: AppSpacing.s16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              Icon(
                                Icons.shield_outlined,
                                size: AppSpacing.iconSm,
                                color: colors.textSubtle,
                              ),
                              const SizedBox(width: AppSpacing.s8),
                              Flexible(
                                child: Text(
                                  footerNote!,
                                  textAlign: TextAlign.center,
                                  style:
                                      (textTheme.bodySmall ?? const TextStyle())
                                          .copyWith(color: colors.textSubtle),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
