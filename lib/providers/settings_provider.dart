import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/YepAdmin/services/settings_service.dart';
import 'package:yep_admin/YepAdmin/settings/models/platform_settings_model.dart';

final settingsLoadingProvider = StateProvider<bool>((ref) => false);

class PlatformSettingsNotifier extends StateNotifier<PlatformSettingsModel> {
  final Ref _ref;

  PlatformSettingsNotifier(this._ref) : super(const PlatformSettingsModel()) {
    Future.microtask(() => fetchSettings());
  }

  /// Fetches platform settings dynamically from the backend
  Future<void> fetchSettings({bool force = false}) async {
    Future.microtask(() {
      _ref.read(settingsLoadingProvider.notifier).state = true;
    });

    try {
      final settings = await SettingsService.fetchSettings();
      state = settings;
    } catch (e) {
      debugPrint('Error loading settings from backend: $e');
    } finally {
      Future.microtask(() {
        _ref.read(settingsLoadingProvider.notifier).state = false;
      });
    }
  }

  /// Saves the current settings state to the backend database
  Future<bool> saveSettingsToServer() async {
    Future.microtask(() {
      _ref.read(settingsLoadingProvider.notifier).state = true;
    });

    try {
      final success = await SettingsService.updateSettings(state);
      if (success) {
        // Re-fetch to ensure sync with server
        await fetchSettings();
      }
      return success;
    } catch (e) {
      debugPrint('Error saving settings to backend: $e');
      return false;
    } finally {
      Future.microtask(() {
        _ref.read(settingsLoadingProvider.notifier).state = false;
      });
    }
  }

  /// Saves only referral architecture settings to backend (Tab 1)
  Future<bool> saveReferralSettingsOnly() async {
    Future.microtask(() {
      _ref.read(settingsLoadingProvider.notifier).state = true;
    });

    try {
      final success = await SettingsService.updateReferralSettings(
        activeSystem: state.activeSystem,
        referralCodeRequired: state.referralCodeRequired,
        levelThresholds: state.levelThresholds,
        levelNames: state.levelNames,
      );
      if (success) {
        await fetchSettings();
      }
      return success;
    } catch (e) {
      debugPrint('Error saving referral settings: $e');
      return false;
    } finally {
      Future.microtask(() {
        _ref.read(settingsLoadingProvider.notifier).state = false;
      });
    }
  }

  /// Saves only delivery charge configuration to backend (Tab 2)
  Future<bool> saveDeliverySettingsOnly() async {
    Future.microtask(() {
      _ref.read(settingsLoadingProvider.notifier).state = true;
    });

    try {
      final success = await SettingsService.updateDeliverySettings(
        enabled: state.deliveryEnabled,
        threshold: state.deliveryThreshold,
        charge: state.deliveryCharge,
      );
      if (success) {
        await fetchSettings();
      }
      return success;
    } catch (e) {
      debugPrint('Error saving delivery settings: $e');
      return false;
    } finally {
      Future.microtask(() {
        _ref.read(settingsLoadingProvider.notifier).state = false;
      });
    }
  }

  /// Saves only order sound notification setting (Tab 3: Notifications)
  Future<bool> saveOrderSoundOnly() async {
    try {
      final success = await SettingsService.updateGenericSetting(
        key: 'order_sound_enabled',
        value: state.orderSoundEnabled,
        description: 'Order sound notifications trigger',
      );
      return success;
    } catch (e) {
      debugPrint('Error saving order sound setting: $e');
      return false;
    }
  }

  /// Saves domain badges mapping (Tab: General -> Domain Badges)
  Future<bool> saveDomainBadgesOnly(dynamic badges) async {
    try {
      state = state.copyWith(domainBadges: badges);
      final success = await SettingsService.updateGenericSetting(
        key: 'domain_badges',
        value: badges,
        description: 'Store domain badges mapping',
      );
      return success;
    } catch (e) {
      debugPrint('Error saving domain badges: $e');
      return false;
    }
  }

  void updateSettings(PlatformSettingsModel updated) {
    state = updated;
  }

  void toggleHeadlineActive(bool value) {
    state = state.copyWith(isHeadlineActive: value);
  }

  void setScrollDuration(int seconds) {
    state = state.copyWith(scrollDurationSeconds: seconds);
  }

  void setHeadlineMessage(String message) {
    state = state.copyWith(headlineMessage: message);
  }

  void setNewArrivalsDuration(int days) {
    state = state.copyWith(newArrivalsDurationDays: days);
  }

  void toggleMainElement(bool value) {
    state = state.copyWith(isMainElementActive: value);
  }

  void toggleSpotlight(bool value) {
    state = state.copyWith(isSpotlightActive: value);
  }

  void toggleOfferPersistence(bool value) {
    state = state.copyWith(isOfferPersistenceActive: value);
  }

  void updateMainElement({
    String? title,
    String? offerTag,
    String? ctaText,
  }) {
    state = state.copyWith(
      mainElementTitle: title,
      mainElementOfferTag: offerTag,
      mainElementCtaText: ctaText,
    );
  }

  void updateSpotlight({
    String? imageUrl,
    String? title,
    String? subtitle,
    String? description,
    String? cta,
  }) {
    state = state.copyWith(
      spotlightImageUrl: imageUrl,
      spotlightTitle: title,
      spotlightSubtitle: subtitle,
      spotlightDescription: description,
      spotlightCtaText: cta,
    );
  }

  void updateOffer({
    String? title,
    String? badge,
    String? desc,
  }) {
    state = state.copyWith(
      offerTitle: title,
      offerDiscountBadge: badge,
      offerDescription: desc,
    );
  }

  void updateReferrals({
    double? rate,
    double? minPayout,
    int? holdDays,
  }) {
    state = state.copyWith(
      referralCommissionRate: rate,
      minimumPayoutThreshold: minPayout,
      escrowHoldDays: holdDays,
    );
  }

  void updateReferralSystem({
    String? activeSystem,
    bool? referralCodeRequired,
    Map<String, dynamic>? levelThresholds,
    Map<String, dynamic>? levelNames,
  }) {
    state = state.copyWith(
      activeSystem: activeSystem,
      referralCodeRequired: referralCodeRequired,
      levelThresholds: levelThresholds,
      levelNames: levelNames,
    );
  }

  void updateDelivery({
    bool? enabled,
    double? threshold,
    double? charge,
  }) {
    state = state.copyWith(
      deliveryEnabled: enabled,
      deliveryThreshold: threshold,
      deliveryCharge: charge,
    );
  }

  void updateOrderSound(bool enabled) {
    state = state.copyWith(orderSoundEnabled: enabled);
  }

  void updateDomainBadges(dynamic badges) {
    state = state.copyWith(domainBadges: badges);
  }

  void updateNotifications({
    bool? emailReg,
    bool? pushPayout,
    bool? adminDigest,
  }) {
    state = state.copyWith(
      emailOnRegistration: emailReg,
      pushOnPayout: pushPayout,
      dailyAdminDigest: adminDigest,
    );
  }

  void updateAccessControl({
    bool? enforce2FA,
    int? timeoutMinutes,
  }) {
    state = state.copyWith(
      enforce2FA: enforce2FA,
      sessionTimeoutMinutes: timeoutMinutes,
    );
  }
}

final platformSettingsProvider =
    StateNotifierProvider<PlatformSettingsNotifier, PlatformSettingsModel>(
        (ref) {
  return PlatformSettingsNotifier(ref);
});
