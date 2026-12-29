import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'silk_thread.dart';

/// Kontainer Modal & BottomSheet Layer 2 sesuai `DESIGN.md`:
/// - Fill `rgba(35, 37, 43, 0.85)` + `BackdropFilter` blur 10
/// - Border `1px solid rgba(233, 231, 245, 0.25)`
/// - Ambient glow `0px 8px 32px rgba(184, 181, 224, 0.12)`
class CocoonModalSurface extends StatelessWidget {
  const CocoonModalSurface({
    super.key,
    required this.child,
    this.borderRadius = AppRadius.xlBorder,
    this.padding = AppSpacing.cardPadding,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: const [
          BoxShadow(
            color: AppColors.modalAmbientGlow,
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: AppRadius.modalBlurSigma,
            sigmaY: AppRadius.modalBlurSigma,
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.modalSurface,
              borderRadius: borderRadius,
              border: Border.all(color: AppColors.modalBorder),
            ),
            child: Stack(
              children: [
                const Positioned(
                  top: -28,
                  right: -28,
                  child: SilkThread(opacity: 0.2, size: Size(128, 128)),
                ),
                Padding(padding: padding, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<T?> showCocoonDialog<T>({
  required BuildContext context,
  required String title,
  required String message,
  IconData? icon,
  Color? iconColor,
  List<Widget> actions = const [],
  Widget? extraContent,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: Colors.black.withValues(alpha: 0.62),
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.margin,
          vertical: AppSpacing.lg,
        ),
        child: CocoonModalSurface(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icon != null) ...[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (iconColor ?? AppColors.mutedPeriwinkle)
                          .withValues(alpha: 0.16),
                    ),
                    child: Icon(
                      icon,
                      color: iconColor ?? AppColors.mutedPeriwinkle,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                Text(title, style: AppTypography.headlineSm),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message,
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                if (extraContent != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  extraContent,
                ],
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    alignment: WrapAlignment.end,
                    children: actions,
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

Future<T?> showCocoonBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.62),
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: CocoonModalSurface(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: AppColors.outlineVariant,
                        borderRadius: AppRadius.pillBorder,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  builder(sheetContext),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
