import 'package:flutter/material.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/campaigns_api_service.dart';
import '../data/campaigns_model.dart';
import '../pages/campaigns_page.dart';
import 'campaign_form_sheet.dart';
import 'campaign_preview_sheet.dart';

class CampaignsHost extends StatefulWidget {
  const CampaignsHost({this.apiService, super.key});

  final CampaignsApiService? apiService;

  @override
  State<CampaignsHost> createState() => _CampaignsHostState();
}

class _CampaignsHostState extends State<CampaignsHost> {
  static const List<AppDropdownOption<String>> _kAudienceOptions =
      <AppDropdownOption<String>>[
        AppDropdownOption<String>(
          value: 'all',
          label: 'Everyone who agreed to receive news',
        ),
        AppDropdownOption<String>(
          value: 'recent',
          label: 'Seen in the last few months',
        ),
        AppDropdownOption<String>(
          value: 'lapsed',
          label: 'Not seen for a few months',
        ),
      ];

  late final CampaignsApiService _apiService;

  List<CampaignModel> _campaigns = const <CampaignModel>[];
  List<CampaignPresetModel> _presets = const <CampaignPresetModel>[];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService ?? CampaignsApiService();
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    await Future.wait<void>(<Future<void>>[
      _loadCampaigns(),
      _loadPresets(),
    ]);
  }

  Future<void> _loadCampaigns({bool showLoader = true}) async {
    if (showLoader && mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else if (mounted) {
      setState(() => _errorMessage = null);
    }

    try {
      final fetched = await _apiService.fetchCampaigns();
      if (!mounted) return;
      setState(() {
        _campaigns = fetched;
        _isLoading = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to load campaigns. Please try again.';
      });
    }
  }

  Future<void> _loadPresets() async {
    try {
      final fetched = await _apiService.fetchPresets();
      if (!mounted) return;
      setState(() => _presets = fetched);
    } catch (_) {
      // Keep preset dropdown empty if unavailable.
    }
  }

  List<CampaignTemplateItem> _mapPresets() {
    return _presets
        .map(
          (p) => CampaignTemplateItem(
            key: p.key,
            title: p.title,
            subject: p.subject,
            body: p.body,
          ),
        )
        .toList(growable: false);
  }

  Future<void> _openNewCampaign() async {
    final formData = await CampaignFormSheet.show(
      context,
      templates: _mapPresets(),
      audienceOptions: _kAudienceOptions,
      initialAudienceId: 'all',
    );
    if (formData == null || !mounted) return;

    try {
      final created = await _apiService.createCampaign(
        title: formData.name,
        subject: formData.subject,
        body: formData.message,
        audience: formData.audienceId ?? 'all',
      );
      if (!mounted) return;
      AppSnackbar.success(context, message: 'Campaign "${created.title}" saved.');
      await _loadCampaigns(showLoader: false);
      if (!mounted) return;
      await CampaignPreviewSheet.show(
        context,
        campaign: created,
        apiService: _apiService,
        onDeleted: () => _loadCampaigns(showLoader: false),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      AppSnackbar.error(context, message: 'Unable to create campaign.');
    }
  }

  Future<void> _openCampaignPreview(CampaignListItem item) async {
    final match = _campaigns.where((c) => c.id == item.id).firstOrNull;
    if (match == null) return;

    await CampaignPreviewSheet.show(
      context,
      campaign: match,
      apiService: _apiService,
      onDeleted: () => _loadCampaigns(showLoader: false),
    );
  }

  @override
  Widget build(BuildContext context) {
    final listItems = _campaigns
        .map(
          (c) => CampaignListItem(
            id: c.id,
            name: c.title,
            subject: c.subject,
            statusLabel: c.statusLabel,
            statusTone: c.statusTone,
          ),
        )
        .toList(growable: false);

    return CampaignsPage(
      campaigns: listItems,
      audienceOptions: _kAudienceOptions,
      isLoading: _isLoading,
      errorMessage: _errorMessage,
      onRetry: _loadInitial,
      onRefresh: () async {
        await Future.wait<void>(<Future<void>>[
          _loadCampaigns(showLoader: false),
          _loadPresets(),
        ]);
      },
      onNewCampaignTap: _openNewCampaign,
      onCampaignTap: _openCampaignPreview,
    );
  }
}
