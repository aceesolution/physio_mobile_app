import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/utils/utils.dart';
import '../../../core/widgets/widgets.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    required this.email,
    this.phone = '',
    this.fullName = '',
    this.role = '',
    this.imageUrl,
    this.pageTitle = 'Profile',
    this.detailsTitle = 'Account details',
    this.fullNameLabel = 'Full name',
    this.fullNameHint = 'Enter your full name',
    this.emailLabel = 'Email',
    this.phoneLabel = 'Phone',
    this.phonePrefix = '+977',
    this.phoneHint = '98XXXXXXXX',
    this.phoneInvalidError =
        'Enter a valid 10-digit mobile number starting with 9',
    this.roleLabel = 'Role',
    this.editButtonLabel = 'Edit',
    this.cancelLabel = 'Cancel',
    this.saveLabel = 'Save changes',
    this.emptyValueText = 'Not provided',
    this.copiedMessage = 'Copied to clipboard',
    this.onEditTap,
    this.onSave,
    super.key,
  });

  final String email;
  final String phone;
  final String fullName;
  final String role;
  final String? imageUrl;
  final String pageTitle;
  final String detailsTitle;
  final String fullNameLabel;
  final String fullNameHint;
  final String emailLabel;
  final String phoneLabel;
  final String phonePrefix;
  final String phoneHint;
  final String phoneInvalidError;
  final String roleLabel;
  final String editButtonLabel;
  final String cancelLabel;
  final String saveLabel;
  final String emptyValueText;
  final String copiedMessage;
  final VoidCallback? onEditTap;
  final void Function(String fullName, String phone)? onSave;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late String _fullName;
  late String _phone;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _fullName = widget.fullName.trim();
    _phone = widget.phone.trim();
    _nameController = TextEditingController(text: _fullName);
    _phoneController = TextEditingController(text: _phone);
  }

  @override
  void didUpdateWidget(covariant ProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_isEditing &&
        (oldWidget.fullName != widget.fullName ||
            oldWidget.phone != widget.phone)) {
      _fullName = widget.fullName.trim();
      _phone = widget.phone.trim();
      _nameController.text = _fullName;
      _phoneController.text = _phone;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  String _formatRole(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    return trimmed
        .split('_')
        .where((part) => part.isNotEmpty)
        .map(
          (part) =>
              part[0].toUpperCase() +
              (part.length > 1 ? part.substring(1).toLowerCase() : ''),
        )
        .join(' ');
  }

  void _startEditing() {
    if (widget.onEditTap != null) {
      widget.onEditTap!();
      return;
    }
    _nameController.text = _fullName;
    _phoneController.text = _phone;
    setState(() => _isEditing = true);
  }

  void _cancelEditing() {
    context.hideKeyboard();
    _nameController.text = _fullName;
    _phoneController.text = _phone;
    setState(() => _isEditing = false);
  }

  void _saveChanges() {
    context.hideKeyboard();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final nextName = _nameController.text.trim();
    final nextPhone = _phoneController.text.trim();
    setState(() {
      _fullName = nextName;
      _phone = nextPhone;
      _isEditing = false;
    });
    widget.onSave?.call(nextName, nextPhone);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final trimmedEmail = widget.email.trim();
    final formattedRole = _formatRole(widget.role);
    final avatarSeed = _fullName.isNotEmpty ? _fullName : trimmedEmail;
    final displayHeading = _fullName.isNotEmpty ? _fullName : trimmedEmail;

    return AppScaffold(
      usePagePadding: false,
      appBar: AppAppBar(title: widget.pageTitle, toolbarHeight: 60),
      bottomActionBar: _isEditing
          ? AppBottomActionBar(
              secondaryLabel: widget.cancelLabel,
              onSecondary: _cancelEditing,
              primaryLabel: widget.saveLabel,
              onPrimary: _saveChanges,
              respectKeyboardInsets: false,
            )
          : AppBottomActionBar(
              primaryLabel: widget.editButtonLabel,
              onPrimary: _startEditing,
              respectKeyboardInsets: false,
            ),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pageMargin,
          AppSpacing.s20,
          AppSpacing.pageMargin,
          AppSpacing.s32,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _ProfileHeroCard(
              avatarSeed: avatarSeed,
              imageUrl: widget.imageUrl,
              displayHeading: displayHeading,
              secondaryEmail: _fullName.isNotEmpty ? trimmedEmail : '',
              formattedRole: formattedRole,
            ),
            const SizedBox(height: AppSpacing.s24),
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpacing.s4,
                bottom: AppSpacing.s8,
              ),
              child: Text(
                widget.detailsTitle.toUpperCase(),
                style: (textTheme.labelMedium ?? const TextStyle()).copyWith(
                  color: colors.textSecondary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _isEditing
                  ? AppCard(
                      key: const ValueKey<String>('edit'),
                      padding: const EdgeInsets.all(AppSpacing.s16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            AppTextField(
                              controller: _nameController,
                              label: widget.fullNameLabel,
                              hintText: widget.fullNameHint,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              inputFormatters: [
                                AppInputFormatters.noLeadingSpace(),
                              ],
                              prefixIcon: const Icon(
                                Icons.person_outline_rounded,
                                size: AppSpacing.iconMd,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            AppPhoneField(
                              controller: _phoneController,
                              label: widget.phoneLabel,
                              prefixText: widget.phonePrefix,
                              hintText: widget.phoneHint,
                              textInputAction: TextInputAction.done,
                              validator: (v) => Validators.nepaliMobile(
                                v,
                                allowEmpty: true,
                                message: widget.phoneInvalidError,
                              ),
                              onSubmitted: (_) => _saveChanges(),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            AppTextField(
                              initialValue: trimmedEmail,
                              label: widget.emailLabel,
                              enabled: false,
                              readOnly: true,
                              prefixIcon: const Icon(
                                Icons.mail_outline_rounded,
                                size: AppSpacing.iconMd,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.s16),
                            AppTextField(
                              initialValue: formattedRole.isNotEmpty
                                  ? formattedRole
                                  : widget.emptyValueText,
                              label: widget.roleLabel,
                              enabled: false,
                              readOnly: true,
                              prefixIcon: const Icon(
                                Icons.badge_outlined,
                                size: AppSpacing.iconMd,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : AppCard(
                      key: const ValueKey<String>('view'),
                      padding: EdgeInsets.zero,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _ProfileDetailTile(
                            icon: Icons.person_outline_rounded,
                            label: widget.fullNameLabel,
                            value: _fullName,
                            emptyText: widget.emptyValueText,
                            copiedMessage: widget.copiedMessage,
                          ),
                          const AppDivider(),
                          _ProfileDetailTile(
                            icon: Icons.mail_outline_rounded,
                            label: widget.emailLabel,
                            value: trimmedEmail,
                            emptyText: widget.emptyValueText,
                            copiedMessage: widget.copiedMessage,
                          ),
                          const AppDivider(),
                          _ProfileDetailTile(
                            icon: Icons.phone_outlined,
                            label: widget.phoneLabel,
                            value: _phone,
                            emptyText: widget.emptyValueText,
                            copiedMessage: widget.copiedMessage,
                          ),
                          const AppDivider(),
                          _ProfileDetailTile(
                            icon: Icons.badge_outlined,
                            label: widget.roleLabel,
                            value: formattedRole,
                            emptyText: widget.emptyValueText,
                            copiedMessage: widget.copiedMessage,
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

class _ProfileHeroCard extends StatelessWidget {
  const _ProfileHeroCard({
    required this.avatarSeed,
    required this.displayHeading,
    required this.secondaryEmail,
    required this.formattedRole,
    this.imageUrl,
  });

  final String avatarSeed;
  final String? imageUrl;
  final String displayHeading;
  final String secondaryEmail;
  final String formattedRole;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.brandPrimarySoft,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppSpacing.radiusCard - 1),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s20,
              AppSpacing.s24,
              AppSpacing.s20,
              AppSpacing.s20,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.surface,
                      border: Border.all(color: colors.surface, width: 3),
                    ),
                    child: AppAvatar(
                      name: avatarSeed,
                      imageUrl: imageUrl,
                      size: AppAvatarSize.xl,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s12),
                  if (displayHeading.isNotEmpty)
                    Text(
                      displayHeading,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.headlineSmall ?? const TextStyle())
                          .copyWith(
                            fontSize: 18,
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.3,
                          ),
                    ),
                  if (secondaryEmail.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.s4),
                    Text(
                      secondaryEmail,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.bodyMedium ?? const TextStyle())
                          .copyWith(color: colors.textSecondary),
                    ),
                  ],
                  if (formattedRole.isNotEmpty) ...<Widget>[
                    const SizedBox(height: AppSpacing.s12),
                    StatusBadge(
                      label: formattedRole,
                      tone: StatusTone.info,
                      icon: Icons.verified_user_outlined,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetailTile extends StatelessWidget {
  const _ProfileDetailTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.emptyText,
    required this.copiedMessage,
  });

  final IconData icon;
  final String label;
  final String value;
  final String emptyText;
  final String copiedMessage;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    AppSnackbar.info(context, message: copiedMessage);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hasValue = value.isNotEmpty;

    return InkWell(
      onLongPress: hasValue ? () => _copy(context) : null,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s12,
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: colors.canvas,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
                  border: Border.all(color: colors.border),
                ),
                alignment: Alignment.center,
                child: Icon(
                  icon,
                  size: AppSpacing.iconMd,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(width: AppSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      label,
                      style: (textTheme.labelSmall ?? const TextStyle())
                          .copyWith(color: colors.textSecondary),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasValue ? value : emptyText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: (textTheme.bodyMedium ?? const TextStyle())
                          .copyWith(
                            color: hasValue
                                ? colors.textPrimary
                                : colors.textSubtle,
                            fontWeight: hasValue
                                ? FontWeight.w500
                                : FontWeight.w400,
                          ),
                    ),
                  ],
                ),
              ),
              if (hasValue)
                IconButton(
                  onPressed: () => _copy(context),
                  tooltip: label,
                  constraints: const BoxConstraints(
                    minWidth: AppSpacing.minTouchTarget,
                    minHeight: AppSpacing.minTouchTarget,
                  ),
                  icon: Icon(
                    Icons.content_copy_rounded,
                    size: 16,
                    color: colors.textSubtle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
