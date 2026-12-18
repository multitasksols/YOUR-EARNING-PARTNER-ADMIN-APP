import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:yep_admin/YepAdmin/settings/models/platform_settings_model.dart';
import 'package:yep_admin/providers/settings_provider.dart';

class MarketingPopupsSection extends StatelessWidget {
  final PlatformSettingsModel settings;
  final PlatformSettingsNotifier notifier;
  final TextEditingController saleTitleController;
  final TextEditingController saleSubtitleController;
  final TextEditingController saleDiscountController;
  final TextEditingController saleCtaController;
  final TextEditingController spotlightImageController;
  final TextEditingController spotlightHeaderController;
  final TextEditingController spotlightCtaController;
  final TextEditingController spotlightCopyController;
  final TextEditingController offerTitleController;
  final TextEditingController offerBadgeController;
  final TextEditingController offerTextController;
  final TextEditingController offerCtaController;

  const MarketingPopupsSection({
    super.key, required this.settings, required this.notifier,
    required this.saleTitleController, required this.saleSubtitleController,
    required this.saleDiscountController, required this.saleCtaController,
    required this.spotlightImageController, required this.spotlightHeaderController,
    required this.spotlightCtaController, required this.spotlightCopyController,
    required this.offerTitleController, required this.offerBadgeController,
    required this.offerTextController, required this.offerCtaController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(bottom: 20, left: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Marketing Popups', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                SizedBox(height: 4),
                Text('Configure login sequence overlays', style: TextStyle(fontSize: 13, color: CupertinoColors.systemGrey)),
              ],
            ),
          ),
          
          _buildPremiumCard(
            title: 'Main Sale Event',
            subtitle: 'Priority Sequence Start',
            gradient: const LinearGradient(colors: [Color(0xFF8A2387), Color(0xFFE94057), Color(0xFFF27121)]),
            icon: CupertinoIcons.sparkles,
            isActive: settings.isMainElementActive,
            onToggle: notifier.toggleMainElement,
            children: [
              _buildInputRow('Primary Title', saleTitleController, 'Event Subtitle', saleSubtitleController),
              const SizedBox(height: 12),
              _buildInputRow('Discount Label', saleDiscountController, 'CTA Text', saleCtaController),
            ],
          ),
          const SizedBox(height: 16),
          
          _buildPremiumCard(
            title: 'Product Spotlight',
            subtitle: 'Targeted Item Highlight',
            gradient: const LinearGradient(colors: [Color(0xFF00B4DB), Color(0xFF0083B0)]),
            icon: CupertinoIcons.star_fill,
            isActive: settings.isSpotlightActive,
            onToggle: notifier.toggleSpotlight,
            children: [
              _buildInputField('Image Source Link', spotlightImageController),
              const SizedBox(height: 12),
              _buildInputRow('Product Header', spotlightHeaderController, 'Button CTA', spotlightCtaController),
              const SizedBox(height: 12),
              _buildInputField('Marketing Copy', spotlightCopyController, maxLines: 3),
              const SizedBox(height: 16),
              // Premium Image Preview matching website
              AnimatedBuilder(
                animation: spotlightImageController,
                builder: (context, _) {
                  final imgUrl = spotlightImageController.text.trim().isNotEmpty
                      ? spotlightImageController.text.trim()
                      : 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600';

                  return Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F7),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        )
                      ],
                      image: DecorationImage(
                        image: NetworkImage(imgUrl),
                        fit: BoxFit.cover,
                      ),
                    ),
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                        ),
                        child: const Text(
                          'VISUAL ASSET',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),

          _buildPremiumCard(
            title: 'Offer Persistence',
            subtitle: 'Last Chance Retention',
            gradient: const LinearGradient(colors: [Color(0xFF373B44), Color(0xFF4286f4)]),
            icon: CupertinoIcons.tag_fill,
            isActive: settings.isOfferPersistenceActive,
            onToggle: notifier.toggleOfferPersistence,
            children: [
              _buildInputRow('Section Title', offerTitleController, 'Badge Overlay', offerBadgeController),
              const SizedBox(height: 12),
              _buildInputRow('Supporting Text', offerTextController, 'Button Text', offerCtaController),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumCard({
    required String title,
    required String subtitle,
    required Gradient gradient,
    required IconData icon,
    required bool isActive,
    required ValueChanged<bool> onToggle,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E5EA)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(child: Icon(icon, color: Colors.white, size: 18)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, letterSpacing: -0.3)),
                      Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                CupertinoSwitch(value: isActive, onChanged: onToggle, activeColor: CupertinoColors.activeBlue),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildInputRow(String label1, TextEditingController controller1, String label2, TextEditingController controller2) {
    return Row(
      children: [
        Expanded(child: _buildInputField(label1, controller1)),
        const SizedBox(width: 12),
        Expanded(child: _buildInputField(label2, controller2)),
      ],
    );
  }

  Widget _buildInputField(String label, TextEditingController controller, {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF3A3A3C))),
        const SizedBox(height: 6),
        CupertinoTextField(
          controller: controller,
          maxLines: maxLines,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          style: const TextStyle(fontSize: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE5E5EA)),
          ),
        ),
      ],
    );
  }
}
