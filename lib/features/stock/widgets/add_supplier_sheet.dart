import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../data/stock_view_models.dart';
import 'stock_ui_components.dart';

class AddSupplierSheet extends StatefulWidget {
  const AddSupplierSheet({
    this.initialName = '',
    this.initialPhone = '',
    this.initialPan = '',
    this.initialAddress = '',
    this.initialNotes = '',
    this.submitLabel = 'Save',
    super.key,
  });

  final String initialName;
  final String initialPhone;
  final String initialPan;
  final String initialAddress;
  final String initialNotes;
  final String submitLabel;

  static Future<AddSupplierFormData?> show(
    BuildContext context, {
    String title = 'Add supplier',
    String initialName = '',
    String initialPhone = '',
    String initialPan = '',
    String initialAddress = '',
    String initialNotes = '',
    String submitLabel = 'Save',
  }) {
    return AppBottomSheet.show<AddSupplierFormData>(
      context,
      title: title,
      showCloseButton: true,
      builder: (_) => AddSupplierSheet(
        initialName: initialName,
        initialPhone: initialPhone,
        initialPan: initialPan,
        initialAddress: initialAddress,
        initialNotes: initialNotes,
        submitLabel: submitLabel,
      ),
    );
  }

  @override
  State<AddSupplierSheet> createState() => _AddSupplierSheetState();
}

class _AddSupplierSheetState extends State<AddSupplierSheet> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _panController = TextEditingController();
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();

  String? _nameError;

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.initialName;
    _phoneController.text = widget.initialPhone;
    _panController.text = widget.initialPan;
    _addressController.text = widget.initialAddress;
    _notesController.text = widget.initialNotes;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _panController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Enter supplier name.');
      return;
    }

    Navigator.of(context).pop(
      AddSupplierFormData(
        name: name,
        phone: _phoneController.text.trim(),
        pan: _panController.text.trim(),
        address: _addressController.text.trim(),
        notes: _notesController.text.trim(),
      ),
    );
  }

  Widget _responsivePair({required Widget first, required Widget second}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth < 290 || textScale > 1.2) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[first, const AppGap.s12(), second],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: first),
            const SizedBox(width: AppSpacing.s12),
            Expanded(child: second),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const StockFormSectionHeader(
                  title: 'Vendor details',
                  subtitle: 'Name, contact number, PAN / VAT and address.',
                  icon: Icons.storefront_outlined,
                  tone: StatusTone.info,
                ),
                const AppGap.s12(),
                _responsivePair(
                  first: AppTextField(
                    controller: _nameController,
                    label: 'Name',
                    isRequired: true,
                    errorText: _nameError,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (_) {
                      if (_nameError != null) setState(() => _nameError = null);
                    },
                  ),
                  second: AppTextField(
                    controller: _phoneController,
                    label: 'Phone',
                    keyboardType: TextInputType.phone,
                  ),
                ),
                const AppGap.s12(),
                _responsivePair(
                  first: AppTextField(
                    controller: _panController,
                    label: 'PAN / VAT no.',
                  ),
                  second: AppTextField(
                    controller: _addressController,
                    label: 'Address',
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
              ],
            ),
          ),
          const AppGap.s12(),
          AppCard(
            dense: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const StockFormSectionHeader(
                  title: 'Notes',
                  icon: Icons.notes_rounded,
                  tone: StatusTone.neutral,
                ),
                const AppGap.s8(),
                AppMultilineField(
                  controller: _notesController,
                  label: 'Notes',
                  minLines: 2,
                  maxLines: 3,
                  showCounter: false,
                ),
              ],
            ),
          ),
          const AppGap.s20(),
          AppButton(
            label: widget.submitLabel,
            isFullWidth: true,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
