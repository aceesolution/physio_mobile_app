import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../../patients/data/patients_api_service.dart';
import '../data/class_session_model.dart';
import '../data/classes_api_service.dart';
import '../widgets/new_class_sheet.dart';
import 'class_detail_page.dart';

class ClassesPage extends StatefulWidget {
  const ClassesPage({
    this.apiService,
    this.patientsApiService,
    this.initialLoadFuture,
    super.key,
  });

  final ClassesApiService? apiService;
  final PatientsApiService? patientsApiService;
  final Future<ClassesResponseModel>? initialLoadFuture;

  @override
  State<ClassesPage> createState() => _ClassesPageState();
}

class _ClassesPageState extends State<ClassesPage> {
  late final ClassesApiService _api;
  List<ClassSessionModel> _classes = <ClassSessionModel>[];
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _errorMessage;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? ClassesApiService();
    _loadClasses(prefetched: widget.initialLoadFuture);
  }

  Future<void> _loadClasses({
    bool showLoader = true,
    Future<ClassesResponseModel>? prefetched,
  }) async {
    final requestId = ++_requestId;

    if (mounted) {
      setState(() {
        if (showLoader && _classes.isEmpty) {
          _isLoading = true;
          _isRefreshing = false;
        } else {
          _isRefreshing = true;
        }
        _errorMessage = null;
      });
    }

    try {
      final response = await (prefetched ?? _api.fetchClasses());
      if (!mounted || requestId != _requestId) return;

      setState(() {
        _classes = List<ClassSessionModel>.of(response.classes);
        _isLoading = false;
        _isRefreshing = false;
        _errorMessage = null;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _isRefreshing = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _isLoading = false;
        _isRefreshing = false;
        _errorMessage = 'Unable to load classes. Please try again.';
      });
    }
  }

  Future<void> _openNewClassSheet() async {
    final created = await NewClassSheet.show(context, apiService: _api);
    if (!mounted || created == null || created.isEmpty) return;
    setState(() => _classes.insertAll(0, created));
    final message = created.length == 1
        ? 'Added "${created.first.title}".'
        : 'Added ${created.length} class sessions.';
    AppSnackbar.success(context, message: message);
    _loadClasses(showLoader: false);
  }

  Future<void> _openClassDetail(ClassSessionModel session) async {
    final updated = await Navigator.of(context).push<ClassSessionModel>(
      MaterialPageRoute<ClassSessionModel>(
        builder: (_) => ClassDetailPage(
          initialSession: session,
          apiService: _api,
          patientsApiService: widget.patientsApiService,
        ),
      ),
    );
    if (!mounted || updated == null) return;
    final index = _classes.indexWhere((c) => c.id == updated.id);
    if (index != -1) {
      setState(() => _classes[index] = updated);
    }
  }

  Widget _buildBodyContent() {
    if (_isLoading) {
      return Column(
        key: const ValueKey<String>('loading'),
        children: List<Widget>.generate(
          4,
          (index) => Padding(
            padding: EdgeInsets.only(bottom: index < 3 ? AppSpacing.s12 : 0),
            child: const SkeletonBox(width: double.infinity, height: 108),
          ),
        ),
      );
    }

    if (_errorMessage != null && _classes.isEmpty) {
      return ErrorView(
        key: const ValueKey<String>('error'),
        title: 'Could not load classes',
        message: _errorMessage!,
        retryLabel: 'Retry',
        onRetry: _loadClasses,
      );
    }

    if (_classes.isEmpty) {
      return const Padding(
        key: ValueKey<String>('empty'),
        padding: EdgeInsets.only(top: AppSpacing.s32),
        child: EmptyState(
          icon: Icons.event_available_outlined,
          title: 'No classes in the next four weeks.',
          message:
              "Group sessions such as back school, pilates or balance. The leader's time is blocked for one-to-one visits.",
        ),
      );
    }

    return Column(
      key: ValueKey<String>('list-${_classes.length}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List<Widget>.generate(_classes.length, (index) {
        final session = _classes[index];
        return Padding(
          padding: EdgeInsets.only(
            bottom: index < _classes.length - 1 ? AppSpacing.s12 : 0,
          ),
          child: _ClassSessionCard(
            session: session,
            onTap: () => _openClassDetail(session),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppScaffold(
      usePagePadding: false,
      appBar: const AppAppBar(title: 'Classes'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openNewClassSheet,
        backgroundColor: colors.brandPrimary,
        foregroundColor: colors.onBrand,
        elevation: 2,
        highlightElevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        icon: const Icon(Icons.add_rounded, size: 20),
        label: Text(
          'New class',
          style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
            color: colors.onBrand,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (_isRefreshing)
            LinearProgressIndicator(
              minHeight: 2,
              color: colors.brandPrimary,
              backgroundColor: colors.border,
            ),
          Expanded(
            child: RefreshIndicator(
              color: colors.brandPrimary,
              backgroundColor: colors.surface,
              onRefresh: () => _loadClasses(showLoader: false),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageMargin,
                  AppSpacing.s16,
                  AppSpacing.pageMargin,
                  88,
                ),
                children: <Widget>[
                  if (!_isLoading &&
                      _errorMessage == null &&
                      _classes.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 2,
                        bottom: AppSpacing.s12,
                      ),
                      child: Text(
                        _classes.length == 1
                            ? '1 UPCOMING CLASS'
                            : '${_classes.length} UPCOMING CLASSES',
                        style: AppTextStyles.tabular(
                          (textTheme.labelSmall ?? const TextStyle()).copyWith(
                            color: colors.textSubtle,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 120),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: _buildBodyContent(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassSessionCard extends StatelessWidget {
  const _ClassSessionCard({required this.session, this.onTap});

  final ClassSessionModel session;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final toneColors = colors.status(session.statusTone);
    final textTheme = Theme.of(context).textTheme;
    final isCancelled = session.status.toLowerCase() == 'cancelled';
    final fillRatio = session.capacity > 0
        ? (session.booked / session.capacity).clamp(0.0, 1.0)
        : 0.0;
    final barColor = isCancelled
        ? colors.danger.text
        : session.isFull
        ? colors.warning.text
        : colors.brandPrimary;
    final metaParts = <String>[
      if (session.physioName.isNotEmpty) session.physioName,
      if (session.timeRangeLabel.isNotEmpty) session.timeRangeLabel,
    ];

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      semanticLabel: session.title,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            bottom: 0,
            left: 0,
            width: 3,
            child: ColoredBox(
              color: session.statusTone == StatusTone.neutral
                  ? colors.border
                  : toneColors.text,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(3, 0, 0, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.s16),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final textScale = MediaQuery.textScalerOf(
                        context,
                      ).scale(1);
                      final stack =
                          constraints.maxWidth < 250 || textScale > 1.25;
                      final identity = Row(
                        children: <Widget>[
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: toneColors.fill,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.groups_rounded,
                              size: 20,
                              color: toneColors.text,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  session.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      (textTheme.titleSmall ??
                                              const TextStyle())
                                          .copyWith(
                                            color: colors.textPrimary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                ),
                                if (metaParts.isNotEmpty) ...<Widget>[
                                  const SizedBox(height: 2),
                                  Text(
                                    metaParts.join(' · '),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        (textTheme.bodySmall ??
                                                const TextStyle())
                                            .copyWith(
                                              color: colors.textSecondary,
                                            ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      );

                      final badge = session.statusLabel.isNotEmpty
                          ? StatusBadge(
                              label: session.statusLabel,
                              tone: session.statusTone,
                            )
                          : null;

                      if (badge == null) return identity;
                      if (stack) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            identity,
                            const SizedBox(height: AppSpacing.s8),
                            badge,
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Expanded(child: identity),
                          const SizedBox(width: AppSpacing.s8),
                          badge,
                        ],
                      );
                    },
                  ),
                ),
                Divider(height: 1, thickness: 1, color: colors.border),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s16,
                    vertical: AppSpacing.s12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Wrap(
                              spacing: AppSpacing.s12,
                              runSpacing: AppSpacing.s4,
                              children: <Widget>[
                                if (session.displayDate.isNotEmpty)
                                  _MetaItem(
                                    icon: Icons.calendar_today_outlined,
                                    text: session.displayDate,
                                  ),
                                _MetaItem(
                                  icon: Icons.people_outline_rounded,
                                  text: session.occupancyLabel,
                                ),
                                if (session.branchName.isNotEmpty)
                                  _MetaItem(
                                    icon: Icons.location_on_outlined,
                                    text: session.branchName,
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: colors.textSubtle,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: fillRatio,
                          minHeight: 4,
                          color: barColor,
                          backgroundColor: colors.border,
                        ),
                      ),
                      if (session.notes.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 10),
                        Text(
                          session.notes,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: (textTheme.bodySmall ?? const TextStyle())
                              .copyWith(
                                color: colors.textSecondary,
                                height: 1.4,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: colors.textSubtle),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
