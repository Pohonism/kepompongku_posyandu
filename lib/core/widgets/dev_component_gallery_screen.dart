import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../shared/models/enums.dart';
import '../l10n/app_strings.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_background.dart';
import 'app_buttons.dart';
import 'app_text_field.dart';
import 'app_top_bar.dart';
import 'async_state_view.dart';
import 'avatar_circle.dart';
import 'cadre_bottom_nav.dart';
import 'cocoon_card.dart';
import 'cocoon_modals.dart';
import 'filter_chip_row.dart';
import 'kepompong_logo.dart';
import 'metric_tile.dart';
import 'parent_bottom_nav.dart';
import 'section_header.dart';
import 'selection_controls.dart';
import 'silk_thread.dart';
import 'status_chip.dart';

/// Halaman galeri komponen internal (`/dev/gallery`, aktif hanya pada `kDebugMode`)
/// untuk memverifikasi seluruh token `DESIGN.md` dan widget inti Fase 1.
class DevComponentGalleryScreen extends StatefulWidget {
  const DevComponentGalleryScreen({super.key});

  @override
  State<DevComponentGalleryScreen> createState() =>
      _DevComponentGalleryScreenState();
}

class _DevComponentGalleryScreenState extends State<DevComponentGalleryScreen> {
  final TextEditingController _phoneCtrl = TextEditingController(
    text: '081234567890',
  );
  final TextEditingController _pwdCtrl = TextEditingController(
    text: 'Posyandu24',
  );

  bool _rememberMe = true;
  bool _vitaminA = true;
  bool _waReminder = true;
  String _selectedMetricTab = 'bb';
  Gender _selectedGender = Gender.male;
  String _selectedFilter = 'all';
  int _parentTabIndex = 0;
  int _cadreTabIndex = 0;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _pwdCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const AppStackTopBar(
        title: AppStrings.devGalleryTitle,
        showActiveCadreChip: true,
      ),
      body: AppBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.margin,
              AppSpacing.md,
              AppSpacing.margin,
              AppSpacing.xl,
            ),
            children: [
              Text(
                AppStrings.devGallerySubtitle,
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 1. Emblem & Avatar
              const SectionHeader(
                title: 'Emblem & Avatar',
                leadingIcon: Symbols.auto_awesome,
              ),
              const SizedBox(height: AppSpacing.md),
              const CocoonCard(
                child: Wrap(
                  spacing: AppSpacing.lg,
                  runSpacing: AppSpacing.md,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    KepompongLogo(size: 84, showOrbitEnclosure: true),
                    KepompongLogo(size: 40),
                    AvatarCircle(
                      initials: 'SA',
                      radius: 28,
                      tone: AvatarTone.cocoonHalo,
                    ),
                    AvatarCircle(),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 2. Tipografi & Kartu Kepompong
              const SectionHeader(
                title: 'Tipografi & Kartu Kepompong',
                leadingIcon: Symbols.text_fields,
              ),
              const SizedBox(height: AppSpacing.md),
              CocoonCard(
                isActiveGlow: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Display LG 32/700', style: AppTypography.displayLg),
                    const SizedBox(height: AppSpacing.xs),
                    Text('36.0 kg • 142', style: AppTypography.displayNumber),
                    Text('Headline MD 24/600', style: AppTypography.headlineMd),
                    Text('Headline SM 20/600', style: AppTypography.headlineSm),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Body MD 16/400 — Pantau tumbuh kembang si kecil dalam hangatnya naungan cinta.',
                      style: AppTypography.bodyMd,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Caption 12/400 • Terintegrasi SATUSEHAT & e-PPGBM',
                      style: AppTypography.caption,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const CocoonCard(
                tone: CocoonCardTone.luminous,
                threadAnchor: SilkThreadAnchor.topRight,
                child: Row(
                  children: [
                    Expanded(
                      child: MetricTile(
                        label: 'Berat Badan',
                        value: '12.4',
                        unit: 'kg',
                        kmsStatus: GrowthStatus.garisHijau,
                        customStatusText: '+0.3 kg dr bln lalu',
                        leadingStatusIcon: Symbols.arrow_upward,
                        isOnLightSurface: true,
                      ),
                    ),
                    SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: MetricTile(
                        label: 'Tinggi Badan',
                        value: '88.5',
                        unit: 'cm',
                        kmsStatus: GrowthStatus.garisHijau,
                        customStatusText: 'Ideal kurva WHO',
                        isOnLightSurface: true,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 3. Status Chips (Anti-Ellipsis)
              const SectionHeader(
                title: 'Status Chip (Tanpa Ellipsis)',
                leadingIcon: Symbols.sell,
              ),
              const SizedBox(height: AppSpacing.md),
              const CocoonCard(
                threadAnchor: SilkThreadAnchor.bottomLeft,
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    StatusChip(variant: StatusChipVariant.terdaftar),
                    StatusChip(variant: StatusChipVariant.menunggu),
                    StatusChip(variant: StatusChipVariant.diperiksa),
                    StatusChip(variant: StatusChipVariant.selesai),
                    StatusChip(variant: StatusChipVariant.pantauan),
                    StatusChip(variant: StatusChipVariant.mendatang),
                    StatusChip(variant: StatusChipVariant.sedangAktif),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 4. Tombol & Modal Layer 2
              const SectionHeader(
                title: 'Tombol Kapsul & Modal Layer 2',
                leadingIcon: Symbols.touch_app,
              ),
              const SizedBox(height: AppSpacing.md),
              CocoonCard(
                child: Column(
                  children: [
                    PrimaryPillButton(
                      label: AppStrings.enterAsParent,
                      leadingIcon: Symbols.favorite,
                      leadingIconFill: true,
                      leadingInCircleBadge: true,
                      trailingIcon: Symbols.arrow_forward,
                      onPressed: () => _openSampleDialog(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    GhostPillButton(
                      label: AppStrings.enterAsCadre,
                      subtitle: AppStrings.cadreRoleSubtitle,
                      leadingIcon: Symbols.assignment_ind,
                      leadingIconFill: true,
                      leadingInCircleBadge: true,
                      trailingIcon: Symbols.chevron_right,
                      onPressed: () => _openSampleSheet(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const PrimaryPillButton(
                      label: AppStrings.connecting,
                      loadingLabel: AppStrings.connecting,
                      isLoading: true,
                      onPressed: null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DangerPillButton(
                      label: AppStrings.logoutButton,
                      leadingIcon: Symbols.logout,
                      onPressed: () => _openSampleDialog(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 5. Input & Kontrol Pilihan
              const SectionHeader(
                title: 'Input & Kontrol Pilihan',
                leadingIcon: Symbols.edit_note,
              ),
              const SizedBox(height: AppSpacing.md),
              CocoonCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      controller: _phoneCtrl,
                      label: AppStrings.labelWhatsappPhone,
                      trailingLabel: AppStrings.helperActiveInPosyandu,
                      hintText: AppStrings.hintPhoneExample,
                      leadingIcon: Symbols.phone_android,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    PasswordField(
                      controller: _pwdCtrl,
                      trailingLabel: AppStrings.forgotPassword,
                      onTrailingLabelTap: () => _openSampleSheet(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SegmentedPill<String>(
                      options: const [
                        SegmentedPillOption(
                          value: 'bb',
                          label: 'Berat Badan (kg)',
                        ),
                        SegmentedPillOption(
                          value: 'tb',
                          label: 'Tinggi Badan (cm)',
                        ),
                      ],
                      selectedValue: _selectedMetricTab,
                      onChanged: (val) =>
                          setState(() => _selectedMetricTab = val),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SegmentedPill<Gender>(
                      enclosedTrack: false,
                      options: const [
                        SegmentedPillOption(
                          value: Gender.male,
                          label: 'Laki-laki',
                          icon: Symbols.male,
                        ),
                        SegmentedPillOption(
                          value: Gender.female,
                          label: 'Perempuan',
                          icon: Symbols.female,
                        ),
                      ],
                      selectedValue: _selectedGender,
                      onChanged: (val) => setState(() => _selectedGender = val),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppCheckbox(
                      value: _rememberMe,
                      label: AppStrings.rememberMe,
                      onChanged: (val) => setState(() => _rememberMe = val),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppCheckbox(
                      value: _vitaminA,
                      showCardContainer: true,
                      label: Supplement.vitaminA.title,
                      subtitle: Supplement.vitaminA.periodNote,
                      onChanged: (val) => setState(() => _vitaminA = val),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ToggleRow(
                      label: 'Ingatkan via WhatsApp',
                      leadingIcon: Symbols.chat,
                      leadingIconColor: AppColors.etherealMint,
                      backgroundColor: AppColors.surfaceContainerLowest
                          .withValues(alpha: 0.6),
                      value: _waReminder,
                      onChanged: (val) => setState(() => _waReminder = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 6. Filter Row, InfoBanner, & Bottom Nav Previews
              const SectionHeader(
                title: 'Filter, Banner, & Navigasi Bawah',
                leadingIcon: Symbols.widgets,
              ),
              const SizedBox(height: AppSpacing.md),
              FilterChipRow<String>(
                horizontalPadding: 0,
                selectedValue: _selectedFilter,
                onSelected: (val) => setState(() => _selectedFilter = val),
                items: const [
                  FilterChipItem(value: 'all', label: 'Semua', count: 24),
                  FilterChipItem(
                    value: 'wait',
                    label: 'Menunggu',
                    count: 14,
                    dotColor: AppColors.statusTerdaftar,
                  ),
                  FilterChipItem(
                    value: 'exam',
                    label: 'Diperiksa',
                    count: 3,
                    dotColor: AppColors.statusDiperiksa,
                  ),
                  FilterChipItem(
                    value: 'done',
                    label: 'Selesai',
                    count: 7,
                    dotColor: AppColors.statusSelesai,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const InfoBanner(
                icon: Symbols.favorite,
                tone: InfoBannerTone.mint,
                title: 'Pertumbuhan Rayyan Berada di Jalur Emas',
                message: 'Kenaikan berat badan konsisten mengikuti kurva hijau standar WHO.',
              ),
              const SizedBox(height: AppSpacing.md),
              ParentBottomNav(
                currentIndex: _parentTabIndex,
                onTap: (idx) => setState(() => _parentTabIndex = idx),
              ),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: CadreBottomNav(
                  currentIndex: _cadreTabIndex,
                  onTap: (idx) => setState(() => _cadreTabIndex = idx),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // 7. State Loading & Empty
              const SectionHeader(
                title: 'State Async (Skeleton & Empty)',
                leadingIcon: Symbols.hourglass_empty,
              ),
              const SizedBox(height: AppSpacing.md),
              const GlassSkeletonBox(height: 84),
              const EmptyStateView(
                title: AppStrings.emptyQueueSearchTitle,
                message: AppStrings.emptyQueueSearchBody,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openSampleDialog(BuildContext context) {
    showCocoonDialog<void>(
      context: context,
      icon: Symbols.help_outline,
      title: AppStrings.helpDialogTitle,
      message: AppStrings.helpDialogBody,
      actions: [
        PrimaryPillButton(
          label: AppStrings.closeAction,
          expand: false,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  void _openSampleSheet(BuildContext context) {
    showCocoonBottomSheet<void>(
      context: context,
      builder: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.registerViaCadreSheetTitle,
            style: AppTypography.headlineSm,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            AppStrings.registerViaCadreSheetBody,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryPillButton(
            label: AppStrings.closeAction,
            onPressed: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }
}
