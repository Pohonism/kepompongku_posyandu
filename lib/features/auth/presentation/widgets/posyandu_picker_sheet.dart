import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/async_state_view.dart';
import '../../../../core/widgets/cocoon_modals.dart';
import '../../../../shared/models/posyandu.dart';
import '../providers/auth_providers.dart';

/// Membuka bottom sheet Layer 2 untuk memilih pangkalan Posyandu aktif
/// (digunakan oleh Login Kader & Akun Kader).
Future<Posyandu?> showPosyanduPickerSheet({
  required BuildContext context,
  required String currentPosyanduId,
}) {
  return showCocoonBottomSheet<Posyandu>(
    context: context,
    builder: (ctx) =>
        _PosyanduPickerContent(currentPosyanduId: currentPosyanduId),
  );
}

class _PosyanduPickerContent extends ConsumerWidget {
  const _PosyanduPickerContent({required this.currentPosyanduId});

  final String currentPosyanduId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncList = ref.watch(posyanduListProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(AppStrings.posyanduPickerTitle, style: AppTypography.headlineSm),
        const SizedBox(height: AppSpacing.xs),
        Text(
          AppStrings.posyanduPickerSubtitle,
          style: AppTypography.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AsyncStateView<List<Posyandu>>(
          value: asyncList,
          skeletonCount: 3,
          skeletonHeight: 72,
          onRetry: () => ref.invalidate(posyanduListProvider),
          dataBuilder: (items) {
            return Column(
              children: [
                for (int i = 0; i < items.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpacing.sm),
                  _PosyanduOptionTile(
                    posyandu: items[i],
                    isSelected: items[i].id == currentPosyanduId,
                    onTap: () => Navigator.of(context).pop(items[i]),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _PosyanduOptionTile extends StatelessWidget {
  const _PosyanduOptionTile({
    required this.posyandu,
    required this.isSelected,
    required this.onTap,
  });

  final Posyandu posyandu;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppColors.secondaryContainer.withValues(alpha: 0.45)
          : AppColors.surfaceContainerHigh.withValues(alpha: 0.55),
      borderRadius: AppRadius.lgBorder,
      child: InkWell(
        borderRadius: AppRadius.lgBorder,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgBorder,
            border: Border.all(
              color: isSelected
                  ? AppColors.mutedPeriwinkle
                  : AppColors.cocoonBorder,
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Padding(
              padding: AppSpacing.compactCardPadding,
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected
                          ? AppColors.luminousLavender.withValues(alpha: 0.2)
                          : AppColors.surfaceContainerHighest,
                    ),
                    child: Icon(
                      Symbols.location_on,
                      size: 20,
                      color: isSelected
                          ? AppColors.luminousLavender
                          : AppColors.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          posyandu.activeBaseLabel,
                          style: AppTypography.bodyMdMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(posyandu.address, style: AppTypography.caption),
                      ],
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Symbols.check_circle,
                      color: AppColors.etherealMint,
                      size: 22,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
