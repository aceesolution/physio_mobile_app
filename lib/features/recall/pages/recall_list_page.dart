import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/recall_api_service.dart';
import '../data/recall_model.dart';
import '../data/recall_strings.dart';

class RecallListPage extends StatefulWidget {
  const RecallListPage({this.apiService, super.key});

  final RecallApiService? apiService;

  @override
  State<RecallListPage> createState() => _RecallListPageState();
}

class _RecallListPageState extends State<RecallListPage> {
  late final RecallApiService _api = widget.apiService ?? RecallApiService();
  RecallResponseModel? _response;
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });
    try {
      final response = await _api.fetchRecallList();
      if (!mounted) return;
      setState(() {
        _response = response;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = RecallStrings.loadErrorMessage;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final response = _response;
    final Widget content;
    if (_loading && response == null) {
      content = const Center(child: AppLoader());
    } else if (_errorMessage != null && response == null) {
      content = ErrorView(
        title: RecallStrings.loadErrorTitle,
        message: _errorMessage,
        retryLabel: RecallStrings.retryLabel,
        onRetry: _load,
      );
    } else if (response == null || response.records.isEmpty) {
      content = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: <Widget>[
          EmptyState(
            icon: Icons.check_circle_outline_rounded,
            title: RecallStrings.emptyTitle,
            message: RecallStrings.emptyMessage,
          ),
        ],
      );
    } else {
      content = ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        itemCount: response.records.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s8),
        itemBuilder: (context, index) => _RecallRecordTile(
          record: response.records[index],
          textColor: colors.textSecondary,
        ),
      );
    }

    return AppScaffold(
      appBar: const AppAppBar(title: RecallStrings.listTitle),
      body: RefreshIndicator(
        color: colors.brandPrimary,
        backgroundColor: colors.surface,
        onRefresh: _load,
        child: content,
      ),
    );
  }
}

class _RecallRecordTile extends StatelessWidget {
  const _RecallRecordTile({required this.record, required this.textColor});

  final RecallRecordModel record;
  final Color textColor;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      leading: const Icon(Icons.person_outline_rounded),
      title: Text(record.title),
      subtitle: record.details.isEmpty
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: AppSpacing.s4),
              child: Text(
                record.details.join(' · '),
                style: TextStyle(color: textColor),
              ),
            ),
    ),
  );
}
