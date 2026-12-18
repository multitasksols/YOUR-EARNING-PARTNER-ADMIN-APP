import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/providers/settings_provider.dart';
import 'package:yep_admin/YepAdmin/settings/models/platform_settings_model.dart';

import 'widgets/announcement_headline_card.dart';
import 'widgets/product_lifecycle_card.dart';
import 'widgets/marketing_elements_card.dart';
import 'widgets/other_settings_tabs.dart';
import 'widgets/access_control_card.dart';
import '../dashboard/widgets/admin_profile_avatar.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  int _activeTabIndex = 0;

  final TextEditingController _marqueeController = TextEditingController();
  final TextEditingController _daysController = TextEditingController();
  final TextEditingController _saleTitleController = TextEditingController();
  final TextEditingController _saleSubtitleController = TextEditingController();
  final TextEditingController _saleDiscountController = TextEditingController();
  final TextEditingController _saleCtaController = TextEditingController();
  final TextEditingController _spotlightImageController = TextEditingController();
  final TextEditingController _spotlightHeaderController = TextEditingController();
  final TextEditingController _spotlightCtaController = TextEditingController();
  final TextEditingController _spotlightCopyController = TextEditingController();
  final TextEditingController _offerTitleController = TextEditingController();
  final TextEditingController _offerBadgeController = TextEditingController();
  final TextEditingController _offerTextController = TextEditingController();
  final TextEditingController _offerCtaController = TextEditingController();

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _populateControllers(ref.read(platformSettingsProvider));
    });
  }

  void _populateControllers(PlatformSettingsModel settings) {
    if (_marqueeController.text != settings.headlineMessage) {
      _marqueeController.text = settings.headlineMessage;
    }
    if (_daysController.text != settings.newArrivalsDurationDays.toString()) {
      _daysController.text = settings.newArrivalsDurationDays.toString();
    }
    if (_saleTitleController.text != (settings.mainElementTitle ?? '')) {
      _saleTitleController.text = settings.mainElementTitle ?? '';
    }
    if (_saleSubtitleController.text != (settings.mainElementOfferTag ?? '')) {
      _saleSubtitleController.text = settings.mainElementOfferTag ?? '';
    }
    if (_saleCtaController.text != (settings.mainElementCtaText ?? '')) {
      _saleCtaController.text = settings.mainElementCtaText ?? '';
    }
    if (_spotlightImageController.text != (settings.spotlightImageUrl ?? '')) {
      _spotlightImageController.text = settings.spotlightImageUrl ?? '';
    }
    if (_spotlightHeaderController.text != (settings.spotlightTitle ?? '')) {
      _spotlightHeaderController.text = settings.spotlightTitle ?? '';
    }
    if (_spotlightCtaController.text != (settings.spotlightCtaText ?? '')) {
      _spotlightCtaController.text = settings.spotlightCtaText ?? '';
    }
    if (_spotlightCopyController.text != (settings.spotlightDescription ?? '')) {
      _spotlightCopyController.text = settings.spotlightDescription ?? '';
    }
    if (_offerTitleController.text != (settings.offerTitle ?? '')) {
      _offerTitleController.text = settings.offerTitle ?? '';
    }
    if (_offerBadgeController.text != (settings.offerDiscountBadge ?? '')) {
      _offerBadgeController.text = settings.offerDiscountBadge ?? '';
    }
    if (_offerTextController.text != (settings.offerDescription ?? '')) {
      _offerTextController.text = settings.offerDescription ?? '';
    }
  }

  Future<void> _saveAllChanges() async {
    if (_isSaving) return;
    HapticFeedback.heavyImpact();
    setState(() => _isSaving = true);

    final notifier = ref.read(platformSettingsProvider.notifier);

    notifier.setHeadlineMessage(_marqueeController.text);
    int? days = int.tryParse(_daysController.text);
    if (days != null) notifier.setNewArrivalsDuration(days);

    notifier.updateMainElement(
      title: _saleTitleController.text,
      offerTag: _saleSubtitleController.text,
      ctaText: _saleCtaController.text,
    );
    notifier.updateSpotlight(
      imageUrl: _spotlightImageController.text,
      title: _spotlightHeaderController.text,
      description: _spotlightCopyController.text,
      cta: _spotlightCtaController.text,
    );
    notifier.updateOffer(
      title: _offerTitleController.text,
      badge: _offerBadgeController.text,
      desc: _offerTextController.text,
    );

    final success = await notifier.saveSettingsToServer();
    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: success ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
        content: Row(
          children: [
            Icon(
              success ? Icons.check_circle_rounded : Icons.error_outline_rounded,
              color: Colors.white,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                success
                    ? 'Settings saved successfully'
                    : 'Failed to update settings',
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(platformSettingsProvider);
    final notifier = ref.read(platformSettingsProvider.notifier);
    final isLoading = ref.watch(settingsLoadingProvider);

    // Auto-update controllers when remote settings change (e.g. from initial fetch)
    ref.listen<PlatformSettingsModel>(platformSettingsProvider, (prev, next) {
      if (prev == null || prev != next) {
        _populateControllers(next);
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7), // iOS Grouped Background Color
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          SliverAppBar.large(
            backgroundColor: const Color(0xFFF2F2F7),
            surfaceTintColor: Colors.transparent,
            stretch: true,
            leading: Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu_rounded, color: Color(0xFF0F172A), size: 24),
                tooltip: 'Open Navigation Drawer',
                onPressed: () {
                  HapticFeedback.lightImpact();
                  ctx.findRootAncestorStateOfType<ScaffoldState>()?.openDrawer();
                },
              ),
            ),
            title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.5)),
            actions: [
              // Save All Changes Button matching website top-right
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Center(
                  child: CupertinoButton(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(10),
                    onPressed: _isSaving ? null : _saveAllChanges,
                    child: _isSaving
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(CupertinoIcons.floppy_disk, color: Colors.white, size: 14),
                              SizedBox(width: 5),
                              Text(
                                'Save All',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              // Sync / Refresh Button
              IconButton(
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: CupertinoColors.activeBlue),
                      )
                    : const Icon(CupertinoIcons.arrow_2_circlepath, color: CupertinoColors.activeBlue, size: 20),
                tooltip: 'Refresh Settings',
                onPressed: isLoading ? null : () => notifier.fetchSettings(force: true),
              ),
              // Dynamic Admin Profile Avatar
              const Padding(
                padding: EdgeInsets.only(right: 16, left: 4),
                child: Center(
                  child: AdminProfileAvatar(
                    radius: 16,
                    showOnlineIndicator: true,
                  ),
                ),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: CupertinoSlidingSegmentedControl<int>(
                    groupValue: _activeTabIndex,
                    backgroundColor: const Color(0xFFE5E5EA),
                    thumbColor: Colors.white,
                    children: {
                      0: _buildSegmentText('General'),
                      1: _buildSegmentText('Referrals'),
                      2: _buildSegmentText('Notifications'),
                      3: _buildSegmentText('Access Control'),
                    },
                    onValueChanged: (int? value) {
                      if (value != null) {
                        HapticFeedback.selectionClick();
                        setState(() => _activeTabIndex = value);
                      }
                    },
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOut,
              switchOutCurve: Curves.easeIn,
              child: _buildActiveTab(settings, notifier),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12, letterSpacing: -0.3)),
    );
  }

  Widget _buildActiveTab(PlatformSettingsModel settings, PlatformSettingsNotifier notifier) {
    if (_activeTabIndex == 0) {
      return _buildGeneralTab(settings, notifier);
    } else if (_activeTabIndex == 1) {
      return _buildReferralsTab();
    } else if (_activeTabIndex == 2) {
      return _buildNotificationsTab();
    } else {
      return _buildAccessControlTab();
    }
  }

  Widget _buildGeneralTab(PlatformSettingsModel settings, PlatformSettingsNotifier notifier) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100), // padding for FAB
      child: Column(
        children: [
          AnnouncementHeadlineCard(
            isActive: settings.isHeadlineActive,
            onToggle: notifier.toggleHeadlineActive,
            scrollDuration: settings.scrollDurationSeconds,
            onDurationChange: (v) => notifier.setScrollDuration(v.toInt()),
            messageController: _marqueeController,
          ),
          const SizedBox(height: 24),
          ProductLifecycleCard(daysController: _daysController),
          const SizedBox(height: 24),
          const DeliverySettingsCard(),
          const SizedBox(height: 24),
          MarketingPopupsSection(
            settings: settings,
            notifier: notifier,
            saleTitleController: _saleTitleController,
            saleSubtitleController: _saleSubtitleController,
            saleDiscountController: _saleDiscountController,
            saleCtaController: _saleCtaController,
            spotlightImageController: _spotlightImageController,
            spotlightHeaderController: _spotlightHeaderController,
            spotlightCtaController: _spotlightCtaController,
            spotlightCopyController: _spotlightCopyController,
            offerTitleController: _offerTitleController,
            offerBadgeController: _offerBadgeController,
            offerTextController: _offerTextController,
            offerCtaController: _offerCtaController,
          ),
          const SizedBox(height: 24),
          const DomainBadgesList(),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: CupertinoButton(
              color: CupertinoColors.activeBlue,
              borderRadius: BorderRadius.circular(14),
              onPressed: _isSaving ? null : _saveAllChanges,
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Save General Settings', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.5)),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildReferralsTab() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: RewardArchitectureCard(),
    );
  }

  Widget _buildNotificationsTab() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: NotificationsSettingsCard(),
    );
  }

  Widget _buildAccessControlTab() {
    return const Padding(
      padding: EdgeInsets.all(16),
      child: AccessControlMatrixCard(),
    );
  }
}
