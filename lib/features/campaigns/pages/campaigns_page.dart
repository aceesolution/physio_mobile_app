import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/campaigns_view_models.dart';
import '../widgets/campaign_form_sheet.dart';

export '../data/campaigns_view_models.dart';

/// Pure presentation Campaigns screen under More -> Operations.
///
/// Zero static/mock records and zero API calls — all lists, dropdown options,
/// and callbacks are supplied by the caller.
class CampaignsPage extends StatelessWidget {
  const CampaignsPage({
    this.title = 'Campaigns',
    this.subtitle =
        'Festival greetings, health tips and news by email, only to patients who agreed to receive them. Each email has an unsubscribe link.',
    this.campaigns = const <CampaignListItem>[],
    this.templateOptions = const <AppDropdownOption<String>>[],
    this.audienceOptions = const <AppDropdownOption<String>>[],
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
    this.onNewCampaignTap,
    this.onNewCampaignSubmit,
    this.onCampaignTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<CampaignListItem> campaigns;
  final List<AppDropdownOption<String>> templateOptions;
  final List<AppDropdownOption<String>> audienceOptions;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onNewCampaignTap;
  final ValueChanged<CampaignFormData>? onNewCampaignSubmit;
  final ValueChanged<CampaignListItem>? onCampaignTap;

  Future<void> _openNewCampaignSheet(BuildContext context) async {
    final result = await CampaignFormSheet.show(
      context,
      templateOptions: templateOptions,
      audienceOptions: audienceOptions,
    );
    if (!context.mounted || result == null) return;
    onNewCampaignSubmit?.call(result);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);

    return AppScaffold(
      usePagePadding: false,
      appBar: AppAppBar(
        title: title == 'Campaigns' ? s.campaignsTitle : title,
      ),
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
            if (subtitle.isNotEmpty) ...<Widget>[
              Text(
                subtitle.startsWith('Festival greetings, health tips')
                    ? s.campaignsSubtitle
                    : subtitle,
                style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                  height: 1.4,
                ),
              ),
              const AppGap.s16(),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton(
                label: s.newCampaign,
                leadingIcon: Icons.add_rounded,
                onPressed: onNewCampaignTap ?? () => _openNewCampaignSheet(context),
              ),
            ),
            const AppGap.s20(),
            if (isLoading)
              const Column(
                children: <Widget>[
                  SkeletonBox(width: double.infinity, height: 84),
                  AppGap.s12(),
                  SkeletonBox(width: double.infinity, height: 84),
                ],
              )
            else if (errorMessage != null)
              ErrorView(
                title: s.couldNotLoadCampaigns,
                message: errorMessage!,
                retryLabel: s.retry,
                onRetry: onRetry,
              )
            else if (campaigns.isEmpty)
              EmptyState(
                icon: Icons.campaign_outlined,
                title: s.noCampaignsYet,
                message: s.noCampaignsMessage,
                actionLabel: s.newCampaign,
                onAction:
                    onNewCampaignTap ?? () => _openNewCampaignSheet(context),
              )
            else ...<Widget>[
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s8),
                child: Row(
                  children: <Widget>[
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: colors.info.fill,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.campaign_outlined,
                        size: 15,
                        color: colors.info.text,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Expanded(
                      child: Text(
                        s.emailCampaigns,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: (textTheme.labelMedium ?? const TextStyle())
                            .copyWith(
                              color: colors.textSecondary,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.6,
                            ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s8),
                    Text(
                      '${campaigns.length}',
                      style: AppTextStyles.tabular(
                        (textTheme.labelSmall ?? const TextStyle()).copyWith(
                          color: colors.textSubtle,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ...campaigns.map((campaign) {
                final toneColors = colors.status(campaign.statusTone);
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.s12),
                  child: AppCard(
                    padding: EdgeInsets.zero,
                    onTap: onCampaignTap != null
                        ? () => onCampaignTap!(campaign)
                        : null,
                    child: Stack(
                      children: <Widget>[
                        Positioned(
                          top: 0,
                          bottom: 0,
                          left: 0,
                          width: 3,
                          child: ColoredBox(
                            color: campaign.statusTone == StatusTone.neutral
                                ? colors.border
                                : toneColors.text,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.cardPadding + 3,
                            AppSpacing.s12,
                            AppSpacing.cardPadding,
                            AppSpacing.s12,
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final textScale = MediaQuery.textScalerOf(
                                context,
                              ).scale(1);
                              final stack =
                                  constraints.maxWidth < 260 ||
                                  textScale > 1.25;

                              final info = Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    campaign.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: (textTheme.titleMedium ??
                                            const TextStyle())
                                        .copyWith(
                                          color: colors.textPrimary,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: -0.2,
                                        ),
                                  ),
                                  if (campaign.subject.isNotEmpty) ...<Widget>[
                                    const SizedBox(height: 2),
                                    Text(
                                      campaign.subject,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: (textTheme.bodySmall ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.textSecondary,
                                          ),
                                    ),
                                  ],
                                ],
                              );

                              final trailing = Wrap(
                                spacing: AppSpacing.s8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: <Widget>[
                                  if (campaign.statusLabel.isNotEmpty)
                                    StatusBadge(
                                      label: campaign.statusLabel,
                                      tone: campaign.statusTone,
                                    ),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Text(
                                        s.open,
                                        style: (textTheme.labelMedium ??
                                                const TextStyle())
                                            .copyWith(
                                              color: colors.brandPrimary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                      Icon(
                                        Icons.chevron_right_rounded,
                                        size: 18,
                                        color: colors.brandPrimary,
                                      ),
                                    ],
                                  ),
                                ],
                              );

                              if (stack) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    info,
                                    const AppGap.s8(),
                                    const AppDivider(),
                                    const AppGap.s8(),
                                    trailing,
                                  ],
                                );
                              }

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  Expanded(child: info),
                                  const SizedBox(width: AppSpacing.s12),
                                  Flexible(child: trailing),
                                ],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
