import 'package:flutter/material.dart'
    show TextField, InputDecoration, InputBorder, Material, MaterialType;
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart' show TextInputAction;
import '../design/design_provider.dart';
import 'app_text.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hintText,
    this.controller,
    this.onChanged,
    this.keyboardType,
    this.errorText,
    this.readOnly = false,
    this.helperText,
    this.obscureText = false,
    this.autofocus = false,
    this.textInputAction,
    this.onSubmitted,
    this.contentPadding,
    this.textStyle,
    this.autofillHints,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.borderColor,
    this.focusNode,
  });

  final String label;
  final String? hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final String? errorText;
  final bool readOnly;
  final String? helperText;
  final bool obscureText;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final EdgeInsetsGeometry? contentPadding;
  final TextStyle? textStyle;
  final Iterable<String>? autofillHints;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final int? maxLines;
  final Color? borderColor;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final design = Design.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          AppText.label(label, color: design.colors.textPrimary),
          SizedBox(height: design.spacing.xs),
        ],
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: readOnly ? design.colors.surface : design.colors.card,
            borderRadius: BorderRadius.circular(design.radius.lg),
            border: Border.all(
              color: errorText != null
                  ? design.colors.error
                  : (borderColor ?? design.colors.border),
              width: borderColor != null ? 1.5 : 1.0,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: TextField(
              focusNode: focusNode,
              controller: controller,
              onChanged: onChanged,
              keyboardType: keyboardType,
              readOnly: readOnly,
              obscureText: obscureText,
              autofocus: autofocus,
              textInputAction: textInputAction,
              onSubmitted: onSubmitted,
              autofillHints: autofillHints,
              maxLines: maxLines,
              style: (textStyle ?? design.typography.body).copyWith(
                color: readOnly
                    ? design.colors.textSecondary
                    : design.colors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: (textStyle ?? design.typography.body).copyWith(
                  color: design.colors.textTertiary,
                ),
                border: InputBorder.none,
                isDense: true,
                prefixIcon: prefixIcon != null
                    ? Padding(
                        padding: EdgeInsets.only(right: design.spacing.sm),
                        child: Icon(
                          prefixIcon,
                          color: design.colors.textSecondary,
                          size: design.iconSize.md,
                        ),
                      )
                    : null,
                prefixIconConstraints: const BoxConstraints(
                  minWidth: 0,
                  minHeight: 0,
                ),
                suffixIconConstraints: const BoxConstraints(
                  minWidth: 0,
                  minHeight: 0,
                ),
                suffixIcon: suffixIcon != null
                    ? Padding(
                        padding: EdgeInsets.only(right: design.spacing.md),
                        child: suffixIcon,
                      )
                    : null,
                contentPadding:
                    contentPadding ??
                    EdgeInsets.symmetric(
                      horizontal: design.spacing.md,
                      vertical: design.spacing.md,
                    ),
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          SizedBox(height: design.spacing.sm),
          Semantics(
            liveRegion: true,
            child: AppText.labelSmall(errorText!, color: design.colors.error),
          ),
        ] else if (helperText != null) ...[
          SizedBox(height: design.spacing.xs),
          AppText.caption(helperText!),
        ],
      ],
    );
  }
}
