import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../widgets/dashboard_kpi_grid.dart';
import '../widgets/dashboard_loading_skeleton.dart';
import '../widgets/dashboard_month_card.dart';
import '../widgets/dashboard_setup_card.dart';
import '../widgets/dashboard_summary_card.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({
    required this.onRefresh,
    this.pageTitle = 'Dashboard',
    this.greetingText,
    this.headlineText,
    this.bsDateText,
    this.viewWebsiteLabel = 'View website',
    this.onViewWebsiteTap,
    this.onBookTap,
    this.onNewPatientTap,
    this.bookTooltip = 'Book',
    this.newPatientTooltip = 'New patient',
    this.alertText,
    this.alertTone = StatusTone.warning,
    this.onAlertTap,
    this.currencySymbol = 'Rs.',
    this.kpiAppointmentsTitle = 'Appointments today',
    this.kpiNewPatientsTitle = 'New patients today',
    this.kpiCollectedTitle = 'Collected today',
    this.kpiDuesTitle = 'Dues to collect',
    this.appointmentsValue,
    this.appointmentsSubtext,
    this.newPatientsValue,
    this.newPatientsSubtext,
    this.collectedAmount,
    this.collectedSubtext,
    this.duesAmount,
    this.duesSubtext,
    this.onAppointmentsKpiTap,
    this.onNewPatientsKpiTap,
    this.onCollectedKpiTap,
    this.onDuesKpiTap,
    this.comingUpTitle = 'Coming up today',
    this.openTodayLabel = 'Open Today',
    this.onOpenTodayTap,
    this.upcomingItems = const <Widget>[],
    this.upcomingEmptyTitle = 'No more appointments today',
    this.upcomingEmptyMessage = 'New bookings for today will show up here.',
    this.setupTitle = 'Finish setting up',
    this.setupCompletedSteps,
    this.setupTotalSteps,
    this.setupNextStepLabel,
    this.setupCtaLabel = 'Continue setup',
    this.onContinueSetupTap,
    this.monthTitle,
    this.monthSubtitle,
    this.monthCollectedLabel = 'Collected',
    this.monthCollectedAmount,
    this.monthVisitsLabel = 'Visits',
    this.monthVisitsValue,
    this.monthNewPatientsLabel = 'New patients',
    this.monthNewPatientsValue,
    this.topConditionsTitle = 'Top conditions',
    this.topConditionsEmptyText = 'No new cases yet',
    this.topConditions = const <MapEntry<String, String>>[],
    this.topReferrersTitle = 'Top referring doctors',
    this.topReferrersEmptyText = 'No referrals yet',
    this.topReferrers = const <MapEntry<String, String>>[],
    this.visitsPerPhysioTitle = 'Visits per physio',
    this.visitsPerPhysioEmptyText = 'No visits yet',
    this.visitsPerPhysio = const <MapEntry<String, String>>[],
    this.myWorkTitle = 'My work',
    this.myWorkRows = const <Widget>[],
    this.billingTitle = 'Billing today',
    this.billingRows = const <Widget>[],
    this.isLoading = false,
    this.errorTitle = 'Could not load dashboard',
    this.errorMessage,
    this.errorRetryLabel = 'Retry',
    this.onRetry,
    super.key,
  });

  final String pageTitle;
  final String? greetingText;
  final String? headlineText;
  final String? bsDateText;
  final String viewWebsiteLabel;
  final VoidCallback? onViewWebsiteTap;
  final VoidCallback? onBookTap;
  final VoidCallback? onNewPatientTap;
  final String bookTooltip;
  final String newPatientTooltip;
  final String? alertText;
  final StatusTone alertTone;
  final VoidCallback? onAlertTap;
  final String currencySymbol;
  final String kpiAppointmentsTitle;
  final String kpiNewPatientsTitle;
  final String kpiCollectedTitle;
  final String kpiDuesTitle;
  final String? appointmentsValue;
  final String? appointmentsSubtext;
  final String? newPatientsValue;
  final String? newPatientsSubtext;
  final num? collectedAmount;
  final String? collectedSubtext;
  final num? duesAmount;
  final String? duesSubtext;
  final VoidCallback? onAppointmentsKpiTap;
  final VoidCallback? onNewPatientsKpiTap;
  final VoidCallback? onCollectedKpiTap;
  final VoidCallback? onDuesKpiTap;
  final String comingUpTitle;
  final String openTodayLabel;
  final VoidCallback? onOpenTodayTap;
  final List<Widget> upcomingItems;
  final String upcomingEmptyTitle;
  final String upcomingEmptyMessage;
  final String setupTitle;
  final int? setupCompletedSteps;
  final int? setupTotalSteps;
  final String? setupNextStepLabel;
  final String setupCtaLabel;
  final VoidCallback? onContinueSetupTap;
  final String? monthTitle;
  final String? monthSubtitle;
  final String monthCollectedLabel;
  final num? monthCollectedAmount;
  final String monthVisitsLabel;
  final String? monthVisitsValue;
  final String monthNewPatientsLabel;
  final String? monthNewPatientsValue;
  final String topConditionsTitle;
  final String topConditionsEmptyText;
  final List<MapEntry<String, String>> topConditions;
  final String topReferrersTitle;
  final String topReferrersEmptyText;
  final List<MapEntry<String, String>> topReferrers;
  final String visitsPerPhysioTitle;
  final String visitsPerPhysioEmptyText;
  final List<MapEntry<String, String>> visitsPerPhysio;
  final String myWorkTitle;
  final List<Widget> myWorkRows;
  final String billingTitle;
  final List<Widget> billingRows;
  final bool isLoading;
  final String errorTitle;
  final String? errorMessage;
  final String errorRetryLabel;
  final VoidCallback? onRetry;
  final RefreshCallback onRefresh;

  bool get _hasKpis =>
      appointmentsValue != null ||
      newPatientsValue != null ||
      collectedAmount != null ||
      duesAmount != null;

  bool get _hasHeader =>
      (greetingText != null && greetingText!.isNotEmpty) ||
      (headlineText != null && headlineText!.isNotEmpty) ||
      (bsDateText != null && bsDateText!.isNotEmpty) ||
      onViewWebsiteTap != null;

  bool get _hasSetup =>
      setupCompletedSteps != null &&
      setupTotalSteps != null &&
      onContinueSetupTap != null;

  bool get _hasMonth =>
      monthTitle != null &&
      monthTitle!.isNotEmpty &&
      (monthCollectedAmount != null ||
          monthVisitsValue != null ||
          monthNewPatientsValue != null);

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return AppScaffold(
      usePagePadding: false,
      appBar: AppAppBar(
        title: pageTitle,
        actions: <Widget>[
          if (onBookTap != null)
            AppIconButton(
              icon: Icons.event_available_outlined,
              tooltip: bookTooltip,
              onPressed: onBookTap,
            ),
          if (onNewPatientTap != null)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.s8),
              child: AppIconButton(
                icon: Icons.person_add_alt_1_outlined,
                tooltip: newPatientTooltip,
                variant: AppIconButtonVariant.tonal,
                onPressed: onNewPatientTap,
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        color: colors.brandPrimary,
        backgroundColor: colors.surface,
        onRefresh: onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            AppSpacing.s16,
            AppSpacing.pageMargin,
            AppSpacing.s24,
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: isLoading
                ? const KeyedSubtree(
                    key: ValueKey<String>('loading'),
                    child: DashboardLoadingSkeleton(),
                  )
                : (errorMessage != null && !_hasKpis)
                ? KeyedSubtree(
                    key: const ValueKey<String>('error'),
                    child: ErrorView(
                      title: errorTitle,
                      message: errorMessage,
                      retryLabel: errorRetryLabel,
                      onRetry: onRetry,
                    ),
                  )
                : Column(
                    key: const ValueKey<String>('content'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (_hasHeader) ...<Widget>[
                        _DashboardGreetingHeader(
                          greetingText: greetingText,
                          headlineText: headlineText,
                          bsDateText: bsDateText,
                          viewWebsiteLabel: viewWebsiteLabel,
                          onViewWebsiteTap: onViewWebsiteTap,
                        ),
                        const SizedBox(height: AppSpacing.s16),
                      ],
                      if (alertText != null &&
                          alertText!.isNotEmpty) ...<Widget>[
                        _TappableAlertBanner(
                          title: alertText!,
                          tone: alertTone,
                          onTap: onAlertTap,
                        ),
                        const SizedBox(height: AppSpacing.s16),
                      ],
                      if (_hasKpis) ...<Widget>[
                        DashboardKpiGrid(
                          appointmentsTitle: kpiAppointmentsTitle,
                          newPatientsTitle: kpiNewPatientsTitle,
                          collectedTitle: kpiCollectedTitle,
                          duesTitle: kpiDuesTitle,
                          currencySymbol: currencySymbol,
                          appointmentsValue: appointmentsValue ?? '0',
                          appointmentsSubtext: appointmentsSubtext ?? '',
                          newPatientsValue: newPatientsValue ?? '0',
                          newPatientsSubtext: newPatientsSubtext,
                          collectedAmount: collectedAmount ?? 0,
                          collectedSubtext: collectedSubtext ?? '',
                          duesAmount: duesAmount ?? 0,
                          duesSubtext: duesSubtext ?? '',
                          onAppointmentsTap: onAppointmentsKpiTap,
                          onNewPatientsTap: onNewPatientsKpiTap,
                          onCollectedTap: onCollectedKpiTap,
                          onDuesTap: onDuesKpiTap,
                        ),
                        const SizedBox(height: AppSpacing.s16),
                      ],
                      AppCard(
                        header: SectionHeader(
                          title: comingUpTitle,
                          actionLabel: onOpenTodayTap != null
                              ? openTodayLabel
                              : null,
                          onAction: onOpenTodayTap,
                        ),
                        child: upcomingItems.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: AppSpacing.s12,
                                ),
                                child: Row(
                                  children: <Widget>[
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: colors.canvas,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: colors.border,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.event_available_outlined,
                                        size: 20,
                                        color: colors.textSubtle,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.s12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Text(
                                            upcomingEmptyTitle,
                                            style:
                                                (Theme.of(context)
                                                            .textTheme
                                                            .titleSmall ??
                                                        const TextStyle())
                                                    .copyWith(
                                                      color: colors.textPrimary,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            upcomingEmptyMessage,
                                            style:
                                                (Theme.of(
                                                          context,
                                                        ).textTheme.bodySmall ??
                                                        const TextStyle())
                                                    .copyWith(
                                                      color:
                                                          colors.textSecondary,
                                                    ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: List<Widget>.generate(
                                  upcomingItems.length,
                                  (index) => Padding(
                                    padding: EdgeInsets.only(
                                      bottom: index < upcomingItems.length - 1
                                          ? AppSpacing.s12
                                          : 0,
                                    ),
                                    child: upcomingItems[index],
                                  ),
                                ),
                              ),
                      ),
                      if (_hasSetup) ...<Widget>[
                        const SizedBox(height: AppSpacing.s16),
                        DashboardSetupCard(
                          title: setupTitle,
                          completedSteps: setupCompletedSteps!,
                          totalSteps: setupTotalSteps!,
                          nextStepLabel: setupNextStepLabel,
                          ctaLabel: setupCtaLabel,
                          onContinue: onContinueSetupTap!,
                        ),
                      ],
                      if (_hasMonth) ...<Widget>[
                        const SizedBox(height: AppSpacing.s16),
                        DashboardMonthCard(
                          title: monthTitle!,
                          subtitle: monthSubtitle,
                          collectedLabel: monthCollectedLabel,
                          collectedAmount: monthCollectedAmount ?? 0,
                          visitsLabel: monthVisitsLabel,
                          visitsValue: monthVisitsValue ?? '0',
                          newPatientsLabel: monthNewPatientsLabel,
                          newPatientsValue: monthNewPatientsValue ?? '0',
                          currencySymbol: currencySymbol,
                          topConditionsTitle: topConditionsTitle,
                          topConditionsEmptyText: topConditionsEmptyText,
                          topConditions: topConditions,
                          topReferrersTitle: topReferrersTitle,
                          topReferrersEmptyText: topReferrersEmptyText,
                          topReferrers: topReferrers,
                          visitsPerPhysioTitle: visitsPerPhysioTitle,
                          visitsPerPhysioEmptyText: visitsPerPhysioEmptyText,
                          visitsPerPhysio: visitsPerPhysio,
                        ),
                      ],
                      if (myWorkRows.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.s16),
                        DashboardSummaryCard(
                          title: myWorkTitle,
                          rows: myWorkRows,
                        ),
                      ],
                      if (billingRows.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.s16),
                        DashboardSummaryCard(
                          title: billingTitle,
                          rows: billingRows,
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _DashboardGreetingHeader extends StatelessWidget {
  const _DashboardGreetingHeader({
    this.greetingText,
    this.headlineText,
    this.bsDateText,
    required this.viewWebsiteLabel,
    this.onViewWebsiteTap,
  });

  final String? greetingText;
  final String? headlineText;
  final String? bsDateText;
  final String viewWebsiteLabel;
  final VoidCallback? onViewWebsiteTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (greetingText != null && greetingText!.isNotEmpty)
          Text(
            greetingText!,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
            ),
          ),
        if (headlineText != null && headlineText!.isNotEmpty) ...<Widget>[
          const SizedBox(height: 2),
          Text(
            headlineText!,
            style: (textTheme.headlineMedium ?? const TextStyle()).copyWith(
              color: colors.textPrimary,
            ),
          ),
        ],
        if (bsDateText != null && bsDateText!.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.s4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: colors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.s4),
              Flexible(
                child: Text(
                  bsDateText!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.tabular(
                    (textTheme.bodySmall ?? const TextStyle()).copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );

    if (onViewWebsiteTap == null) return info;

    final websiteButton = AppButton(
      label: viewWebsiteLabel,
      variant: AppButtonVariant.secondary,
      size: AppButtonSize.compact,
      leadingIcon: Icons.language_rounded,
      onPressed: onViewWebsiteTap,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth < 300 || textScale > 1.2) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              info,
              const SizedBox(height: AppSpacing.s8),
              websiteButton,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(child: info),
            const SizedBox(width: AppSpacing.s8),
            websiteButton,
          ],
        );
      },
    );
  }
}

class _TappableAlertBanner extends StatelessWidget {
  const _TappableAlertBanner({
    required this.title,
    required this.tone,
    this.onTap,
  });

  final String title;
  final StatusTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final banner = AppBanner(title: title, tone: tone);
    if (onTap == null) return banner;

    return Semantics(
      button: true,
      label: title,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        child: banner,
      ),
    );
  }
}
