import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yep_admin/YepAdmin/store_owners/models/store_owner_model.dart';
import 'package:yep_admin/YepAdmin/dashboard/widgets/vendor_leaderboard_card.dart';

class StoreOwnerDetailSheet extends StatelessWidget {
  final StoreOwnerModel owner;
  final VoidCallback onEdit;
  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;

  const StoreOwnerDetailSheet({
    super.key,
    required this.owner,
    required this.onEdit,
    required this.onToggleStatus,
    required this.onDelete,
  });

  static void show(
    BuildContext context, {
    required StoreOwnerModel owner,
    required VoidCallback onEdit,
    required VoidCallback onToggleStatus,
    required VoidCallback onDelete,
  }) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (context) => StoreOwnerDetailSheet(
        owner: owner,
        onEdit: onEdit,
        onToggleStatus: onToggleStatus,
        onDelete: onDelete,
      ),
    );
  }

  void _copyToClipboard(BuildContext context, String text, String label) {
    HapticFeedback.lightImpact();
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied $label: $text'),
        duration: const Duration(milliseconds: 900),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF0F172A),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isActive = owner.status == OwnerStatus.active;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 42,
                height: 5,
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            // Top Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.badge_rounded, color: Color(0xFF2563EB), size: 18),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Store Owner Profile',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                          letterSpacing: -0.2,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF64748B)),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    // Profile Hero Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF0F172A),
                            const Color(0xFF1E293B),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF0F172A).withValues(alpha: 0.25),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Avatar
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              VendorAvatarThumbnail(
                                imageUrl: owner.imageUrl,
                                name: owner.name,
                                size: 70,
                                fallbackInitials: owner.initials,
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: owner.status.color,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: const Color(0xFF0F172A), width: 2.5),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Name & Verification
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  owner.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    letterSpacing: -0.3,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (owner.isVerified) ...[
                                const SizedBox(width: 6),
                                const Icon(
                                  Icons.verified_rounded,
                                  size: 18,
                                  color: Color(0xFF60A5FA),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 4),

                          // Handle
                          Text(
                            owner.username.startsWith('@') ? owner.username : '@${owner.username}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.75),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Status pill inside hero
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                            decoration: BoxDecoration(
                              color: owner.status.color.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: owner.status.color.withValues(alpha: 0.5),
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 7,
                                  height: 7,
                                  decoration: BoxDecoration(
                                    color: owner.status.color,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  owner.status.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: owner.status.color,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Quick Action Contact Bar
                    Row(
                      children: [
                        Expanded(
                          child: _buildContactActionButton(
                            icon: Icons.phone_rounded,
                            label: 'Call Phone',
                            color: const Color(0xFF10B981),
                            onTap: () => _copyToClipboard(context, owner.phone, 'Phone number'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildContactActionButton(
                            icon: Icons.email_rounded,
                            label: 'Send Email',
                            color: const Color(0xFF2563EB),
                            onTap: () => _copyToClipboard(context, owner.email, 'Email address'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _buildContactActionButton(
                            icon: Icons.copy_rounded,
                            label: 'Copy Info',
                            color: const Color(0xFF6366F1),
                            onTap: () {
                              final summary =
                                  'Owner: ${owner.name}\nHandle: ${owner.username}\nPhone: ${owner.phone}\nEmail: ${owner.email}\nStatus: ${owner.status.label}';
                              _copyToClipboard(context, summary, 'Vendor summary');
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Status Overview 2x2 Grid
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatTile(
                            label: 'Account Status',
                            value: owner.status.label,
                            icon: Icons.shield_outlined,
                            color: owner.status.color,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatTile(
                            label: 'Vendor Portal',
                            value: 'AUTHORIZED',
                            icon: Icons.verified_user_outlined,
                            color: const Color(0xFF2563EB),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Information Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          _buildDetailRow(
                            icon: Icons.fingerprint_rounded,
                            label: 'Owner ID',
                            value: owner.id,
                            onCopy: () => _copyToClipboard(context, owner.id, 'Owner ID'),
                          ),
                          const Divider(height: 16, color: Color(0xFFE2E8F0)),
                          _buildDetailRow(
                            icon: Icons.alternate_email_rounded,
                            label: 'Store Handle',
                            value: owner.username,
                            onCopy: () => _copyToClipboard(context, owner.username, 'Username'),
                          ),
                          const Divider(height: 16, color: Color(0xFFE2E8F0)),
                          _buildDetailRow(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value: owner.email,
                            onCopy: () => _copyToClipboard(context, owner.email, 'Email'),
                          ),
                          const Divider(height: 16, color: Color(0xFFE2E8F0)),
                          _buildDetailRow(
                            icon: Icons.person_outline_rounded,
                            label: 'Owner Name',
                            value: owner.ownerName,
                            onCopy: () => _copyToClipboard(context, owner.ownerName, 'Owner Name'),
                          ),
                          const Divider(height: 16, color: Color(0xFFE2E8F0)),
                          _buildDetailRow(
                            icon: Icons.phone_outlined,
                            label: 'Phone',
                            value: owner.phone,
                            onCopy: () => _copyToClipboard(context, owner.phone, 'Phone'),
                          ),
                          if (owner.customDomain != null && owner.customDomain!.isNotEmpty) ...[
                            const Divider(height: 16, color: Color(0xFFE2E8F0)),
                            _buildDetailRow(
                              icon: Icons.language_rounded,
                              label: 'Custom Domain',
                              value: owner.customDomain!,
                              onCopy: () => _copyToClipboard(context, owner.customDomain!, 'Custom Domain'),
                            ),
                          ],
                          if (owner.customAsset != null && owner.customAsset!.isNotEmpty) ...[
                            const Divider(height: 16, color: Color(0xFFE2E8F0)),
                            _buildDetailRow(
                              icon: Icons.folder_zip_rounded,
                              label: 'Custom Asset',
                              value: owner.customAsset!,
                              onCopy: () => _copyToClipboard(context, owner.customAsset!, 'Custom Asset'),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // Social Channels Card
                    if (owner.socialLinks.hasAny) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Connected Social Channels',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                if (owner.socialLinks.hasFacebook)
                                  _buildSocialChip(Icons.facebook_rounded, 'Facebook', const Color(0xFF1877F2), const Color(0xFFEEF2FF)),
                                if (owner.socialLinks.hasInstagram)
                                  _buildSocialChip(Icons.camera_alt_rounded, 'Instagram', const Color(0xFFE4405F), const Color(0xFFFDF2F8)),
                                if (owner.socialLinks.hasWhatsapp)
                                  _buildSocialChip(Icons.chat_rounded, 'WhatsApp', const Color(0xFF25D366), const Color(0xFFECFDF5)),
                                if (owner.socialLinks.hasTiktok)
                                  _buildSocialChip(Icons.music_note_rounded, 'TikTok', const Color(0xFF0F172A), const Color(0xFFF1F5F9)),
                                if (owner.socialLinks.hasYoutube)
                                  _buildSocialChip(Icons.play_arrow_rounded, 'YouTube', const Color(0xFFEF4444), const Color(0xFFFEF2F2)),
                                if (owner.socialLinks.hasCustomDomain)
                                  _buildSocialChip(Icons.language_rounded, 'Domain', const Color(0xFF4F46E5), const Color(0xFFEEF2FF)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Bottom Action Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
              ),
              child: Row(
                children: [
                  // Edit Button
                  Expanded(
                    flex: 4,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        onEdit();
                      },
                      icon: const Icon(Icons.edit_rounded, size: 16, color: Colors.white),
                      label: const Text(
                        'Edit Profile',
                        style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Suspend / Activate Toggle
                  Expanded(
                    flex: 4,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        onToggleStatus();
                      },
                      icon: Icon(
                        isActive ? Icons.pause_circle_outline_rounded : Icons.play_circle_outline_rounded,
                        size: 16,
                        color: isActive ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
                      ),
                      label: Text(
                        isActive ? 'Suspend' : 'Activate',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: isActive ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(
                          color: isActive ? const Color(0xFFFDE68A) : const Color(0xFFA7F3D0),
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Delete Action
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onDelete();
                    },
                    tooltip: 'Delete Owner',
                    icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFEF4444)),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFFEF2F2),
                      padding: const EdgeInsets.all(12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onCopy,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF64748B)),
        const SizedBox(width: 10),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            color: Color(0xFF64748B),
            fontWeight: FontWeight.w500,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
          ),
        ),
        if (onCopy != null) ...[
          const SizedBox(width: 6),
          InkWell(
            onTap: onCopy,
            borderRadius: BorderRadius.circular(4),
            child: const Icon(Icons.copy_rounded, size: 12, color: Color(0xFF94A3B8)),
          ),
        ],
      ],
    );
  }

  Widget _buildSocialChip(IconData icon, String label, Color iconColor, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: iconColor,
            ),
          ),
        ],
      ),
    );
  }
}
