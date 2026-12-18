import 'dart:convert';

class PlatformSettingsModel {
  final bool isHeadlineActive;
  final String headlineMessage;
  final int scrollDurationSeconds;
  final int newArrivalsDurationDays;
  final bool isMainElementActive;
  final bool isSpotlightActive;
  final bool isOfferPersistenceActive;
  final String? mainElementTitle;
  final String? mainElementOfferTag;
  final String? mainElementCtaText;
  final String? spotlightImageUrl;
  final String? spotlightTitle;
  final String? spotlightSubtitle;
  final String? spotlightDescription;
  final String? spotlightCtaText;
  final String? offerTitle;
  final String? offerDiscountBadge;
  final String? offerDescription;
  final double referralCommissionRate;
  final double minimumPayoutThreshold;
  final int escrowHoldDays;
  final bool emailOnRegistration;
  final bool pushOnPayout;
  final bool dailyAdminDigest;
  final bool enforce2FA;
  final int sessionTimeoutMinutes;

  // Tab 1: Referral system settings
  final String activeSystem; // "DIRECT" or "LEVEL"
  final bool referralCodeRequired;
  final Map<String, dynamic> levelThresholds;
  final Map<String, dynamic> levelNames;

  // Tab 2: Delivery settings
  final bool deliveryEnabled;
  final double deliveryThreshold;
  final double deliveryCharge;

  // Public / Generic settings
  final bool orderSoundEnabled;
  final dynamic domainBadges;
  final Map<String, dynamic>? popupMainSale;
  final Map<String, dynamic>? popupSingleProduct;
  final Map<String, dynamic>? popupDiscount;

  const PlatformSettingsModel({
    this.isHeadlineActive = true,
    this.headlineMessage = 'Welcome to YEP!',
    this.scrollDurationSeconds = 30,
    this.newArrivalsDurationDays = 30,
    this.isMainElementActive = true,
    this.isSpotlightActive = true,
    this.isOfferPersistenceActive = true,
    this.mainElementTitle = 'FLASH SALE',
    this.mainElementOfferTag = 'UP TO 50% OFF',
    this.mainElementCtaText = 'SHOP NOW',
    this.spotlightImageUrl = 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600',
    this.spotlightTitle = 'Featured Collection',
    this.spotlightSubtitle = 'Exclusive Handpicked Deals',
    this.spotlightDescription = 'Discover premium curated collections',
    this.spotlightCtaText = 'Explore Now',
    this.offerTitle = 'VIP Referral Discount',
    this.offerDiscountBadge = 'Save 20%',
    this.offerDescription = 'Join our referral tier today',
    this.referralCommissionRate = 10.0,
    this.minimumPayoutThreshold = 100.0,
    this.escrowHoldDays = 7,
    this.emailOnRegistration = true,
    this.pushOnPayout = true,
    this.dailyAdminDigest = false,
    this.enforce2FA = false,
    this.sessionTimeoutMinutes = 60,
    this.activeSystem = 'LEVEL',
    this.referralCodeRequired = false,
    this.levelThresholds = const {
      'level2': 10,
      'level3': 20,
      'level4': 50,
      'level5': 100,
    },
    this.levelNames = const {
      'level1': 'Starter',
      'level2': 'Bronze',
      'level3': 'Silver',
      'level4': 'Gold',
      'level5': 'Platinum',
    },
    this.deliveryEnabled = false,
    this.deliveryThreshold = 1000.0,
    this.deliveryCharge = 0.0,
    this.orderSoundEnabled = true,
    this.domainBadges,
    this.popupMainSale,
    this.popupSingleProduct,
    this.popupDiscount,
  });

  factory PlatformSettingsModel.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic val) {
      if (val is num) return val.toDouble();
      if (val is String) return double.tryParse(val);
      return null;
    }

    int? parseInt(dynamic val) {
      if (val is num) return val.toInt();
      if (val is String) return int.tryParse(val);
      return null;
    }

    bool? parseBool(dynamic val) {
      if (val is bool) return val;
      if (val is String) return val.toLowerCase() == 'true' || val == '1';
      if (val is num) return val == 1;
      return null;
    }

    Map<String, dynamic>? refConfig;
    if (json['referral_system_config'] is Map<String, dynamic>) {
      refConfig = json['referral_system_config'] as Map<String, dynamic>;
    } else if (json['data'] is Map<String, dynamic> && json['data']['referral_system_config'] is Map<String, dynamic>) {
      refConfig = json['data']['referral_system_config'] as Map<String, dynamic>;
    }

    // Parse popups if available
    Map<String, dynamic>? mainSale;
    if (json['popup_main_sale'] is Map<String, dynamic>) {
      mainSale = json['popup_main_sale'] as Map<String, dynamic>;
    } else if (json['popupMainSale'] is Map<String, dynamic>) {
      mainSale = json['popupMainSale'] as Map<String, dynamic>;
    }

    Map<String, dynamic>? singleProd;
    if (json['popup_single_product'] is Map<String, dynamic>) {
      singleProd = json['popup_single_product'] as Map<String, dynamic>;
    } else if (json['popupSingleProduct'] is Map<String, dynamic>) {
      singleProd = json['popupSingleProduct'] as Map<String, dynamic>;
    }

    Map<String, dynamic>? discount;
    if (json['popup_discount'] is Map<String, dynamic>) {
      discount = json['popup_discount'] as Map<String, dynamic>;
    } else if (json['popupDiscount'] is Map<String, dynamic>) {
      discount = json['popupDiscount'] as Map<String, dynamic>;
    }

    final headline = json['dashboard_announcement'] ??
        json['headlineMessage'] ??
        json['headline'] ??
        json['announcement'] ??
        json['marquee'];

    final activeSystemVal = json['activeSystem']?.toString() ??
        refConfig?['activeSystem']?.toString() ??
        'LEVEL';

    final refCodeReq = parseBool(
          json['referralCodeRequired'] ??
          refConfig?['referralCodeRequired'],
        ) ?? false;

    Map<String, dynamic> lvlThresholds = const {
      'level2': 10,
      'level3': 20,
      'level4': 50,
      'level5': 100,
    };
    if (json['levelThresholds'] is Map<String, dynamic>) {
      lvlThresholds = Map<String, dynamic>.from(json['levelThresholds'] as Map);
    } else if (refConfig?['levelThresholds'] is Map<String, dynamic>) {
      lvlThresholds = Map<String, dynamic>.from(refConfig!['levelThresholds'] as Map);
    }

    Map<String, dynamic> lvlNames = const {
      'level1': 'Starter',
      'level2': 'Bronze',
      'level3': 'Silver',
      'level4': 'Gold',
      'level5': 'Platinum',
    };
    if (json['levelNames'] is Map<String, dynamic>) {
      lvlNames = Map<String, dynamic>.from(json['levelNames'] as Map);
    } else if (refConfig?['levelNames'] is Map<String, dynamic>) {
      lvlNames = Map<String, dynamic>.from(refConfig!['levelNames'] as Map);
    }

    bool parsePopupState(dynamic popupObj, dynamic directBool, bool defaultValue) {
      if (directBool is bool) return directBool;
      if (directBool != null) {
        final b = parseBool(directBool);
        if (b != null) return b;
      }
      if (popupObj == null) return false;
      if (popupObj is Map) {
        if (popupObj.containsKey('isActive')) {
          final b = parseBool(popupObj['isActive']);
          if (b != null) return b;
        }
        if (popupObj.containsKey('enabled')) {
          final b = parseBool(popupObj['enabled']);
          if (b != null) return b;
        }
        if (popupObj.containsKey('show')) {
          final b = parseBool(popupObj['show']);
          if (b != null) return b;
        }
        return popupObj.isNotEmpty;
      }
      return defaultValue;
    }

    return PlatformSettingsModel(
      isHeadlineActive: parseBool(
            json['show_announcement'] ??
            json['isHeadlineActive'] ??
            json['headlineActive'] ??
            json['showHeadline'],
          ) ?? true,
      headlineMessage: (headline != null && headline.toString().trim().isNotEmpty)
          ? headline.toString().trim()
          : 'Welcome to YEP!',
      scrollDurationSeconds: parseInt(
            json['announcement_speed'] ??
            json['scrollDurationSeconds'] ??
            json['scrollDuration'],
          ) ?? 30,
      newArrivalsDurationDays: parseInt(json['newArrivalsDurationDays'] ?? json['newArrivalsDays']) ?? 30,
      isMainElementActive: parsePopupState(
        mainSale,
        json['isMainElementActive'] ?? json['show_main_sale'] ?? json['main_sale_active'],
        true,
      ),
      isSpotlightActive: parsePopupState(
        singleProd,
        json['isSpotlightActive'] ?? json['show_single_product'] ?? json['spotlight_active'],
        false,
      ),
      isOfferPersistenceActive: parsePopupState(
        discount,
        json['isOfferPersistenceActive'] ?? json['show_discount'] ?? json['discount_active'],
        false,
      ),
      mainElementTitle: mainSale?['title']?.toString() ??
          json['mainElementTitle']?.toString() ??
          json['saleTitle']?.toString() ??
          'FLASH SALE',
      mainElementOfferTag: mainSale?['subtitle']?.toString() ??
          mainSale?['offerTag']?.toString() ??
          json['mainElementOfferTag']?.toString() ??
          json['saleSubtitle']?.toString() ??
          'UP TO 50% OFF',
      mainElementCtaText: mainSale?['ctaText']?.toString() ??
          json['mainElementCtaText']?.toString() ??
          json['saleCta']?.toString() ??
          'SHOP NOW',
      spotlightImageUrl: singleProd?['imageUrl']?.toString() ??
          json['spotlightImageUrl']?.toString() ??
          json['spotlightImage']?.toString() ??
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600',
      spotlightTitle: singleProd?['title']?.toString() ??
          json['spotlightTitle']?.toString() ??
          json['spotlightHeader']?.toString() ??
          'Featured Collection',
      spotlightSubtitle: singleProd?['subtitle']?.toString() ??
          json['spotlightSubtitle']?.toString() ??
          'Exclusive Handpicked Deals',
      spotlightDescription: singleProd?['description']?.toString() ??
          json['spotlightDescription']?.toString() ??
          json['spotlightCopy']?.toString() ??
          'Discover premium curated collections',
      spotlightCtaText: singleProd?['ctaText']?.toString() ??
          json['spotlightCtaText']?.toString() ??
          json['spotlightCta']?.toString() ??
          'Explore Now',
      offerTitle: discount?['title']?.toString() ??
          json['offerTitle']?.toString() ??
          'VIP Referral Discount',
      offerDiscountBadge: discount?['badge']?.toString() ??
          json['offerDiscountBadge']?.toString() ??
          json['offerBadge']?.toString() ??
          'Save 20%',
      offerDescription: discount?['description']?.toString() ??
          json['offerDescription']?.toString() ??
          json['offerText']?.toString() ??
          'Join our referral tier today',
      referralCommissionRate: parseDouble(json['referralCommissionRate'] ?? json['commissionRate'] ?? json['referralCommission']) ?? 10.0,
      minimumPayoutThreshold: parseDouble(json['minimumPayoutThreshold'] ?? json['minimumPayout'] ?? json['minPayout']) ?? 100.0,
      escrowHoldDays: parseInt(json['escrowHoldDays'] ?? json['escrowDays'] ?? json['holdDays']) ?? 7,
      emailOnRegistration: parseBool(json['emailOnRegistration'] ?? json['emailNotifications']) ?? true,
      pushOnPayout: parseBool(json['pushOnPayout'] ?? json['payoutNotifications']) ?? true,
      dailyAdminDigest: parseBool(json['dailyAdminDigest'] ?? json['adminDigest']) ?? false,
      enforce2FA: parseBool(json['enforce2FA'] ?? json['twoFactorAuth']) ?? false,
      sessionTimeoutMinutes: parseInt(json['sessionTimeoutMinutes'] ?? json['sessionTimeout']) ?? 60,

      // Referral system fields
      activeSystem: activeSystemVal.toUpperCase() == 'DIRECT' ? 'DIRECT' : 'LEVEL',
      referralCodeRequired: refCodeReq,
      levelThresholds: lvlThresholds,
      levelNames: lvlNames,

      // Delivery fields
      deliveryEnabled: parseBool(json['deliveryEnabled'] ?? json['enabled']) ?? false,
      deliveryThreshold: parseDouble(json['deliveryThreshold'] ?? json['threshold']) ?? 1000.0,
      deliveryCharge: parseDouble(json['deliveryCharge'] ?? json['charge']) ?? 0.0,

      // Public / Generic fields
      orderSoundEnabled: parseBool(json['order_sound_enabled'] ?? json['orderSoundEnabled']) ?? true,
      domainBadges: () {
        final raw = json['domain_badges'] ?? json['domainBadges'];
        if (raw is String && raw.trim().startsWith('{')) {
          try {
            return jsonDecode(raw);
          } catch (_) {}
        }
        return raw;
      }(),
      popupMainSale: mainSale,
      popupSingleProduct: singleProd,
      popupDiscount: discount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isHeadlineActive': isHeadlineActive,
      'headlineMessage': headlineMessage,
      'scrollDurationSeconds': scrollDurationSeconds,
      'newArrivalsDurationDays': newArrivalsDurationDays,
      'isMainElementActive': isMainElementActive,
      'isSpotlightActive': isSpotlightActive,
      'isOfferPersistenceActive': isOfferPersistenceActive,
      'mainElementTitle': mainElementTitle,
      'mainElementOfferTag': mainElementOfferTag,
      'mainElementCtaText': mainElementCtaText,
      'spotlightImageUrl': spotlightImageUrl,
      'spotlightTitle': spotlightTitle,
      'spotlightSubtitle': spotlightSubtitle,
      'spotlightDescription': spotlightDescription,
      'spotlightCtaText': spotlightCtaText,
      'offerTitle': offerTitle,
      'offerDiscountBadge': offerDiscountBadge,
      'offerDescription': offerDescription,
      'referralCommissionRate': referralCommissionRate,
      'minimumPayoutThreshold': minimumPayoutThreshold,
      'escrowHoldDays': escrowHoldDays,
      'emailOnRegistration': emailOnRegistration,
      'pushOnPayout': pushOnPayout,
      'dailyAdminDigest': dailyAdminDigest,
      'enforce2FA': enforce2FA,
      'sessionTimeoutMinutes': sessionTimeoutMinutes,

      // Referral system
      'activeSystem': activeSystem,
      'referralCodeRequired': referralCodeRequired,
      'levelThresholds': levelThresholds,
      'levelNames': levelNames,

      // Delivery
      'deliveryEnabled': deliveryEnabled,
      'deliveryThreshold': deliveryThreshold,
      'deliveryCharge': deliveryCharge,

      // Public & generic keys
      'show_announcement': isHeadlineActive,
      'dashboard_announcement': headlineMessage,
      'announcement_speed': scrollDurationSeconds,
      'order_sound_enabled': orderSoundEnabled,
      'domain_badges': domainBadges,
      'popup_main_sale': isMainElementActive
          ? {
              'isActive': true,
              'enabled': true,
              'show': true,
              'title': mainElementTitle,
              'subtitle': mainElementOfferTag,
              'ctaText': mainElementCtaText,
            }
          : null,
      'popup_single_product': isSpotlightActive
          ? {
              'isActive': true,
              'enabled': true,
              'show': true,
              'imageUrl': spotlightImageUrl,
              'title': spotlightTitle,
              'subtitle': spotlightSubtitle,
              'description': spotlightDescription,
              'ctaText': spotlightCtaText,
            }
          : null,
      'popup_discount': isOfferPersistenceActive
          ? {
              'isActive': true,
              'enabled': true,
              'show': true,
              'title': offerTitle,
              'badge': offerDiscountBadge,
              'description': offerDescription,
            }
          : null,
    };
  }

  PlatformSettingsModel copyWith({
    bool? isHeadlineActive,
    String? headlineMessage,
    int? scrollDurationSeconds,
    int? newArrivalsDurationDays,
    bool? isMainElementActive,
    bool? isSpotlightActive,
    bool? isOfferPersistenceActive,
    String? mainElementTitle,
    String? mainElementOfferTag,
    String? mainElementCtaText,
    String? spotlightImageUrl,
    String? spotlightTitle,
    String? spotlightSubtitle,
    String? spotlightDescription,
    String? spotlightCtaText,
    String? offerTitle,
    String? offerDiscountBadge,
    String? offerDescription,
    double? referralCommissionRate,
    double? minimumPayoutThreshold,
    int? escrowHoldDays,
    bool? emailOnRegistration,
    bool? pushOnPayout,
    bool? dailyAdminDigest,
    bool? enforce2FA,
    int? sessionTimeoutMinutes,
    String? activeSystem,
    bool? referralCodeRequired,
    Map<String, dynamic>? levelThresholds,
    Map<String, dynamic>? levelNames,
    bool? deliveryEnabled,
    double? deliveryThreshold,
    double? deliveryCharge,
    bool? orderSoundEnabled,
    dynamic domainBadges,
    Map<String, dynamic>? popupMainSale,
    Map<String, dynamic>? popupSingleProduct,
    Map<String, dynamic>? popupDiscount,
  }) {
    return PlatformSettingsModel(
      isHeadlineActive: isHeadlineActive ?? this.isHeadlineActive,
      headlineMessage: headlineMessage ?? this.headlineMessage,
      scrollDurationSeconds: scrollDurationSeconds ?? this.scrollDurationSeconds,
      newArrivalsDurationDays: newArrivalsDurationDays ?? this.newArrivalsDurationDays,
      isMainElementActive: isMainElementActive ?? this.isMainElementActive,
      isSpotlightActive: isSpotlightActive ?? this.isSpotlightActive,
      isOfferPersistenceActive: isOfferPersistenceActive ?? this.isOfferPersistenceActive,
      mainElementTitle: mainElementTitle ?? this.mainElementTitle,
      mainElementOfferTag: mainElementOfferTag ?? this.mainElementOfferTag,
      mainElementCtaText: mainElementCtaText ?? this.mainElementCtaText,
      spotlightImageUrl: spotlightImageUrl ?? this.spotlightImageUrl,
      spotlightTitle: spotlightTitle ?? this.spotlightTitle,
      spotlightSubtitle: spotlightSubtitle ?? this.spotlightSubtitle,
      spotlightDescription: spotlightDescription ?? this.spotlightDescription,
      spotlightCtaText: spotlightCtaText ?? this.spotlightCtaText,
      offerTitle: offerTitle ?? this.offerTitle,
      offerDiscountBadge: offerDiscountBadge ?? this.offerDiscountBadge,
      offerDescription: offerDescription ?? this.offerDescription,
      referralCommissionRate: referralCommissionRate ?? this.referralCommissionRate,
      minimumPayoutThreshold: minimumPayoutThreshold ?? this.minimumPayoutThreshold,
      escrowHoldDays: escrowHoldDays ?? this.escrowHoldDays,
      emailOnRegistration: emailOnRegistration ?? this.emailOnRegistration,
      pushOnPayout: pushOnPayout ?? this.pushOnPayout,
      dailyAdminDigest: dailyAdminDigest ?? this.dailyAdminDigest,
      enforce2FA: enforce2FA ?? this.enforce2FA,
      sessionTimeoutMinutes: sessionTimeoutMinutes ?? this.sessionTimeoutMinutes,
      activeSystem: activeSystem ?? this.activeSystem,
      referralCodeRequired: referralCodeRequired ?? this.referralCodeRequired,
      levelThresholds: levelThresholds ?? this.levelThresholds,
      levelNames: levelNames ?? this.levelNames,
      deliveryEnabled: deliveryEnabled ?? this.deliveryEnabled,
      deliveryThreshold: deliveryThreshold ?? this.deliveryThreshold,
      deliveryCharge: deliveryCharge ?? this.deliveryCharge,
      orderSoundEnabled: orderSoundEnabled ?? this.orderSoundEnabled,
      domainBadges: domainBadges ?? this.domainBadges,
      popupMainSale: popupMainSale ?? this.popupMainSale,
      popupSingleProduct: popupSingleProduct ?? this.popupSingleProduct,
      popupDiscount: popupDiscount ?? this.popupDiscount,
    );
  }
}
