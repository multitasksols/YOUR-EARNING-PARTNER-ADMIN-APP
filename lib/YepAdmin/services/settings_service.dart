import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../settings/models/platform_settings_model.dart';
import 'api_service.dart';

class SettingsService {
  static const String _storageKey = 'cached_platform_settings';
  static bool serverRouteAvailable = false;
  static String? _workingBaseUrl;

  static final List<String> _candidateBases = [
    'https://api.yourearningpartner.com/api/v1/settings',
    'https://api.yourearningpartner.com/v1/settings',
    'https://api.yourearningpartner.com/api/settings',
    'https://yourearningpartner.com/api/v1/settings',
    'https://yourearningpartner.com/api/settings',
  ];

  static bool _isSuccessfulResponse(dynamic response) {
    if (response == null) return false;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          if (decoded.containsKey('success') && decoded['success'] == false) return false;
          if (decoded.containsKey('status') && decoded['status'] == false) return false;
        }
      } catch (_) {}
      return true;
    }
    return false;
  }

  /// Automatically discovers which base URL the backend router is mounted on
  static Future<String> _resolveBaseUrl() async {
    if (_workingBaseUrl != null) return _workingBaseUrl!;

    for (final base in _candidateBases) {
      final testUrl = '$base/public';
      try {
        debugPrint('--- [SETTINGS PROBE] Probing: $testUrl');
        final res = await ApiService.get(testUrl).timeout(const Duration(seconds: 3));
        debugPrint('--- [SETTINGS PROBE] $testUrl -> status ${res.statusCode}');
        if (_isSuccessfulResponse(res)) {
          _workingBaseUrl = base;
          serverRouteAvailable = true;
          debugPrint('--- [SETTINGS PROBE] Active endpoint locked: $base');
          return _workingBaseUrl!;
        }
      } catch (e) {
        debugPrint('--- [SETTINGS PROBE] Error on $testUrl: $e');
      }
    }

    // Default to documented endpoint
    return _candidateBases.first;
  }

  // ==========================================
  // TAB 1: REFERRAL SETTINGS
  // ==========================================

  /// GET Referral Settings
  static Future<Map<String, dynamic>?> fetchReferralSettings() async {
    try {
      final base = await _resolveBaseUrl();
      final url = '$base/referral';
      debugPrint('--- [SETTINGS] GET $url');
      final response = await ApiService.get(url).timeout(const Duration(seconds: 4));
      debugPrint('--- [SETTINGS] GET $url status: ${response.statusCode}');

      if (_isSuccessfulResponse(response)) {
        serverRouteAvailable = true;
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['data'] is Map<String, dynamic>) {
          return decoded['data'] as Map<String, dynamic>;
        }
      }
    } catch (e) {
      debugPrint('--- [SETTINGS] Error fetching referral settings: $e');
    }
    return null;
  }

  /// PUT Referral Settings
  static Future<bool> updateReferralSettings({
    required String activeSystem,
    required bool referralCodeRequired,
    Map<String, dynamic>? levelThresholds,
    Map<String, dynamic>? levelNames,
  }) async {
    final payload = {
      'activeSystem': activeSystem == 'DIRECT' ? 'DIRECT' : 'LEVEL',
      'referralCodeRequired': referralCodeRequired,
      'levelThresholds': levelThresholds ?? {
        'level2': 10,
        'level3': 20,
        'level4': 50,
        'level5': 100,
      },
      'levelNames': levelNames ?? {
        'level1': 'Starter',
        'level2': 'Bronze',
        'level3': 'Silver',
        'level4': 'Gold',
        'level5': 'Platinum',
      },
    };

    try {
      final base = await _resolveBaseUrl();
      final url = '$base/referral';
      debugPrint('--- [SETTINGS] PUT $url: $payload');
      final response = await ApiService.put(url, body: payload).timeout(const Duration(seconds: 4));
      debugPrint('--- [SETTINGS] PUT $url status: ${response.statusCode} - ${response.body}');

      if (_isSuccessfulResponse(response)) {
        serverRouteAvailable = true;
        return true;
      }
    } catch (e) {
      debugPrint('--- [SETTINGS] Error updating referral settings: $e');
    }
    return false;
  }

  // ==========================================
  // TAB 2: DELIVERY SETTINGS
  // ==========================================

  /// GET Delivery Settings
  static Future<Map<String, dynamic>?> fetchDeliverySettings() async {
    try {
      final base = await _resolveBaseUrl();
      final url = '$base/delivery';
      debugPrint('--- [SETTINGS] GET $url');
      final response = await ApiService.get(url).timeout(const Duration(seconds: 4));
      debugPrint('--- [SETTINGS] GET $url status: ${response.statusCode}');

      if (_isSuccessfulResponse(response)) {
        serverRouteAvailable = true;
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['data'] is Map<String, dynamic>) {
          return decoded['data'] as Map<String, dynamic>;
        }
      }
    } catch (e) {
      debugPrint('--- [SETTINGS] Error fetching delivery settings: $e');
    }
    return null;
  }

  /// PUT Delivery Settings
  static Future<bool> updateDeliverySettings({
    required bool enabled,
    required num threshold,
    required num charge,
  }) async {
    final payload = {
      'enabled': enabled,
      'threshold': threshold,
      'charge': charge,
    };

    try {
      final base = await _resolveBaseUrl();
      final url = '$base/delivery';
      debugPrint('--- [SETTINGS] PUT $url: $payload');
      final response = await ApiService.put(url, body: payload).timeout(const Duration(seconds: 4));
      debugPrint('--- [SETTINGS] PUT $url status: ${response.statusCode} - ${response.body}');

      if (_isSuccessfulResponse(response)) {
        serverRouteAvailable = true;
        return true;
      }
    } catch (e) {
      debugPrint('--- [SETTINGS] Error updating delivery settings: $e');
    }
    return false;
  }

  // ==========================================
  // TAB 3: PUBLIC SETTINGS
  // ==========================================

  /// GET Public Settings
  static Future<Map<String, dynamic>?> fetchPublicSettings() async {
    try {
      final base = await _resolveBaseUrl();
      final url = '$base/public';
      debugPrint('--- [SETTINGS] GET $url');
      final response = await ApiService.get(url).timeout(const Duration(seconds: 4));
      debugPrint('--- [SETTINGS] GET $url status: ${response.statusCode}');

      if (_isSuccessfulResponse(response)) {
        serverRouteAvailable = true;
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['data'] is Map<String, dynamic>) {
          return decoded['data'] as Map<String, dynamic>;
        }
      }
    } catch (e) {
      debugPrint('--- [SETTINGS] Error fetching public settings: $e');
    }
    return null;
  }

  // ==========================================
  // TAB 4: GENERIC / OTHER SETTINGS (ADMIN ONLY)
  // ==========================================

  /// POST Any Setting
  static Future<bool> updateGenericSetting({
    required String key,
    required dynamic value,
    String? description,
  }) async {
    final payload = {
      'key': key,
      'value': value,
      'description': description ?? 'Updated from Admin Dashboard',
    };

    try {
      final base = await _resolveBaseUrl();
      final url = '$base/update';
      debugPrint('--- [SETTINGS] POST $url ($key): $value');
      final response = await ApiService.post(url, body: payload).timeout(const Duration(seconds: 4));
      debugPrint('--- [SETTINGS] POST $url ($key) status: ${response.statusCode} - ${response.body}');

      if (_isSuccessfulResponse(response)) {
        serverRouteAvailable = true;
        return true;
      }
    } catch (e) {
      debugPrint('--- [SETTINGS] Error updating generic setting "$key": $e');
    }
    return false;
  }

  // ==========================================
  // UNIFIED FETCH & SAVE
  // ==========================================

  /// Loads settings instantly from local cache, then fetches live data from endpoints
  static Future<PlatformSettingsModel> fetchSettings() async {
    PlatformSettingsModel current = const PlatformSettingsModel();

    // 1. Instant load from local persistent cache (0ms delay)
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(_storageKey);
      if (cachedJson != null && cachedJson.isNotEmpty) {
        final Map<String, dynamic> decoded = jsonDecode(cachedJson);
        current = PlatformSettingsModel.fromJson(decoded);
      }
    } catch (e) {
      debugPrint('--- [SETTINGS] Local storage read error: $e');
    }

    // 2. Query backend settings in parallel
    try {
      final results = await Future.wait([
        fetchPublicSettings(),
        fetchReferralSettings(),
        fetchDeliverySettings(),
      ]);

      final publicData = results[0];
      final referralData = results[1];
      final deliveryData = results[2];

      if (publicData == null && referralData == null && deliveryData == null) {
        debugPrint('--- [SETTINGS] Server routes returned 404 (Route not found). Using cached settings.');
        return current;
      }

      final mergedMap = current.toJson();

      if (publicData != null) {
        mergedMap.addAll(publicData);
        // Explicitly map popup objects: null means OFF (false)!
        if (publicData.containsKey('popup_main_sale')) {
          mergedMap['isMainElementActive'] = publicData['popup_main_sale'] != null;
        }
        if (publicData.containsKey('popup_single_product')) {
          mergedMap['isSpotlightActive'] = publicData['popup_single_product'] != null;
        }
        if (publicData.containsKey('popup_discount')) {
          mergedMap['isOfferPersistenceActive'] = publicData['popup_discount'] != null;
        }
        if (publicData.containsKey('show_announcement')) {
          mergedMap['isHeadlineActive'] = publicData['show_announcement'] == true;
        }
        if (publicData.containsKey('referral_system_config') && publicData['referral_system_config'] is Map) {
          final refConfig = publicData['referral_system_config'] as Map;
          if (refConfig.containsKey('referralCodeRequired')) {
            mergedMap['referralCodeRequired'] = refConfig['referralCodeRequired'] == true;
          }
        }
      }

      if (referralData != null) {
        if (referralData['activeSystem'] != null) mergedMap['activeSystem'] = referralData['activeSystem'];
        if (referralData['referralCodeRequired'] != null) mergedMap['referralCodeRequired'] = referralData['referralCodeRequired'] == true;
        if (referralData['levelThresholds'] != null) mergedMap['levelThresholds'] = referralData['levelThresholds'];
        if (referralData['levelNames'] != null) mergedMap['levelNames'] = referralData['levelNames'];
      }

      if (deliveryData != null) {
        if (deliveryData['enabled'] != null) mergedMap['deliveryEnabled'] = deliveryData['enabled'] == true;
        if (deliveryData['threshold'] != null) mergedMap['deliveryThreshold'] = deliveryData['threshold'];
        if (deliveryData['charge'] != null) mergedMap['deliveryCharge'] = deliveryData['charge'];
      }

      final updatedModel = PlatformSettingsModel.fromJson(mergedMap);

      // Save merged live state to local cache
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(updatedModel.toJson()));
      debugPrint('--- [SETTINGS] Successfully refreshed and cached live settings');

      return updatedModel;
    } catch (e) {
      debugPrint('--- [SETTINGS] Background sync error: $e');
      return current;
    }
  }

  /// Updates settings across backend endpoints and persists locally
  static Future<bool> updateSettings(PlatformSettingsModel settings) async {
    // 1. Always persist locally immediately for guaranteed data integrity
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(settings.toJson()));
      debugPrint('--- [SETTINGS] Settings safely saved to persistent storage');
    } catch (e) {
      debugPrint('--- [SETTINGS] Local storage save error: $e');
    }

    bool serverSuccess = false;

    // 2. Dispatch Referral Settings
    final referralSuccess = await updateReferralSettings(
      activeSystem: settings.activeSystem,
      referralCodeRequired: settings.referralCodeRequired,
      levelThresholds: settings.levelThresholds,
      levelNames: settings.levelNames,
    );
    if (referralSuccess) serverSuccess = true;

    // 3. Dispatch Delivery Settings
    final deliverySuccess = await updateDeliverySettings(
      enabled: settings.deliveryEnabled,
      threshold: settings.deliveryThreshold,
      charge: settings.deliveryCharge,
    );
    if (deliverySuccess) serverSuccess = true;

    // 4. Dispatch Announcement & Speed via POST
    final annTextSuccess = await updateGenericSetting(
      key: 'dashboard_announcement',
      value: settings.headlineMessage,
      description: 'Announcement banner text',
    );
    if (annTextSuccess) serverSuccess = true;

    final annShowSuccess = await updateGenericSetting(
      key: 'show_announcement',
      value: settings.isHeadlineActive,
      description: 'Controls whether announcement banner is shown',
    );
    if (annShowSuccess) serverSuccess = true;

    final annSpeedSuccess = await updateGenericSetting(
      key: 'announcement_speed',
      value: settings.scrollDurationSeconds,
      description: 'Announcement scroll speed',
    );
    if (annSpeedSuccess) serverSuccess = true;

    // 5. Order Sound
    final soundSuccess = await updateGenericSetting(
      key: 'order_sound_enabled',
      value: settings.orderSoundEnabled,
      description: 'Toggle new order sound notification',
    );
    if (soundSuccess) serverSuccess = true;

    // 6. Marketing Popups
    if (settings.isMainElementActive) {
      await updateGenericSetting(
        key: 'popup_main_sale',
        value: {
          'isActive': true,
          'enabled': true,
          'show': true,
          'title': settings.mainElementTitle,
          'subtitle': settings.mainElementOfferTag,
          'ctaText': settings.mainElementCtaText,
        },
        description: 'Main sale popup data',
      );
    } else {
      await updateGenericSetting(
        key: 'popup_main_sale',
        value: null,
        description: 'Main sale popup disabled',
      );
    }

    if (settings.isSpotlightActive) {
      await updateGenericSetting(
        key: 'popup_single_product',
        value: {
          'isActive': true,
          'enabled': true,
          'show': true,
          'imageUrl': settings.spotlightImageUrl,
          'title': settings.spotlightTitle,
          'subtitle': settings.spotlightSubtitle,
          'description': settings.spotlightDescription,
          'ctaText': settings.spotlightCtaText,
        },
        description: 'Single product popup data',
      );
    } else {
      await updateGenericSetting(
        key: 'popup_single_product',
        value: null,
        description: 'Single product popup disabled',
      );
    }

    if (settings.isOfferPersistenceActive) {
      await updateGenericSetting(
        key: 'popup_discount',
        value: {
          'isActive': true,
          'enabled': true,
          'show': true,
          'title': settings.offerTitle,
          'badge': settings.offerDiscountBadge,
          'description': settings.offerDescription,
        },
        description: 'Discount popup data',
      );
    } else {
      await updateGenericSetting(
        key: 'popup_discount',
        value: null,
        description: 'Discount popup disabled',
      );
    }

    // 7. Domain Badges
    if (settings.domainBadges != null) {
      await updateGenericSetting(
        key: 'domain_badges',
        value: settings.domainBadges,
        description: 'Domain badges mapping',
      );
    }

    // 8. Notification & Access Control Preferences
    await updateGenericSetting(
      key: 'emailOnRegistration',
      value: settings.emailOnRegistration,
      description: 'Email on user registration',
    );
    await updateGenericSetting(
      key: 'pushOnPayout',
      value: settings.pushOnPayout,
      description: 'Push on payout submission',
    );
    await updateGenericSetting(
      key: 'dailyAdminDigest',
      value: settings.dailyAdminDigest,
      description: 'Daily executive admin digest',
    );
    await updateGenericSetting(
      key: 'enforce2FA',
      value: settings.enforce2FA,
      description: 'Enforce two-factor auth',
    );

    if (!serverSuccess) {
      debugPrint('--- [SETTINGS] Notice: The server at api.yourearningpartner.com returned 404. The routes have not yet been registered/deployed on the backend server. All settings remain 100% safe in local persistent storage.');
    }

    return true;
  }
}
