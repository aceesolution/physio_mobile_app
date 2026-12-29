import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/patient_details_models.dart';
import '../widgets/patient_details_header.dart';
import '../widgets/patient_rehab_plan_card.dart';
import '../widgets/patient_today_visit_card.dart';

/// Patient profile details screen displaying identity card, Call button,
/// four clinical tabs (`Overview`, `Sessions`, `Assessments`, `Billing`),
/// active rehab plan, today's visit card, and sticky `Book Next Session` CTA.
class PatientDetailsPage extends StatelessWidget {
  /// Creates a [PatientDetailsPage].
  const PatientDetailsPage({
    required this.strings,
    this.profile,
    this.overviewTab,
    this.rehabPlan,
    this.todayVisit,
    this.sessionsTab,
    this.assessmentsTab,
    this.billingTab,
    this.isLoading = false,
    this.errorMessage,
    this.banner,
    this.onMoreTap,
    this.onCall,
    this.onRehabPlanTap,
    this.onVisitSecondaryAction,
    this.onVisitPrimaryAction,
    this.onBookNextSession,
    this.onRetry,
    super.key,
  });

  /// Localized copy bundle.
  final PatientDetailsScreenStrings strings;

  /// Core patient identity and status summary.
  final PatientDetailsProfile? profile;

  /// Optional custom body replacing the default Overview tab content.
  final Widget? overviewTab;

  /// Active rehabilitation plan displayed on the Overview tab.
  final PatientRehabPlan? rehabPlan;

  /// Today's visit summary displayed on the Overview tab.
  final PatientTodayVisit? todayVisit;

  /// Optional custom body for the Sessions tab.
  final Widget? sessionsTab;

  /// Optional custom body for the Assessments tab.
  final Widget? assessmentsTab;

  /// Optional custom body for the Billing tab.
  final Widget? billingTab;

  /// Shows loading placeholders when true.
  final bool isLoading;

  /// Non-null message switches the body to [ErrorView].
  final String? errorMessage;

  /// Optional inline banner rendered directly below the app bar.
  final Widget? banner;

  /// Called when the overflow `⋮` icon in the app bar is tapped.
  final VoidCallback? onMoreTap;

  /// Called when the full-width Call button is tapped.
  final VoidCallback? onCall;

  /// Optional tap callback for the rehab plan card.
  final VoidCallback? onRehabPlanTap;

  /// Callback for the secondary button on today's visit card.
  final VoidCallback? onVisitSecondaryAction;

  /// Callback for the primary button on today's visit card.
  final VoidCallback? onVisitPrimaryAction;

  /// Callback for the sticky `Book Next Session` CTA.
  final VoidCallback? onBookNextSession;

  /// Retry callback passed to [ErrorView].
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final scrollableTabs = screenWidth < 380 || textScale > 1.15;

    final body = AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: isLoading
          ? const KeyedSubtree(
              key: ValueKey<String>('loading'),
              child: _DetailsSkeleton(),
            )
          : (errorMessage != null || profile == null)
          ? KeyedSubtree(
              key: const ValueKey<String>('error'),
              child: ErrorView(
                title: strings.errorTitle,
                message: errorMessage,
                retryLabel: strings.errorRetryLabel,
                onRetry: onRetry,
              ),
            )
          : Column(
              key: const ValueKey<String>('content'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.s16,
                    AppSpacing.pageMargin,
                    AppSpacing.s12,
                  ),
                  child: PatientDetailsHeader(
                    profile: profile!,
                    callLabel: strings.callLabel,
                    onCall: onCall,
                  ),
                ),
                AppTabBar(
                  isScrollable: scrollableTabs,
                  items: <AppTabItem>[
                    AppTabItem(label: strings.tabOverview),
                    AppTabItem(label: strings.tabSessions),
                    AppTabItem(label: strings.tabAssessments),
                    AppTabItem(label: strings.tabBilling),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: <Widget>[
                      overviewTab ??
                          _OverviewTab(
                            strings: strings,
                            rehabPlan: rehabPlan,
                            todayVisit: todayVisit,
                            onRehabPlanTap: onRehabPlanTap,
                            onVisitSecondaryAction: onVisitSecondaryAction,
                            onVisitPrimaryAction: onVisitPrimaryAction,
                          ),
                      sessionsTab ??
                          _EmptyTabPlaceholder(
                            icon: Icons.history_rounded,
                            title: strings.emptyTabTitle,
                            message: strings.emptyTabMessage,
                          ),
                      assessmentsTab ??
                          _EmptyTabPlaceholder(
                            icon: Icons.assignment_outlined,
                            title: strings.emptyTabTitle,
                            message: strings.emptyTabMessage,
                          ),
                      billingTab ??
                          _EmptyTabPlaceholder(
                            icon: Icons.receipt_long_outlined,
                            title: strings.emptyTabTitle,
                            message: strings.emptyTabMessage,
                          ),
                    ],
                  ),
                ),
              ],
            ),
    );

    return DefaultTabController(
      length: 4,
      child: AppScaffold(
        usePagePadding: false,
        banner: banner,
        appBar: AppAppBar(
          title: strings.pageTitle,
          actions: <Widget>[
            if (onMoreTap != null)
              AppIconButton(
                icon: Icons.more_vert_rounded,
                tooltip: strings.moreTooltip,
                onPressed: onMoreTap,
              ),
          ],
        ),
        bottomActionBar: isLoading || errorMessage != null || profile == null
            ? null
            : AppBottomActionBar(
                primaryLabel: strings.bookNextSessionLabel,
                onPrimary: onBookNextSession,
                isPrimaryEnabled: onBookNextSession != null,
                respectKeyboardInsets: false,
              ),
        body: body,
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({
    required this.strings,
    this.rehabPlan,
    this.todayVisit,
    this.onRehabPlanTap,
    this.onVisitSecondaryAction,
    this.onVisitPrimaryAction,
  });

  final PatientDetailsScreenStrings strings;
  final PatientRehabPlan? rehabPlan;
  final PatientTodayVisit? todayVisit;
  final VoidCallback? onRehabPlanTap;
  final VoidCallback? onVisitSecondaryAction;
  final VoidCallback? onVisitPrimaryAction;

  @override
  Widget build(BuildContext context) {
    if (rehabPlan == null && todayVisit == null) {
      return _EmptyTabPlaceholder(
        icon: Icons.info_outline_rounded,
        title: strings.emptyTabTitle,
        message: strings.emptyTabMessage,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.pageMargin,
        AppSpacing.s16,
        AppSpacing.pageMargin,
        AppSpacing.s24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (rehabPlan != null) ...<Widget>[
            PatientRehabPlanCard(plan: rehabPlan!, onTap: onRehabPlanTap),
            const SizedBox(height: AppSpacing.s12),
          ],
          if (todayVisit != null)
            PatientTodayVisitCard(
              title: strings.todayVisitTitle,
              visit: todayVisit!,
              onSecondaryAction: onVisitSecondaryAction,
              onPrimaryAction: onVisitPrimaryAction,
            ),
        ],
      ),
    );
  }
}

class _EmptyTabPlaceholder extends StatelessWidget {
  const _EmptyTabPlaceholder({
    required this.icon,
    required this.title,
    this.message,
  });

  final IconData icon;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s16),
      child: EmptyState(icon: icon, title: title, message: message),
    );
  }
}

class _DetailsSkeleton extends StatelessWidget {
  const _DetailsSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.pageMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    SkeletonBox(height: 48, isCircle: true),
                    SizedBox(width: AppSpacing.s12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          SkeletonLine(widthFactor: 0.60, height: 16),
                          SizedBox(height: AppSpacing.s8),
                          SkeletonLine(widthFactor: 0.40, height: 12),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppSpacing.s16),
                SkeletonBox(height: 48),
              ],
            ),
          ),
          SizedBox(height: AppSpacing.s16),
          SkeletonBox(height: 120),
          SizedBox(height: AppSpacing.s12),
          SkeletonBox(height: 110),
        ],
      ),
    );
  }
}
