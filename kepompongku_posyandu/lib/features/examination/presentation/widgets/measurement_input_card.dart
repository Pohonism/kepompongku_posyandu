import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/glow_focus.dart';

/// Kartu input pengukuran antropometri (`MeasurementInputCard`) pada Layar #7:
/// - Mode unggulan (`isFeatured: true`) untuk Berat Badan (`displayNumber` 36sp)
/// - Mode ringkas sebaris (`isFeatured: false`) untuk TB, LK, dan LiLA (`displayNumberSm` 28sp)
/// - Menampilkan chip status/selisih otomatis di kanan & pesan validasi di bawah.
class MeasurementInputCard extends StatefulWidget {
  const MeasurementInputCard({
    super.key,
    required this.label,
    required this.unit,
    required this.controller,
    required this.validator,
    required this.onChanged,
    this.badgeText,
    this.badgeIcon,
    this.badgeColor = AppColors.tertiaryFixed,
    this.showBadgeDot = false,
    this.footnoteText,
    this.isFeatured = false,
  });

  final String label;
  final String unit;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final ValueChanged<String> onChanged;
  final String? badgeText;
  final IconData? badgeIcon;
  final Color badgeColor;
  final bool showBadgeDot;
  final String? footnoteText;
  final bool isFeatured;

  @override
  State<MeasurementInputCard> createState() => _MeasurementInputCardState();
}

class _MeasurementInputCardState extends State<MeasurementInputCard> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final badge = widget.badgeText != null
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: widget.badgeColor.withValues(alpha: 0.16),
              borderRadius: AppRadius.pillBorder,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.badgeIcon != null) ...[
                  Icon(widget.badgeIcon, size: 14, color: widget.badgeColor),
                  const SizedBox(width: 4),
                ] else if (widget.showBadgeDot) ...[
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.badgeColor,
                    ),
                  ),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: Text(
                    widget.badgeText!,
                    style: AppTypography.caption.copyWith(
                      color: widget.badgeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          )
        : null;

    return GlowFocus(
      isFocused: _focused,
      borderRadius: AppRadius.lgBorder,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: _focused
              ? AppColors.surfaceContainerHigh
              : AppColors.surfaceContainer.withValues(alpha: 0.72),
          borderRadius: AppRadius.lgBorder,
          border: Border.all(
            color: _focused
                ? AppColors.mutedPeriwinkle
                : AppColors.cocoonBorder,
          ),
        ),
        child: Padding(
          padding: AppSpacing.compactCardPadding,
          child: widget.isFeatured
              ? _buildFeaturedLayout(badge)
              : _buildCompactRowLayout(badge),
        ),
      ),
    );
  }

  Widget _buildFeaturedLayout(Widget? badge) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: 6,
          children: [
            Text(
              widget.label,
              style: AppTypography.labelMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            ?badge,
          ],
        ),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: _buildRawNumberField(style: AppTypography.displayNumber),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              widget.unit,
              style: AppTypography.headlineSm.copyWith(
                color: AppColors.secondaryFixedDim,
              ),
            ),
          ],
        ),
        if (widget.footnoteText != null) ...[
          const SizedBox(height: 4),
          Text(
            widget.footnoteText!,
            style: AppTypography.caption.copyWith(color: AppColors.outline),
          ),
        ],
      ],
    );
  }

  Widget _buildCompactRowLayout(Widget? badge) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.sm,
      runSpacing: 8,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 150, maxWidth: 210),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.label,
                style: AppTypography.caption.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  SizedBox(
                    width: 108,
                    child: _buildRawNumberField(
                      style: AppTypography.displayNumberSm,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    widget.unit,
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.secondaryFixedDim,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        ?badge,
      ],
    );
  }

  Widget _buildRawNumberField({required TextStyle style}) {
    return TextFormField(
      controller: widget.controller,
      focusNode: _focusNode,
      validator: widget.validator,
      onChanged: widget.onChanged,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      style: style,
      decoration: InputDecoration(
        isDense: true,
        filled: false,
        hintText: '0.0',
        hintStyle: style.copyWith(color: AppColors.outline),
        contentPadding: const EdgeInsets.symmetric(vertical: 4),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
      ),
    );
  }
}
