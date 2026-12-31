import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/widgets/widgets.dart';
import '../data/referrals_api_service.dart';
import '../data/referrals_model.dart';

class FestivalGreetingSheet extends StatefulWidget {
  const FestivalGreetingSheet({required this.apiService, super.key});

  final ReferralsApiService apiService;

  static Future<DoctorGreetingResultModel?> show(
    BuildContext context, {
    required ReferralsApiService apiService,
  }) {
    return AppBottomSheet.show<DoctorGreetingResultModel>(
      context,
      title: 'Festival greeting',
      showCloseButton: true,
      builder: (_) => FestivalGreetingSheet(apiService: apiService),
    );
  }

  @override
  State<FestivalGreetingSheet> createState() => _FestivalGreetingSheetState();
}

class _FestivalGreetingSheetState extends State<FestivalGreetingSheet> {
  final TextEditingController _festivalController = TextEditingController();

  DoctorGreetingResultModel? _preview;
  bool _isBusy = false;
  String? _errorMessage;

  @override
  void dispose() {
    _festivalController.dispose();
    super.dispose();
  }

  Future<void> _callGreeting({required bool send}) async {
    final festival = _festivalController.text.trim();
    if (festival.isEmpty) {
      setState(() => _errorMessage = 'Please enter a festival name.');
      return;
    }

    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    try {
      final result = await widget.apiService.sendDoctorGreeting(
        festival: festival,
        send: send,
      );
      if (!mounted) return;
      if (send) {
        Navigator.of(context).pop(result);
        return;
      }
      setState(() {
        _preview = result;
        _isBusy = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _errorMessage = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isBusy = false;
        _errorMessage = send
            ? 'Unable to send greeting.'
            : 'Unable to preview greeting.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final preview = _preview;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'Preview who will receive the festival greeting SMS before sending.',
            style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
          const AppGap.s12(),
          AppTextField(
            controller: _festivalController,
            label: 'Festival',
            hintText: 'e.g. Dashain, Tihar',
            isRequired: true,
            enabled: !_isBusy,
            onChanged: (_) {
              if (_preview != null || _errorMessage != null) {
                setState(() {
                  _preview = null;
                  _errorMessage = null;
                });
              }
            },
          ),
          if (_errorMessage != null) ...<Widget>[
            const AppGap.s12(),
            Text(
              _errorMessage!,
              style: (textTheme.bodySmall ?? const TextStyle()).copyWith(
                color: colors.danger.text,
              ),
            ),
          ],
          if (preview != null) ...<Widget>[
            const AppGap.s16(),
            AppCard(
              dense: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  KeyValueList(
                    items: <KeyValueItem>[
                      KeyValueItem(
                        label: 'Recipients',
                        value: '${preview.recipients}',
                      ),
                      if (preview.names.isNotEmpty)
                        KeyValueItem(
                          label: 'Doctors',
                          value: preview.names.join(', '),
                        ),
                      if (preview.lastSent != null &&
                          preview.lastSent!.isNotEmpty)
                        KeyValueItem(
                          label: 'Last sent',
                          value: preview.lastSent!,
                        ),
                    ],
                  ),
                  if (preview.preview.isNotEmpty) ...<Widget>[
                    const AppGap.s12(),
                    const AppDivider(),
                    const AppGap.s8(),
                    Text(
                      preview.preview,
                      style: (textTheme.bodySmall ?? const TextStyle())
                          .copyWith(color: colors.textPrimary, height: 1.4),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const AppGap.s20(),
          LayoutBuilder(
            builder: (context, constraints) {
              final textScale = MediaQuery.textScalerOf(context).scale(1);
              final stack = constraints.maxWidth < 260 || textScale > 1.25;
              final previewBtn = AppButton(
                label: _isBusy && preview == null ? 'Loading...' : 'Preview',
                variant: AppButtonVariant.secondary,
                isFullWidth: true,
                onPressed: _isBusy ? null : () => _callGreeting(send: false),
              );
              final sendBtn = AppButton(
                label: _isBusy && preview != null
                    ? 'Sending...'
                    : 'Send greeting',
                isFullWidth: true,
                onPressed:
                    !_isBusy && preview != null && preview.recipients > 0
                    ? () => _callGreeting(send: true)
                    : null,
              );
              if (stack) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[previewBtn, const AppGap.s8(), sendBtn],
                );
              }
              return Row(
                children: <Widget>[
                  Expanded(child: previewBtn),
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(child: sendBtn),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
