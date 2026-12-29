import 'dart:async';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../services/local_notification_engine.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Host overlay tingkat aplikasi yang menampilkan *Heads-Up Pop-up Notification*
/// melayang dari bagian atas layar setiap kali notifikasi lokal perangkat dipicu.
///
/// Bekerja berdampingan dengan notifikasi sistem Android (`flutter_local_notifications`),
/// sehingga baik di HP Android maupun di Browser Web pop-up selalu tampak jelas.
class LocalPopupOverlayHost extends StatefulWidget {
  const LocalPopupOverlayHost({super.key, required this.child});

  final Widget child;

  @override
  State<LocalPopupOverlayHost> createState() => _LocalPopupOverlayHostState();
}

class _LocalPopupOverlayHostState extends State<LocalPopupOverlayHost> {
  Timer? _autoDismissTimer;
  int? _lastShownId;

  bool get _isFlutterTest => Zone.current[#test.invoker] != null;

  @override
  void initState() {
    super.initState();
    LocalNotificationEngine.instance.activePopupBanner.addListener(
      _onBannerChanged,
    );
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    LocalNotificationEngine.instance.activePopupBanner.removeListener(
      _onBannerChanged,
    );
    super.dispose();
  }

  void _onBannerChanged() {
    final event = LocalNotificationEngine.instance.activePopupBanner.value;
    _autoDismissTimer?.cancel();

    if (event != null && event.id != _lastShownId && !_isFlutterTest) {
      _lastShownId = event.id;
      _autoDismissTimer = Timer(const Duration(seconds: 5), () {
        if (mounted) {
          LocalNotificationEngine.instance.dismissInAppBanner();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        ValueListenableBuilder<LocalPopupBannerEvent?>(
          valueListenable: LocalNotificationEngine.instance.activePopupBanner,
          builder: (context, event, _) {
            if (event == null) return const SizedBox.shrink();

            return Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.margin,
                    AppSpacing.sm,
                    AppSpacing.margin,
                    0,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Dismissible(
                        key: ValueKey<int>(event.id),
                        direction: DismissDirection.up,
                        onDismissed: (_) => LocalNotificationEngine.instance
                            .dismissInAppBanner(),
                        child: Material(
                          color: Colors.transparent,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerHighest
                                  .withValues(alpha: 0.97),
                              borderRadius: AppRadius.lgBorder,
                              border: Border.all(
                                color: AppColors.tertiaryFixed.withValues(
                                  alpha: 0.65,
                                ),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.45),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(
                                14,
                                12,
                                10,
                                12,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: AppColors.tertiaryContainer
                                          .withValues(alpha: 0.26),
                                    ),
                                    child: const Icon(
                                      Symbols.notifications_active,
                                      fill: 1,
                                      size: 20,
                                      color: AppColors.tertiaryFixed,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          event.badgeLabel,
                                          style: AppTypography.caption.copyWith(
                                            color: AppColors.tertiaryFixed,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.6,
                                            fontSize: 10,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          event.title,
                                          style: AppTypography.labelLg.copyWith(
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          event.body,
                                          style: AppTypography.caption.copyWith(
                                            color: AppColors.onSurfaceVariant,
                                            height: 1.38,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    icon: const Icon(
                                      Symbols.close,
                                      size: 18,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                    tooltip: 'Tutup notifikasi',
                                    onPressed: LocalNotificationEngine
                                        .instance
                                        .dismissInAppBanner,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
