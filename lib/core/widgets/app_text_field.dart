import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'glow_focus.dart';

/// Bidang Isian (`AppTextField`) sesuai spesifikasi `DESIGN.md`:
/// - Tinggi minimal 56dp, radius 16dp
/// - Fill putih 5%, border putih 12%
/// - Fokus: border `#B8B5E0` + halo luar `#B8B5E0 @25%` blur 12
/// - Label di atas (+ opsional teks/tautan kanan), leading icon, suffix opsional,
///   serta helper/error text di bawah
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.trailingLabel,
    this.onTrailingLabelTap,
    this.hintText,
    this.helperText,
    this.leadingIcon,
    this.suffix,
    this.validator,
    this.onChanged,
    this.onTap,
    this.readOnly = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.autofillHints,
  });

  final TextEditingController? controller;
  final String? label;
  final String? trailingLabel;
  final VoidCallback? onTrailingLabelTap;
  final String? hintText;
  final String? helperText;
  final IconData? leadingIcon;
  final Widget? suffix;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final bool readOnly;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final Iterable<String>? autofillHints;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (mounted) {
      setState(() => _isFocused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasHeader = widget.label != null || widget.trailingLabel != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasHeader) ...[
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: 2,
              children: [
                if (widget.label != null)
                  Text(
                    widget.label!,
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                if (widget.trailingLabel != null)
                  if (widget.onTrailingLabelTap != null)
                    InkWell(
                      borderRadius: AppRadius.defaultBorder,
                      onTap: widget.onTrailingLabelTap,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 2,
                        ),
                        child: Text(
                          widget.trailingLabel!,
                          style: AppTypography.caption.copyWith(
                            color: AppColors.mutedPeriwinkle,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    )
                  else
                    Text(
                      widget.trailingLabel!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.mutedPeriwinkle,
                      ),
                    ),
              ],
            ),
          ),
          const SizedBox(height: 6),
        ],
        GlowFocus(
          isFocused: _isFocused,
          kind: GlowFocusKind.input,
          borderRadius: AppRadius.lgBorder,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.inputHeight,
            ),
            child: TextFormField(
              controller: widget.controller,
              focusNode: _focusNode,
              validator: widget.validator,
              onChanged: widget.onChanged,
              onTap: widget.onTap,
              readOnly: widget.readOnly,
              obscureText: widget.obscureText,
              keyboardType: widget.keyboardType,
              textInputAction: widget.textInputAction,
              inputFormatters: widget.inputFormatters,
              maxLines: widget.obscureText ? 1 : widget.maxLines,
              minLines: widget.minLines,
              maxLength: widget.maxLength,
              autofillHints: widget.autofillHints,
              textAlign: TextAlign.start,
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.textPrimary,
              ),
              cursorColor: AppColors.mutedPeriwinkle,
              decoration: InputDecoration(
                counterText: '',
                hintText: widget.hintText,
                prefixIconConstraints: const BoxConstraints(
                  minWidth: AppSpacing.minTouchTarget,
                  minHeight: AppSpacing.minTouchTarget,
                ),
                prefixIcon: widget.leadingIcon != null
                    ? Icon(
                        widget.leadingIcon,
                        size: 22,
                        color: _isFocused
                            ? AppColors.luminousLavender
                            : AppColors.mutedPeriwinkle,
                      )
                    : null,
                suffixIconConstraints: const BoxConstraints(
                  minWidth: AppSpacing.minTouchTarget,
                  minHeight: AppSpacing.minTouchTarget,
                ),
                suffixIcon: widget.suffix != null
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [widget.suffix!],
                      )
                    : null,
              ),
            ),
          ),
        ),
        if (widget.helperText != null) ...[
          const SizedBox(height: 6),
          Text(
            widget.helperText!,
            style: AppTypography.caption.copyWith(
              color: AppColors.secondary.withValues(alpha: 0.85),
            ),
          ),
        ],
      ],
    );
  }
}

/// Bidang Kata Sandi (`PasswordField`) dengan tombol mata toggle visibility
/// (target sentuh 48x48dp) dan dukungan aksi suffix tambahan (mis. tombol "Acak").
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    this.controller,
    this.label = AppStrings.labelPassword,
    this.trailingLabel,
    this.onTrailingLabelTap,
    this.hintText = AppStrings.hintPassword,
    this.helperText,
    this.validator,
    this.onChanged,
    this.extraTrailingAction,
    this.initiallyObscured = true,
  });

  final TextEditingController? controller;
  final String? label;
  final String? trailingLabel;
  final VoidCallback? onTrailingLabelTap;
  final String? hintText;
  final String? helperText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final Widget? extraTrailingAction;
  final bool initiallyObscured;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  late bool _obscured = widget.initiallyObscured;

  void setObscured(bool value) {
    setState(() => _obscured = value);
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: widget.controller,
      label: widget.label,
      trailingLabel: widget.trailingLabel,
      onTrailingLabelTap: widget.onTrailingLabelTap,
      hintText: widget.hintText,
      helperText: widget.helperText,
      leadingIcon: Symbols.lock,
      obscureText: _obscured,
      validator: widget.validator,
      onChanged: widget.onChanged,
      autofillHints: const [AutofillHints.password],
      suffix: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            button: true,
            label: AppStrings.semanticsTogglePassword,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => setState(() => _obscured = !_obscured),
              child: const SizedBox(
                width: AppSpacing.minTouchTarget,
                height: AppSpacing.minTouchTarget,
                child: Center(child: _PasswordEyeIcon()),
              ),
            ),
          ),
          if (widget.extraTrailingAction != null) ...[
            widget.extraTrailingAction!,
            const SizedBox(width: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _PasswordEyeIcon extends StatelessWidget {
  const _PasswordEyeIcon();

  @override
  Widget build(BuildContext context) {
    final state = context.findAncestorStateOfType<_PasswordFieldState>();
    final obscured = state?._obscured ?? true;
    return Icon(
      obscured ? Symbols.visibility_off : Symbols.visibility,
      size: 22,
      color: AppColors.mutedPeriwinkle,
    );
  }
}
