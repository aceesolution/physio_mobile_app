import 'package:flutter/material.dart';

import '../../../app/localization/app_strings.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/campaigns_api_service.dart';
import '../data/campaigns_model.dart';

class CampaignPreviewSheet extends StatefulWidget {
  const CampaignPreviewSheet({
    required this.campaign,
    required this.apiService,
    this.onDeleted,
    super.key,
  });

  final CampaignModel campaign;
  final CampaignsApiService apiService;
  final VoidCallback? onDeleted;

  static Future<void> show(
    BuildContext context, {
    required CampaignModel campaign,
    required CampaignsApiService apiService,
    VoidCallback? onDeleted,
  }) {
    return AppBottomSheet.show<void>(
      context,
      title: campaign.title.isNotEmpty ? campaign.title : 'Campaign preview',
      showCloseButton: true,
      builder: (_) => CampaignPreviewSheet(
        campaign: campaign,
        apiService: apiService,
        onDeleted: onDeleted,
      ),
    );
  }

  @override
  State<CampaignPreviewSheet> createState() => _CampaignPreviewSheetState();
}

class _CampaignPreviewSheetState extends State<CampaignPreviewSheet> {
  CampaignPreviewModel? _preview;
  bool _loading = true;
  String? _error;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _loadPreview();
  }

  Future<void> _loadPreview() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final fetched = await widget.apiService.fetchPreview(widget.campaign.id);
      if (!mounted) return;
      setState(() {
        _preview = fetched;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Unable to load campaign preview.';
      });
    }
  }

  Future<void> _handleDelete() async {
    if (_deleting) return;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Delete draft campaign',
      message: 'Delete "${widget.campaign.title}"? This cannot be undone.',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
      icon: Icons.delete_outline_rounded,
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _deleting = true);
    try {
      await widget.apiService.deleteCampaign(widget.campaign.id);
      if (!mounted) return;
      AppSnackbar.success(context, message: 'Campaign deleted.');
      widget.onDeleted?.call();
      Navigator.of(context).pop();
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _deleting = false);
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _deleting = false);
      AppSnackbar.error(context, message: 'Unable to delete campaign.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final s = AppStrings.of(context);
    final campaign = widget.campaign;
    final preview = _preview;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s4,
            children: <Widget>[
              if (campaign.statusLabel.isNotEmpty)
                StatusBadge(
                  label: campaign.statusLabel,
                  tone: campaign.statusTone,
                ),
              if (campaign.audience.isNotEmpty)
                StatusBadge(
                  label: 'Audience: ${campaign.audience}',
                  tone: StatusTone.info,
                ),
              if (preview != null)
                StatusBadge(
                  label:
                      '${preview.recipients} recipient${preview.recipients == 1 ? '' : 's'}',
                  tone: preview.recipients > 0
                      ? StatusTone.success
                      : StatusTone.neutral,
                ),
            ],
          ),
          const AppGap.s12(),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.s16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SkeletonBox(width: double.infinity, height: 24),
                  AppGap.s12(),
                  SkeletonBox(width: double.infinity, height: 120),
                ],
              ),
            )
          else if (_error != null)
            ErrorView(
              title: s.couldNotLoadPreview,
              message: _error!,
              retryLabel: s.retry,
              onRetry: _loadPreview,
            )
          else ...<Widget>[
            AppCard(
              dense: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Text(
                    s.emailSubject.toUpperCase(),
                    style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                      color: colors.textSubtle,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    preview?.subject.isNotEmpty == true
                        ? preview!.subject
                        : campaign.subject,
                    style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const AppGap.s12(),
                  const AppDivider(),
                  const AppGap.s12(),
                  Text(
                    s.messagePreview,
                    style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                      color: colors.textSubtle,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    preview?.body.isNotEmpty == true
                        ? preview!.body
                        : campaign.body,
                    style: (textTheme.bodyMedium ?? const TextStyle()).copyWith(
                      color: colors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            if (campaign.sentAt != null && campaign.sentAt!.isNotEmpty) ...<Widget>[
              const AppGap.s8(),
              Text(
                'Sent ${campaign.sentAt!}${campaign.sentByName.isNotEmpty ? ' by ${campaign.sentByName}' : ''}',
                style: AppTextStyles.tabular(
                  (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textSubtle,
                  ),
                ),
              ),
            ],
          ],
          if (campaign.isDraft) ...<Widget>[
            const AppGap.s20(),
            AppButton(
              label: _deleting ? s.deleting : s.deleteDraft,
              leadingIcon: Icons.delete_outline_rounded,
              variant: AppButtonVariant.dangerOutline,
              isFullWidth: true,
              onPressed: _deleting ? null : _handleDelete,
            ),
          ],
        ],
      ),
    );
  }
}
