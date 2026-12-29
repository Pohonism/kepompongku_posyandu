import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_buttons.dart';
import 'cocoon_card.dart';

/// Skeleton bernuansa kaca lembut untuk state `loading` tanpa paket shimmer eksternal.
class GlassSkeletonBox extends StatefulWidget {
  const GlassSkeletonBox({
    super.key,
    this.height = 112,
    this.width = double.infinity,
    this.borderRadius = AppRadius.xlBorder,
  });

  final double height;
  final double width;
  final BorderRadius borderRadius;

  @override
  State<GlassSkeletonBox> createState() => _GlassSkeletonBoxState();
}

class _GlassSkeletonBoxState extends State<GlassSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha = 0.05 + (_controller.value * 0.07);
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: alpha),
            borderRadius: widget.borderRadius,
            border: Border.all(
              color: AppColors.cocoonBorder.withValues(alpha: 0.5),
            ),
          ),
        );
      },
    ),
    );
  }
}

class GlassSkeletonList extends StatelessWidget {
  const GlassSkeletonList({
    super.key,
    this.itemCount = 3,
    this.itemHeight = 132,
  });

  final int itemCount;
  final double itemHeight;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppStrings.loadingGentle,
      child: Column(
        children: [
          for (int i = 0; i < itemCount; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.gutter),
            GlassSkeletonBox(height: itemHeight),
          ],
        ],
      ),
    );
  }
}

/// Tampilan state kosong (`EmptyStateView`) bernada hangat dan mengayomi.
class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.title,
    required this.message,
    this.icon = Symbols.child_care,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.xl,
        horizontal: AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.surfaceContainer,
              border: Border.all(color: AppColors.cocoonBorder),
              boxShadow: [
                BoxShadow(
                  color: AppColors.secondary.withValues(alpha: 0.16),
                  blurRadius: 16,
                ),
              ],
            ),
            child: Icon(icon, size: 32, color: AppColors.secondary),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.headlineSm,
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMd.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppSpacing.md),
            GhostPillButton(
              label: actionLabel!,
              expand: false,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

/// Tampilan state gagal (`ErrorStateView`) lengkap dengan tombol **Coba Lagi**.
class ErrorStateView extends StatelessWidget {
  const ErrorStateView({
    super.key,
    this.title = AppStrings.genericErrorTitle,
    required this.message,
    required this.onRetry,
  });

  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return CocoonCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.error.withValues(alpha: 0.12),
            ),
            child: const Icon(
              Symbols.cloud_off,
              color: AppColors.error,
              size: 26,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.headlineSm,
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          GhostPillButton(
            label: AppStrings.retryAction,
            leadingIcon: Symbols.refresh,
            expand: false,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

/// Pembungkus konsisten untuk `AsyncValue<T>` dari Riverpod.
class AsyncStateView<T> extends StatelessWidget {
  const AsyncStateView({
    super.key,
    required this.value,
    required this.onRetry,
    required this.dataBuilder,
    this.skeletonCount = 3,
    this.skeletonHeight = 132,
  });

  final AsyncValue<T> value;
  final VoidCallback onRetry;
  final Widget Function(T data) dataBuilder;
  final int skeletonCount;
  final double skeletonHeight;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnRefresh: false,
      loading: () => GlassSkeletonList(
        itemCount: skeletonCount,
        itemHeight: skeletonHeight,
      ),
      error: (err, _) => ErrorStateView(
        message: err.toString().isNotEmpty
            ? err.toString()
            : AppStrings.genericErrorBody,
        onRetry: onRetry,
      ),
      data: dataBuilder,
    );
  }
}
