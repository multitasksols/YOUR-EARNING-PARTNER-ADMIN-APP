import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/YepAdmin/services/settings_service.dart';
import 'package:yep_admin/YepAdmin/settings/models/platform_settings_model.dart';
import 'package:yep_admin/providers/settings_provider.dart';
import 'package:yep_admin/YepAdmin/services/firebase_notification_service.dart';

class DomainBadgesList extends ConsumerStatefulWidget {
  const DomainBadgesList({super.key});

  @override
  ConsumerState<DomainBadgesList> createState() => _DomainBadgesListState();
}

class _DomainBadgesListState extends ConsumerState<DomainBadgesList> {
  late List<Map<String, dynamic>> _domains;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _domains = [
      {'name': 'NEW ARRIVALS', 'type': 'Virtual Collection', 'badge': 'TRENDING', 'color': const Color(0xFFF97316)},
      {'name': 'HEMANTTHAKRAN.COM', 'type': 'Top Level Domain', 'badge': 'SALE', 'color': const Color(0xFF6366F1)},
      {'name': 'LIME LIGHT', 'type': 'Top Level Domain', 'badge': 'TRENDING', 'color': const Color(0xFFF59E0B)},
      {'name': 'TECHGADGETS.COM', 'type': 'Sub Level Domain', 'badge': 'HOT', 'color': const Color(0xFFEF4444)},
      {'name': 'TESTING', 'type': 'Sub Level Domain', 'badge': 'NONE', 'color': CupertinoColors.systemGrey},
      {'name': 'MYSTYLE.COM', 'type': 'Top Level Domain', 'badge': 'NONE', 'color': CupertinoColors.systemGrey},
      {'name': 'WATCHES.COM', 'type': 'Top Level Domain', 'badge': 'NONE', 'color': CupertinoColors.systemGrey},
      {'name': 'NEW VENDOR', 'type': 'Sub Level Domain', 'badge': 'NONE', 'color': CupertinoColors.systemGrey},
      {'name': 'NEW TESTING', 'type': 'Sub Level Domain', 'badge': 'NONE', 'color': CupertinoColors.systemGrey},
      {'name': 'SUMMER CLOTHING', 'type': 'Top Level Domain', 'badge': 'NONE', 'color': CupertinoColors.systemGrey},
      {'name': 'DUMMY', 'type': 'Sub Level Domain', 'badge': 'NONE', 'color': CupertinoColors.systemGrey},
      {'name': 'EVERYTHING', 'type': 'Top Level Domain', 'badge': 'NONE', 'color': CupertinoColors.systemGrey},
      {'name': 'T-SHIRT', 'type': 'Top Level Domain', 'badge': 'NONE', 'color': CupertinoColors.systemGrey},
      {'name': 'JEANS', 'type': 'Sub Level Domain', 'badge': 'NONE', 'color': CupertinoColors.systemGrey},
    ];

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncWithSettings(ref.read(platformSettingsProvider));
    });
  }

  void _syncWithSettings(PlatformSettingsModel settings) {
    final rawBadges = settings.domainBadges;
    if (rawBadges == null) return;

    Map<String, dynamic>? badgeMap;
    if (rawBadges is Map) {
      badgeMap = Map<String, dynamic>.from(rawBadges);
    } else if (rawBadges is String && rawBadges.trim().startsWith('{')) {
      try {
        badgeMap = Map<String, dynamic>.from(jsonDecode(rawBadges));
      } catch (_) {}
    }

    if (badgeMap != null && badgeMap.isNotEmpty) {
      if (!mounted) return;
      setState(() {
        for (final d in _domains) {
          final domainName = d['name']?.toString() ?? '';
          final matchedKey = badgeMap!.keys.firstWhere(
            (k) => k.trim().toLowerCase() == domainName.trim().toLowerCase(),
            orElse: () => '',
          );
          if (matchedKey.isNotEmpty) {
            final b = badgeMap[matchedKey]?.toString().toUpperCase() ?? 'NONE';
            d['badge'] = b;
            d['color'] = _colorForBadge(b);
          }
        }
      });
    }
  }

  Color _colorForBadge(String badge) {
    if (badge == 'HOT') return const Color(0xFFEF4444);
    if (badge == 'NEW') return const Color(0xFF10B981);
    if (badge == 'SALE') return const Color(0xFF6366F1);
    if (badge == 'TRENDING') return const Color(0xFFF97316);
    return CupertinoColors.systemGrey;
  }

    Map<String, String> _buildBadgeMap() {
    final Map<String, String> badgeMap = {};
    for (final d in _domains) {
      final name = d['name'] as String;
      final badge = d['badge'] as String;
      badgeMap[name] = badge;
      badgeMap[name.toLowerCase()] = badge;
      final titleCase = name.split(' ').map((w) {
        if (w.isEmpty) return w;
        return w[0].toUpperCase() + w.substring(1).toLowerCase();
      }).join(' ');
      badgeMap[titleCase] = badge;
    }
    return badgeMap;
  }

  Future<void> _setBadge(int index, String badge) async {
    HapticFeedback.lightImpact();
    setState(() {
      _domains[index]['badge'] = badge;
      _domains[index]['color'] = _colorForBadge(badge);
    });

    final badgeMap = _buildBadgeMap();

    // Immediately update provider so other consumers and savers see it
    ref.read(platformSettingsProvider.notifier).updateDomainBadges(badgeMap);

    // Auto-update server in background so website receives it right away
    await SettingsService.updateGenericSetting(
      key: 'domain_badges',
      value: badgeMap,
      description: 'Domain badges mapping',
    );
  }

  Future<void> _saveDomainBadges() async {
    if (_isSaving) return;
    HapticFeedback.heavyImpact();
    setState(() => _isSaving = true);

    final badgeMap = _buildBadgeMap();

    final success = await ref.read(platformSettingsProvider.notifier).saveDomainBadgesOnly(badgeMap);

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
            Icon(success ? Icons.check_circle_rounded : Icons.error_outline_rounded, color: Colors.white, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                success ? 'Domain badges synced to website successfully' : 'Failed to update domain badges',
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
    ref.listen<PlatformSettingsModel>(platformSettingsProvider, (prev, next) {
      if (prev?.domainBadges != next.domainBadges) {
        _syncWithSettings(next);
      }
    });

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF8E2DE2), Color(0xFF4A00E0)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: const Color(0xFF4A00E0).withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                  child: const Center(child: Icon(CupertinoIcons.globe, color: Colors.white, size: 22)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('DOMAIN BADGES', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: -0.4)),
                      const SizedBox(height: 2),
                      Text('ASSIGN CUSTOM LABELS (HOT, NEW, SALE, TRENDING) TO YOUR STORE DOMAINS',
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _domains.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 20, endIndent: 20, color: Color(0xFFF2F2F7)),
            itemBuilder: (context, index) {
              final d = _domains[index];
              final badgeText = d['badge'] as String;
              final isNone = badgeText == 'NONE';
              final badgeColor = d['color'] as Color;

              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF2F2F7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(CupertinoIcons.building_2_fill, size: 14, color: Color(0xFF64748B)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d['name'] as String, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: -0.2)),
                              Text(d['type'] as String, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    // Current Badge Row
                    Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isNone ? CupertinoColors.systemGrey4 : badgeColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text('BADGE TEXT', style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.bold)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              badgeText,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isNone ? Colors.grey.shade600 : const Color(0xFF0F172A),
                              ),
                            ),
                          ),
                          // Dark Pill matching website
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badgeText,
                              style: TextStyle(
                                color: isNone ? const Color(0xFF94A3B8) : badgeColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Selector Chips
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildChip('HOT', isSelected: badgeText == 'HOT', color: const Color(0xFFEF4444), onTap: () => _setBadge(index, 'HOT')),
                          _buildChip('NEW', isSelected: badgeText == 'NEW', color: const Color(0xFF10B981), onTap: () => _setBadge(index, 'NEW')),
                          _buildChip('SALE', isSelected: badgeText == 'SALE', color: const Color(0xFF6366F1), onTap: () => _setBadge(index, 'SALE')),
                          _buildChip('TRENDING', isSelected: badgeText == 'TRENDING', color: const Color(0xFFF97316), onTap: () => _setBadge(index, 'TRENDING')),
                          _buildChip('CLEAR', isSelected: false, isClear: true, onTap: () => _setBadge(index, 'NONE')),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: CupertinoButton(
                color: const Color(0xFF4A00E0),
                borderRadius: BorderRadius.circular(12),
                onPressed: _isSaving ? null : _saveDomainBadges,
                child: _isSaving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : const Text('Save Domain Badges', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.4)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, {required bool isSelected, Color? color, bool isClear = false, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? color : (isClear ? const Color(0xFFF1F5F9) : Colors.white),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? Colors.transparent : (isClear ? const Color(0xFFE2E8F0) : const Color(0xFFCBD5E1)),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
              color: isSelected ? Colors.white : (isClear ? const Color(0xFF64748B) : const Color(0xFF334155)),
            ),
          ),
        ),
      ),
    );
  }
}

class NotificationsSettingsCard extends ConsumerStatefulWidget {
  const NotificationsSettingsCard({super.key});

  @override
  ConsumerState<NotificationsSettingsCard> createState() => _NotificationsSettingsCardState();
}

class _NotificationsSettingsCardState extends ConsumerState<NotificationsSettingsCard> {
  bool _isSaving = false;

  Future<void> _saveNotifications() async {
    if (_isSaving) return;
    HapticFeedback.heavyImpact();
    setState(() => _isSaving = true);

    final notifier = ref.read(platformSettingsProvider.notifier);
    final success = await notifier.saveOrderSoundOnly();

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
            Icon(success ? Icons.check_circle_rounded : Icons.error_outline_rounded, color: Colors.white, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                success ? 'Notification preferences saved successfully' : 'Failed to save notifications',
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

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header matching Screenshot 2
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE4E6),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(CupertinoIcons.speaker_2_fill, color: Color(0xFFF43F5E), size: 20),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SYSTEM NOTIFICATIONS',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: -0.4),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'MANAGE AUDIO ALERTS AND GLOBAL TRIGGERS',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF2F2F7)),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Order Signal Alarm Card
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Icon(CupertinoIcons.volume_up, color: Color(0xFF64748B), size: 22),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'ORDER SIGNAL ALARM',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'REAL-TIME ACOUSTIC TRIGGER',
                              style: TextStyle(fontSize: 11, color: Color(0xFFEF4444), fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      CupertinoSwitch(
                        value: settings.orderSoundEnabled,
                        activeColor: const Color(0xFF2563EB),
                        onChanged: (v) async {
                          HapticFeedback.selectionClick();
                          notifier.updateOrderSound(v);
                          await notifier.saveOrderSoundOnly();
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Global Lock Card
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFEE2E2)),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        child: const Icon(CupertinoIcons.info_circle, color: Color(0xFFEF4444), size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'GLOBAL LOCK',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF0F172A), letterSpacing: 0.3),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'DISABLING MUTATES THE ORDERS INTERFACE AUDIO STATE FOR ALL CONCURRENT ADMIN SESSIONS.',
                              style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w600, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Security Override Dark Navy Card
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        child: const Icon(CupertinoIcons.shield, color: Color(0xFF94A3B8), size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'SECURITY OVERRIDE',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 0.3),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'STANDARD BROWSER AUTO-PLAY POLICIES APPLY. INTERACTION REQUIRED TO ENABLE AUDIO OUTPUT.',
                              style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8), fontWeight: FontWeight.w500, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF2F2F7)),

          // Firebase Testing Token Quick Action
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.key_rounded, color: Color(0xFF2563EB), size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Firebase Test Token',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Copy device token & log to console for Firebase Console testing',
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    HapticFeedback.lightImpact();
                    final token = await FirebaseNotificationService.getToken();
                    if (token != null && context.mounted) {
                      Clipboard.setData(ClipboardData(text: token));
                      await FirebaseNotificationService.printToken();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: const Color(0xFF0F172A),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          margin: const EdgeInsets.all(16),
                          content: const Text(
                            'FCM Token copied & logged to console!',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text(
                    'Copy Token',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: CupertinoButton(
                color: const Color(0xFF2563EB),
                borderRadius: BorderRadius.circular(12),
                onPressed: _isSaving ? null : _saveNotifications,
                child: _isSaving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : const Text('Save Notification Preferences', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.4)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RewardArchitectureCard extends ConsumerStatefulWidget {
  const RewardArchitectureCard({super.key});

  @override
  ConsumerState<RewardArchitectureCard> createState() => _RewardArchitectureCardState();
}

class _RewardArchitectureCardState extends ConsumerState<RewardArchitectureCard> {
  int _modelIndex = 0; // 0: DIRECT, 1: LEVEL
  bool _mandatory = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(platformSettingsProvider);
    _modelIndex = settings.activeSystem.toUpperCase() == 'LEVEL' ? 1 : 0;
    _mandatory = settings.referralCodeRequired;
  }

  Future<void> _saveReferralSettings() async {
    if (_isSaving) return;
    HapticFeedback.heavyImpact();
    setState(() => _isSaving = true);

    final notifier = ref.read(platformSettingsProvider.notifier);
    notifier.updateReferralSystem(
      activeSystem: _modelIndex == 0 ? 'DIRECT' : 'LEVEL',
      referralCodeRequired: _mandatory,
    );

    final success = await notifier.saveReferralSettingsOnly();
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
                success ? 'Referral architecture saved successfully' : 'Failed to update referral architecture',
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
    ref.listen<PlatformSettingsModel>(platformSettingsProvider, (prev, next) {
      if (prev == null || prev != next) {
        final newModelIdx = next.activeSystem.toUpperCase() == 'LEVEL' ? 1 : 0;
        if (_modelIndex != newModelIdx) {
          setState(() => _modelIndex = newModelIdx);
        }
        if (_mandatory != next.referralCodeRequired) {
          setState(() => _mandatory = next.referralCodeRequired);
        }
      }
    });

    final isDirect = _modelIndex == 0;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header matching Screenshot 1
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF2FF),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Text('%', style: TextStyle(color: Color(0xFF4F46E5), fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'REWARD ARCHITECTURE',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: -0.4),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'MANAGE COMMISSION TIERS AND LEVEL PROGRESSION',
                        style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF2F2F7)),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Active Commission Model Card matching Screenshot 1
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'ACTIVE COMMISSION MODEL',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1E293B), letterSpacing: -0.2),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isDirect
                                  ? 'DIRECT: SINGLE-TIER FLAT REWARDS FOR ALL REFERRERS.'
                                  : 'LEVEL-BASED: PROGRESSIVE TIERS BASED ON REFERRAL COUNT.',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF6366F1), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Segmented toggle matching Screenshot 1
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        padding: const EdgeInsets.all(3),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _modelIndex = 0);
                                ref.read(platformSettingsProvider.notifier).updateReferralSystem(activeSystem: 'DIRECT');
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isDirect ? const Color(0xFF4338CA) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: isDirect
                                      ? [BoxShadow(color: const Color(0xFF4338CA).withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 2))]
                                      : null,
                                ),
                                child: Text(
                                  'DIRECT',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                    color: isDirect ? Colors.white : const Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _modelIndex = 1);
                                ref.read(platformSettingsProvider.notifier).updateReferralSystem(activeSystem: 'LEVEL');
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: !isDirect ? const Color(0xFF4338CA) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  boxShadow: !isDirect
                                      ? [BoxShadow(color: const Color(0xFF4338CA).withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 2))]
                                      : null,
                                ),
                                child: Text(
                                  'LEVEL-BASED',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                    color: !isDirect ? Colors.white : const Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Mandatory Referrals Card matching Screenshot 1
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF97316),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFF97316).withValues(alpha: 0.35),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(CupertinoIcons.shield_fill, color: Colors.white, size: 22),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'MANDATORY REFERRALS',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: -0.2),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'MAKE REFERRAL CODE FIELD REQUIRED ON SIGNUP',
                              style: TextStyle(fontSize: 11, color: Color(0xFFF97316), fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                      CupertinoSwitch(
                        value: _mandatory,
                        activeColor: const Color(0xFFF97316),
                        onChanged: (v) {
                          HapticFeedback.selectionClick();
                          setState(() => _mandatory = v);
                          ref.read(platformSettingsProvider.notifier).updateReferralSystem(referralCodeRequired: v);
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Deployment Directive Card matching Screenshot 1
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        child: const Icon(CupertinoIcons.info_circle, color: Color(0xFFD97706), size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'DEPLOYMENT DIRECTIVE',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFFD97706), letterSpacing: 0.3),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'LEVEL-BASED REWARDS PROPAGATE FROM PRODUCT-SPECIFIC CONFIGURATIONS. ENSURE METADATA ALIGNMENT BEFORE SHIFTING MODELS.',
                              style: TextStyle(fontSize: 11, color: Color(0xFFB45309), fontWeight: FontWeight.w600, height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF2F2F7)),

          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: CupertinoButton(
                color: const Color(0xFF4338CA),
                borderRadius: BorderRadius.circular(12),
                onPressed: _isSaving ? null : _saveReferralSettings,
                child: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                      )
                    : const Text(
                        'Save Referral Architecture',
                        style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.4),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}


class DeliverySettingsCard extends ConsumerStatefulWidget {
  const DeliverySettingsCard({super.key});

  @override
  ConsumerState<DeliverySettingsCard> createState() => _DeliverySettingsCardState();
}

class _DeliverySettingsCardState extends ConsumerState<DeliverySettingsCard> {
  bool _enabled = false;
  late TextEditingController _thresholdController;
  late TextEditingController _chargeController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(platformSettingsProvider);
    _enabled = settings.deliveryEnabled;
    _thresholdController = TextEditingController(text: settings.deliveryThreshold.toStringAsFixed(0));
    _chargeController = TextEditingController(text: settings.deliveryCharge.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _thresholdController.dispose();
    _chargeController.dispose();
    super.dispose();
  }

  Future<void> _saveDeliverySettings() async {
    if (_isSaving) return;
    HapticFeedback.heavyImpact();
    setState(() => _isSaving = true);

    final threshold = double.tryParse(_thresholdController.text) ?? 1000.0;
    final charge = double.tryParse(_chargeController.text) ?? 0.0;

    final notifier = ref.read(platformSettingsProvider.notifier);
    notifier.updateDelivery(
      enabled: _enabled,
      threshold: threshold,
      charge: charge,
    );

    final success = await notifier.saveDeliverySettingsOnly();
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
                    ? 'Delivery settings saved successfully'
                    : 'Failed to update delivery settings',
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
    ref.listen<PlatformSettingsModel>(platformSettingsProvider, (prev, next) {
      if (prev == null || prev != next) {
        if (_enabled != next.deliveryEnabled) {
          setState(() => _enabled = next.deliveryEnabled);
        }
        if (_thresholdController.text != next.deliveryThreshold.toStringAsFixed(0)) {
          _thresholdController.text = next.deliveryThreshold.toStringAsFixed(0);
        }
        if (_chargeController.text != next.deliveryCharge.toStringAsFixed(0)) {
          _chargeController.text = next.deliveryCharge.toStringAsFixed(0);
        }
      }
    });

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF0D9488), Color(0xFF10B981)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: const Color(0xFF10B981).withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                  child: const Center(child: Icon(CupertinoIcons.cube_box_fill, color: Colors.white, size: 20)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('DELIVERY SETTINGS', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: -0.4)),
                      const SizedBox(height: 2),
                      Text('CONFIGURE SHIPPING CHARGES AND FREE DELIVERY THRESHOLD',
                          style: TextStyle(fontSize: 11, color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                CupertinoSwitch(
                  value: _enabled,
                  onChanged: (v) {
                    setState(() => _enabled = v);
                    ref.read(platformSettingsProvider.notifier).updateDelivery(enabled: v);
                  },
                  activeColor: const Color(0xFF10B981),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Free Delivery Threshold
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Free Delivery Threshold', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          SizedBox(height: 2),
                          Text('Orders above this amount get free delivery', style: TextStyle(fontSize: 12, color: CupertinoColors.systemGrey)),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: CupertinoTextField(
                        controller: _thresholdController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        prefix: const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Text('PKR ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: CupertinoColors.systemGrey)),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F2F7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        onChanged: (v) {
                          final val = double.tryParse(v);
                          if (val != null) {
                            ref.read(platformSettingsProvider.notifier).updateDelivery(threshold: val);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Standard Delivery Charge
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Standard Delivery Charge', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          SizedBox(height: 2),
                          Text('Default fee charged per order', style: TextStyle(fontSize: 12, color: CupertinoColors.systemGrey)),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      child: CupertinoTextField(
                        controller: _chargeController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        prefix: const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Text('PKR ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: CupertinoColors.systemGrey)),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F2F7),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        onChanged: (v) {
                          final val = double.tryParse(v);
                          if (val != null) {
                            ref.read(platformSettingsProvider.notifier).updateDelivery(charge: val);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Color(0xFFF2F2F7)),

          Padding(
            padding: const EdgeInsets.all(16),
            child: CupertinoButton(
              color: const Color(0xFF0D9488),
              borderRadius: BorderRadius.circular(12),
              onPressed: _isSaving ? null : _saveDeliverySettings,
              child: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : const Text(
                      'Save Delivery Settings',
                      style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.4),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
