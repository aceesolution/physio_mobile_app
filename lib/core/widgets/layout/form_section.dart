import 'package:flutter/material.dart';

import '../../../app/theme/app_spacing.dart';
import '../display/app_card.dart';
import '../display/section_header.dart';

/// Titled form group applying consistent vertical spacing between fields,
/// optionally wrapped inside an [AppCard].
class FormSection extends StatelessWidget {
  /// Creates a [FormSection].
  const FormSection({
    required this.children,
    this.title,
    this.subtitle,
    this.trailing,
    this.fieldSpacing = AppSpacing.s16,
    this.inCard = false,
    super.key,
  });

  /// Form fields and controls rendered vertically inside the section.
  final List<Widget> children;

  /// Optional localized section heading.
  final String? title;

  /// Optional supporting subtitle beneath [title].
  final String? subtitle;

  /// Optional trailing header widget.
  final Widget? trailing;

  /// Vertical spacing applied between [children] (defaults to `16 dp`).
  final double fieldSpacing;

  /// Wraps the section content inside an [AppCard] when true.
  final bool inCard;

  @override
  Widget build(BuildContext context) {
    final fieldsColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: List<Widget>.generate(children.length, (index) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: index < children.length - 1 ? fieldSpacing : 0,
          ),
          child: children[index],
        );
      }),
    );

    final body = inCard ? AppCard(child: fieldsColumn) : fieldsColumn;

    if (title == null) return body;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SectionHeader(title: title!, subtitle: subtitle, trailing: trailing),
        const SizedBox(height: AppSpacing.s12),
        body,
      ],
    );
  }
}
