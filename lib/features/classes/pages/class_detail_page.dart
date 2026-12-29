import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../../patients/data/patient_model.dart';
import '../../patients/data/patients_api_service.dart';
import '../data/class_session_model.dart';
import '../data/classes_api_service.dart';
import '../widgets/new_class_sheet.dart';

class ClassDetailPage extends StatefulWidget {
  const ClassDetailPage({
    required this.initialSession,
    this.apiService,
    this.patientsApiService,
    super.key,
  });

  final ClassSessionModel initialSession;
  final ClassesApiService? apiService;
  final PatientsApiService? patientsApiService;

  @override
  State<ClassDetailPage> createState() => _ClassDetailPageState();
}

class _ClassDetailPageState extends State<ClassDetailPage> {
  late final ClassesApiService _api;
  late final PatientsApiService _patientsApi;
  late ClassSessionModel _session;
  bool _isLoading = true;
  bool _isRefreshing = false;
  String? _errorMessage;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _api = widget.apiService ?? ClassesApiService();
    _patientsApi = widget.patientsApiService ?? PatientsApiService();
    _session = widget.initialSession;
    _loadDetail();
  }

  Future<void> _loadDetail({bool showLoader = true}) async {
    final requestId = ++_requestId;

    if (mounted) {
      setState(() {
        if (showLoader) {
          _isLoading = true;
          _isRefreshing = false;
        } else {
          _isRefreshing = true;
        }
        _errorMessage = null;
      });
    }

    try {
      final detail = await _api.fetchClassDetail(_session.id);
      if (!mounted || requestId != _requestId) return;
      setState(() {
        _session = detail;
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
        _errorMessage = 'Unable to load class details. Please try again.';
      });
    }
  }

  Future<void> _openEditSheet() async {
    final updated = await NewClassSheet.showEdit(
      context,
      initialClass: _session,
      apiService: _api,
    );
    if (!mounted || updated == null) return;
    setState(() => _session = updated);
    AppSnackbar.success(context, message: 'Class updated.');
  }

  Future<void> _openCancelDialog() async {
    final reason = await AppReasonDialog.show(
      context,
      title: 'Cancel class',
      message: 'All enrolled patients will be marked as cancelled.',
      reasonLabel: 'Reason',
      reasonHint: 'Enter reason for cancellation...',
      confirmLabel: 'Cancel class',
      cancelLabel: 'Keep',
      emptyErrorText: 'Please enter a reason.',
      minLengthErrorText: 'Enter at least 3 characters.',
      minLength: 3,
      maxLength: 255,
      isDestructive: true,
    );
    if (!mounted || reason == null || reason.isEmpty) return;

    setState(() => _isRefreshing = true);
    try {
      final updated = await _api.cancelClass(id: _session.id, reason: reason);
      if (!mounted) return;
      setState(() {
        _session = updated;
        _isRefreshing = false;
      });
      AppSnackbar.info(context, message: 'Class cancelled.');
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _isRefreshing = false);
      AppSnackbar.error(context, message: error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isRefreshing = false);
      AppSnackbar.error(
        context,
        message: 'Unable to cancel class. Please try again.',
      );
    }
  }

  Future<void> _openRosterStatusSheet(ClassRosterItemModel member) async {
    final updated = await AppBottomSheet.show<ClassSessionModel>(
      context,
      title: member.name.isNotEmpty ? member.name : 'Update status',
      showCloseButton: true,
      closeTooltip: 'Close',
      enableBlur: true,
      builder: (_) => _RosterStatusSheet(
        classId: _session.id,
        member: member,
        classesApi: _api,
      ),
    );
    if (!mounted || updated == null) return;
    setState(() => _session = updated);
    AppSnackbar.success(context, message: 'Booking status updated.');
  }

  Future<void> _openAddPatientSheet() async {
    final updated = await AppBottomSheet.show<ClassSessionModel>(
      context,
      title: 'Add patient',
      showCloseButton: true,
      closeTooltip: 'Close',
      enableBlur: true,
      builder: (_) => _AddRosterPatientSheet(
        classId: _session.id,
        enrolledPatientIds: _session.roster.map((r) => r.patient).toSet(),
        classesApi: _api,
        patientsApi: _patientsApi,
      ),
    );
    if (!mounted || updated == null) return;
    setState(() => _session = updated);
    AppSnackbar.success(context, message: 'Patient added to class.');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final isCancelled = _session.status.toLowerCase() == 'cancelled';
    final canAddPatient = !_isLoading && !isCancelled && !_session.isFull;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_session);
        }
      },
      child: AppScaffold(
        usePagePadding: false,
        appBar: AppAppBar(
          title: 'Class details',
          leading: Padding(
            padding: const EdgeInsets.only(left: AppSpacing.s8),
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(_session),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              constraints: const BoxConstraints(
                minWidth: AppSpacing.minTouchTarget,
                minHeight: AppSpacing.minTouchTarget,
              ),
              icon: Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: colors.textPrimary,
              ),
            ),
          ),
        ),
        floatingActionButton: canAddPatient
            ? FloatingActionButton.extended(
                onPressed: _openAddPatientSheet,
                backgroundColor: colors.brandPrimary,
                foregroundColor: colors.onBrand,
                elevation: 2,
                highlightElevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
                label: Text(
                  'Add patient',
                  style: (textTheme.labelLarge ?? const TextStyle()).copyWith(
                    color: colors.onBrand,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            : null,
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
                onRefresh: () => _loadDetail(showLoader: false),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.pageMargin,
                    AppSpacing.s16,
                    AppSpacing.pageMargin,
                    canAddPatient ? 96 : AppSpacing.s32,
                  ),
                  children: <Widget>[
                    _ClassHeroCard(session: _session),
                    if (!_isLoading && !isCancelled) ...<Widget>[
                      const AppGap.s12(),
                      _ClassActionRow(
                        enabled: !_isRefreshing,
                        onEdit: _openEditSheet,
                        onCancel: _openCancelDialog,
                      ),
                    ],
                    const AppGap.s24(),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 140),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: _isLoading
                          ? const Column(
                              key: ValueKey<String>('loading'),
                              children: <Widget>[
                                SkeletonBox(width: double.infinity, height: 68),
                                AppGap.s8(),
                                SkeletonBox(width: double.infinity, height: 68),
                              ],
                            )
                          : _errorMessage != null && _session.roster.isEmpty
                          ? ErrorView(
                              key: const ValueKey<String>('error'),
                              title: 'Could not load roster',
                              message: _errorMessage!,
                              retryLabel: 'Retry',
                              onRetry: _loadDetail,
                            )
                          : Column(
                              key: ValueKey<String>(
                                'roster-${_session.roster.length}',
                              ),
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      Text(
                                        'ROSTER',
                                        style:
                                            (textTheme.labelSmall ??
                                                    const TextStyle())
                                                .copyWith(
                                                  color: colors.textSubtle,
                                                  fontWeight: FontWeight.w600,
                                                  letterSpacing: 0.7,
                                                ),
                                      ),
                                      const SizedBox(width: AppSpacing.s8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: colors.surface,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: colors.border,
                                          ),
                                        ),
                                        child: Text(
                                          '${_session.booked} / ${_session.capacity}',
                                          style: AppTextStyles.tabular(
                                            (textTheme.labelSmall ??
                                                    const TextStyle())
                                                .copyWith(
                                                  color: colors.textSecondary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_session.roster.isNotEmpty && !isCancelled)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 2,
                                      top: 4,
                                    ),
                                    child: Text(
                                      'Tap a patient to update attendance.',
                                      style:
                                          (textTheme.bodySmall ??
                                                  const TextStyle())
                                              .copyWith(
                                                color: colors.textSubtle,
                                              ),
                                    ),
                                  ),
                                const AppGap.s12(),
                                if (_session.roster.isEmpty)
                                  const Padding(
                                    padding: EdgeInsets.only(
                                      top: AppSpacing.s8,
                                    ),
                                    child: EmptyState(
                                      icon: Icons.group_add_outlined,
                                      title: 'No patients enrolled yet',
                                      message:
                                          'Tap Add patient to enroll someone into this class.',
                                    ),
                                  )
                                else
                                  AppCard(
                                    padding: EdgeInsets.zero,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: List<Widget>.generate(
                                        _session.roster.length,
                                        (index) {
                                          final member = _session.roster[index];
                                          return Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              _RosterRow(
                                                member: member,
                                                onTap: isCancelled
                                                    ? null
                                                    : () =>
                                                          _openRosterStatusSheet(
                                                            member,
                                                          ),
                                              ),
                                              if (index <
                                                  _session.roster.length - 1)
                                                const AppDivider(),
                                            ],
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClassHeroCard extends StatelessWidget {
  const _ClassHeroCard({required this.session});

  final ClassSessionModel session;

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

    final facts = <({IconData icon, String label, String value})>[
      if (session.displayDate.isNotEmpty)
        (
          icon: Icons.calendar_today_outlined,
          label: 'DATE',
          value: session.displayDate,
        ),
      if (session.timeRangeLabel.isNotEmpty)
        (
          icon: Icons.schedule_rounded,
          label: 'TIME',
          value: session.timeRangeLabel,
        ),
      if (session.physioName.isNotEmpty)
        (
          icon: Icons.person_outline_rounded,
          label: 'LED BY',
          value: session.physioName,
        ),
      if (session.branchName.isNotEmpty)
        (
          icon: Icons.location_on_outlined,
          label: 'BRANCH',
          value: session.branchName,
        ),
    ];

    return AppCard(
      padding: EdgeInsets.zero,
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
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s16 + 3,
              AppSpacing.s16,
              AppSpacing.s16,
              AppSpacing.s16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    if (session.statusLabel.isNotEmpty)
                      StatusBadge(
                        label: session.statusLabel,
                        tone: session.statusTone,
                      ),
                    const Spacer(),
                    if (!isCancelled && session.isFull)
                      const StatusBadge(
                        label: 'Full',
                        tone: StatusTone.warning,
                      ),
                  ],
                ),
                const AppGap.s12(),
                Text(
                  session.title.isNotEmpty ? session.title : 'Untitled class',
                  style: (textTheme.titleLarge ?? const TextStyle()).copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.35,
                    height: 1.2,
                  ),
                ),
                if (facts.isNotEmpty) ...<Widget>[
                  const AppGap.s16(),
                  Divider(height: 1, thickness: 1, color: colors.border),
                  const AppGap.s16(),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final textScale = MediaQuery.textScalerOf(
                        context,
                      ).scale(1);
                      final singleColumn =
                          constraints.maxWidth < 260 || textScale > 1.25;

                      if (singleColumn) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: List<Widget>.generate(facts.length, (i) {
                            final fact = facts[i];
                            return Padding(
                              padding: EdgeInsets.only(
                                bottom: i < facts.length - 1
                                    ? AppSpacing.s12
                                    : 0,
                              ),
                              child: _ScheduleFact(
                                icon: fact.icon,
                                label: fact.label,
                                value: fact.value,
                              ),
                            );
                          }),
                        );
                      }

                      final rows = <Widget>[];
                      for (var i = 0; i < facts.length; i += 2) {
                        final first = facts[i];
                        final second = i + 1 < facts.length
                            ? facts[i + 1]
                            : null;
                        rows.add(
                          Padding(
                            padding: EdgeInsets.only(
                              bottom: i + 2 < facts.length ? AppSpacing.s12 : 0,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Expanded(
                                  child: _ScheduleFact(
                                    icon: first.icon,
                                    label: first.label,
                                    value: first.value,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s12),
                                Expanded(
                                  child: second != null
                                      ? _ScheduleFact(
                                          icon: second.icon,
                                          label: second.label,
                                          value: second.value,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: rows,
                      );
                    },
                  ),
                ],
                const AppGap.s16(),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s12),
                  decoration: BoxDecoration(
                    color: colors.canvas,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: colors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: AppSpacing.s8,
                        runSpacing: 4,
                        children: <Widget>[
                          Text(
                            session.occupancyLabel,
                            style: AppTextStyles.tabular(
                              (textTheme.bodySmall ?? const TextStyle())
                                  .copyWith(
                                    color: colors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          Text(
                            '${session.attended} attended',
                            style: AppTextStyles.tabular(
                              (textTheme.bodySmall ?? const TextStyle())
                                  .copyWith(
                                    color: colors.textSecondary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const AppGap.s8(),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: fillRatio,
                          minHeight: 6,
                          color: barColor,
                          backgroundColor: colors.border,
                        ),
                      ),
                    ],
                  ),
                ),
                if (session.notes.isNotEmpty) ...<Widget>[
                  const AppGap.s12(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colors.canvas,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: colors.border),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(
                            Icons.notes_rounded,
                            size: 16,
                            color: colors.textSubtle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s8),
                        Expanded(
                          child: Text(
                            session.notes,
                            style: (textTheme.bodySmall ?? const TextStyle())
                                .copyWith(
                                  color: colors.textSecondary,
                                  height: 1.45,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (session.cancelReason.isNotEmpty) ...<Widget>[
                  const AppGap.s12(),
                  AppBanner(
                    title: 'Cancelled: ${session.cancelReason}',
                    tone: StatusTone.danger,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleFact extends StatelessWidget {
  const _ScheduleFact({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: colors.canvas,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: colors.border),
          ),
          alignment: Alignment.center,
          child: Icon(icon, size: 15, color: colors.textSecondary),
        ),
        const SizedBox(width: AppSpacing.s8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                label,
                style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
                  color: colors.textSubtle,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.tabular(
                  (textTheme.bodySmall ?? const TextStyle()).copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ClassActionRow extends StatelessWidget {
  const _ClassActionRow({
    required this.enabled,
    required this.onEdit,
    required this.onCancel,
  });

  final bool enabled;
  final VoidCallback onEdit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final stack = constraints.maxWidth < 270 || textScale > 1.25;

        final editButton = AppButton(
          label: 'Edit class',
          leadingIcon: Icons.edit_outlined,
          variant: AppButtonVariant.secondary,
          size: AppButtonSize.compact,
          isFullWidth: true,
          onPressed: enabled ? onEdit : null,
        );

        final cancelButton = AppButton(
          label: 'Cancel class',
          leadingIcon: Icons.event_busy_outlined,
          variant: AppButtonVariant.dangerOutline,
          size: AppButtonSize.compact,
          isFullWidth: true,
          onPressed: enabled ? onCancel : null,
        );

        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[editButton, const AppGap.s8(), cancelButton],
          );
        }

        return Row(
          children: <Widget>[
            Expanded(child: editButton),
            const SizedBox(width: AppSpacing.s12),
            Expanded(child: cancelButton),
          ],
        );
      },
    );
  }
}

class _RosterRow extends StatelessWidget {
  const _RosterRow({required this.member, this.onTap});

  final ClassRosterItemModel member;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final meta = <String>[
      if (member.code.isNotEmpty) member.code,
      if (member.phone.isNotEmpty) member.phone,
    ].join(' · ');

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s12,
        ),
        child: Row(
          children: <Widget>[
            AppAvatar(
              name: member.name.isNotEmpty ? member.name : member.code,
              size: AppAvatarSize.md,
              tone: member.statusTone,
            ),
            const SizedBox(width: AppSpacing.s12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    member.name.isNotEmpty ? member.name : 'Unnamed patient',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: (textTheme.titleSmall ?? const TextStyle()).copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (meta.isNotEmpty) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.tabular(
                        (textTheme.bodySmall ?? const TextStyle()).copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (member.displayStatus.isNotEmpty) ...<Widget>[
              const SizedBox(width: AppSpacing.s8),
              StatusBadge(label: member.displayStatus, tone: member.statusTone),
            ],
            if (onTap != null) ...<Widget>[
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colors.textSubtle,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RosterStatusSheet extends StatefulWidget {
  const _RosterStatusSheet({
    required this.classId,
    required this.member,
    required this.classesApi,
  });

  final String classId;
  final ClassRosterItemModel member;
  final ClassesApiService classesApi;

  @override
  State<_RosterStatusSheet> createState() => _RosterStatusSheetState();
}

class _RosterStatusSheetState extends State<_RosterStatusSheet> {
  static const _options =
      <({String value, String label, IconData icon, StatusTone tone})>[
        (
          value: 'booked',
          label: 'Booked',
          icon: Icons.event_available_outlined,
          tone: StatusTone.info,
        ),
        (
          value: 'attended',
          label: 'Attended',
          icon: Icons.check_circle_outline_rounded,
          tone: StatusTone.success,
        ),
        (
          value: 'no_show',
          label: 'No-show',
          icon: Icons.person_off_outlined,
          tone: StatusTone.warning,
        ),
        (
          value: 'cancelled',
          label: 'Cancelled',
          icon: Icons.cancel_outlined,
          tone: StatusTone.danger,
        ),
      ];

  late String _selectedStatus;
  String? _pendingStatus;
  String? _errorMessage;

  bool get _isUpdating => _pendingStatus != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.member.status.trim().toLowerCase();
    _selectedStatus = switch (initial) {
      'booked' || 'attended' || 'no_show' || 'cancelled' => initial,
      _ => 'booked',
    };
  }

  Future<void> _selectStatus(String status) async {
    if (_isUpdating || status == _selectedStatus) return;

    setState(() {
      _pendingStatus = status;
      _errorMessage = null;
    });

    try {
      final updated = await widget.classesApi.updateRosterStatus(
        classId: widget.classId,
        bookingId: widget.member.id,
        status: status,
      );
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _pendingStatus = null;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pendingStatus = null;
        _errorMessage = 'Unable to update status. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: !_isUpdating,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'UPDATE ATTENDANCE',
            style: (textTheme.labelSmall ?? const TextStyle()).copyWith(
              color: colors.textSubtle,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.7,
            ),
          ),
          const AppGap.s12(),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final singleColumn =
                  constraints.maxWidth < 260 || textScale > 1.3;

              Widget buildTile(
                ({String value, String label, IconData icon, StatusTone tone})
                option,
              ) {
                final isSelected = _selectedStatus == option.value;
                final isPending = _pendingStatus == option.value;
                final toneColors = colors.status(option.tone);

                return Material(
                  color: isSelected ? toneColors.fill : colors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isSelected ? toneColors.border : colors.border,
                      width: isSelected ? 1.5 : 1,
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _isUpdating
                        ? null
                        : () => _selectStatus(option.value),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s12,
                        vertical: AppSpacing.s12,
                      ),
                      child: Row(
                        children: <Widget>[
                          if (isPending)
                            SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: toneColors.text,
                              ),
                            )
                          else
                            Icon(
                              option.icon,
                              size: 18,
                              color: isSelected
                                  ? toneColors.text
                                  : colors.textSecondary,
                            ),
                          const SizedBox(width: AppSpacing.s8),
                          Expanded(
                            child: Text(
                              option.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: (textTheme.titleSmall ?? const TextStyle())
                                  .copyWith(
                                    color: isSelected
                                        ? toneColors.text
                                        : colors.textPrimary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          if (isSelected && !isPending)
                            Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: toneColors.text,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              if (singleColumn) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: List<Widget>.generate(_options.length, (i) {
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: i < _options.length - 1 ? AppSpacing.s8 : 0,
                      ),
                      child: buildTile(_options[i]),
                    );
                  }),
                );
              }

              return Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(child: buildTile(_options[0])),
                      const SizedBox(width: AppSpacing.s8),
                      Expanded(child: buildTile(_options[1])),
                    ],
                  ),
                  const AppGap.s8(),
                  Row(
                    children: <Widget>[
                      Expanded(child: buildTile(_options[2])),
                      const SizedBox(width: AppSpacing.s8),
                      Expanded(child: buildTile(_options[3])),
                    ],
                  ),
                ],
              );
            },
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            child: _errorMessage != null && _errorMessage!.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s12),
                    child: AppBanner(
                      title: _errorMessage!,
                      tone: StatusTone.danger,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const AppGap.s16(),
        ],
      ),
    );
  }
}

class _AddRosterPatientSheet extends StatefulWidget {
  const _AddRosterPatientSheet({
    required this.classId,
    required this.enrolledPatientIds,
    required this.classesApi,
    required this.patientsApi,
  });

  final String classId;
  final Set<String> enrolledPatientIds;
  final ClassesApiService classesApi;
  final PatientsApiService patientsApi;

  @override
  State<_AddRosterPatientSheet> createState() => _AddRosterPatientSheetState();
}

class _AddRosterPatientSheetState extends State<_AddRosterPatientSheet> {
  final _searchController = TextEditingController();
  List<PatientModel> _patients = <PatientModel>[];
  bool _isLoading = true;
  String? _addingPatientId;
  String? _errorMessage;
  int _searchRequestId = 0;

  @override
  void initState() {
    super.initState();
    _search('');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    final requestId = ++_searchRequestId;
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final response = await widget.patientsApi.searchPatients(query);
      if (!mounted || requestId != _searchRequestId) return;
      setState(() {
        _patients = List<PatientModel>.of(response.results);
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _searchRequestId) return;
      setState(() {
        _isLoading = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted || requestId != _searchRequestId) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to search patients. Please try again.';
      });
    }
  }

  Future<void> _enrollPatient(PatientModel patient) async {
    if (_addingPatientId != null) return;
    setState(() {
      _addingPatientId = patient.id;
      _errorMessage = null;
    });

    try {
      final updated = await widget.classesApi.addPatientToRoster(
        classId: widget.classId,
        patientId: patient.id,
      );
      if (!mounted) return;
      Navigator.of(context).pop(updated);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _addingPatientId = null;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _addingPatientId = null;
        _errorMessage = 'Unable to add patient. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: _addingPatientId == null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppSearchField(
            controller: _searchController,
            hintText: 'Search name, ID or phone',
            clearTooltip: 'Clear search',
            enabled: _addingPatientId == null,
            onChanged: _search,
            onSubmitted: _search,
            onClear: () => _search(''),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOutCubic,
            child: _errorMessage != null && _errorMessage!.isNotEmpty
                ? Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.s12),
                    child: AppBanner(
                      title: _errorMessage!,
                      tone: StatusTone.danger,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          const AppGap.s12(),
          if (_isLoading)
            const Column(
              children: <Widget>[
                SkeletonBox(width: double.infinity, height: 56),
                AppGap.s8(),
                SkeletonBox(width: double.infinity, height: 56),
              ],
            )
          else if (_patients.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s24),
              child: Text(
                'No matching patients found.',
                textAlign: TextAlign.center,
                style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                ),
              ),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(_patients.length, (index) {
                  final patient = _patients[index];
                  final isEnrolled = widget.enrolledPatientIds.contains(
                    patient.id,
                  );
                  final isAdding = _addingPatientId == patient.id;
                  final meta = <String>[
                    if (patient.patientCode.isNotEmpty) patient.patientCode,
                    if (patient.phone.isNotEmpty) patient.phone,
                  ].join(' · ');

                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      InkWell(
                        onTap: isEnrolled || _addingPatientId != null
                            ? null
                            : () => _enrollPatient(patient),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s12,
                            vertical: 10,
                          ),
                          child: Row(
                            children: <Widget>[
                              AppAvatar(
                                name: patient.fullName.isNotEmpty
                                    ? patient.fullName
                                    : patient.patientCode,
                                size: AppAvatarSize.sm,
                                tone: isEnrolled
                                    ? StatusTone.neutral
                                    : StatusTone.info,
                              ),
                              const SizedBox(width: AppSpacing.s12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(
                                      patient.fullName.isNotEmpty
                                          ? patient.fullName
                                          : patient.patientCode,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style:
                                          (textTheme.titleSmall ??
                                                  const TextStyle())
                                              .copyWith(
                                                color: isEnrolled
                                                    ? colors.textSubtle
                                                    : colors.textPrimary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                    ),
                                    if (meta.isNotEmpty)
                                      Text(
                                        meta,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.tabular(
                                          (textTheme.bodySmall ??
                                                  const TextStyle())
                                              .copyWith(
                                                color: colors.textSecondary,
                                              ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s8),
                              if (isAdding)
                                SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: colors.brandPrimary,
                                  ),
                                )
                              else if (isEnrolled)
                                const StatusBadge(
                                  label: 'Added',
                                  tone: StatusTone.success,
                                )
                              else
                                Icon(
                                  Icons.add_circle_outline_rounded,
                                  size: 20,
                                  color: colors.brandPrimary,
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (index < _patients.length - 1) const AppDivider(),
                    ],
                  );
                }),
              ),
            ),
          const AppGap.s16(),
        ],
      ),
    );
  }
}
