import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yep_admin/YepAdmin/store_owners/models/store_owner_model.dart';

class StoreOwnerCard extends StatelessWidget {
  final StoreOwnerModel owner;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleStatus;
  final VoidCallback? onToggleBlock;

  const StoreOwnerCard({
    super.key,
    required this.owner,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
    this.onToggleBlock,
  });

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
    final isSuspended = owner.status == OwnerStatus.suspended;
    final isBlocked = owner.status == OwnerStatus.blocked;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. BRAND & IDENTITY ROW
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Store Logo / Circle Avatar
                    _buildAvatar(),
                    const SizedBox(width: 12),

                    // Store Name + Handle & Verified Owner Name
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  owner.storeName,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0F172A),
                                    letterSpacing: -0.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (owner.slug.isNotEmpty) ...[
                                const SizedBox(width: 4),
                                Text(
                                  '(${owner.username.toUpperCase()})',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                size: 13,
                                color: Color(0xFF3B82F6),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  owner.ownerName.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF64748B),
                                    letterSpacing: 0.2,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Platform Status Pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: owner.status == OwnerStatus.active
                            ? const Color(0xFFECFDF5)
                            : owner.status.bgColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: owner.status == OwnerStatus.active
                              ? const Color(0xFFA7F3D0)
                              : owner.status.color.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        owner.status.label,
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: owner.status == OwnerStatus.active
                              ? const Color(0xFF10B981)
                              : owner.status.color,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 10),

                // 2. CONTACT INFO & ASSET CHIPS
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Email
                          InkWell(
                            onTap: () => _copyToClipboard(context, owner.email, 'Email'),
                            borderRadius: BorderRadius.circular(4),
                            child: Row(
                              children: [
                                const Icon(Icons.mail_outline_rounded, size: 13, color: Color(0xFF94A3B8)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    owner.email,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: Color(0xFF334155),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 3),
                          // Phone
                          InkWell(
                            onTap: () => _copyToClipboard(context, owner.phone, 'Phone'),
                            borderRadius: BorderRadius.circular(4),
                            child: Row(
                              children: [
                                const Icon(Icons.phone_outlined, size: 13, color: Color(0xFF94A3B8)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    owner.phone.isEmpty ? 'N/A' : owner.phone,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF94A3B8),
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Badges for Custom Domain / Asset
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (owner.socialLinks.hasCustomDomain) ...[
                          _buildBadge(
                            icon: Icons.language_rounded,
                            label: 'DOMAIN',
                            bgColor: const Color(0xFFEEF2FF),
                            color: const Color(0xFF4F46E5),
                          ),
                          const SizedBox(width: 5),
                        ],
                        if (owner.customAsset != null && owner.customAsset!.isNotEmpty)
                          _buildBadge(
                            icon: Icons.folder_zip_rounded,
                            label: owner.customAsset!.toUpperCase(),
                            bgColor: const Color(0xFFF1F5F9),
                            color: const Color(0xFF475569),
                          ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // 3. SOCIAL CHANNELS ROW (Matching website columns)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSocialIcon(
                        icon: Icons.facebook_rounded,
                        value: owner.socialLinks.facebook,
                        bgColor: const Color(0xFFEEF2FF),
                        iconColor: const Color(0xFF1877F2),
                        tooltip: 'Facebook',
                      ),
                      _buildSocialIcon(
                        icon: Icons.camera_alt_rounded,
                        value: owner.socialLinks.instagram,
                        bgColor: const Color(0xFFFDF2F8),
                        iconColor: const Color(0xFFE4405F),
                        tooltip: 'Instagram',
                      ),
                      _buildSocialIcon(
                        icon: Icons.chat_rounded,
                        value: owner.socialLinks.whatsapp,
                        bgColor: const Color(0xFFECFDF5),
                        iconColor: const Color(0xFF25D366),
                        tooltip: 'WhatsApp',
                      ),
                      _buildSocialIcon(
                        icon: Icons.music_note_rounded,
                        value: owner.socialLinks.tiktok,
                        bgColor: const Color(0xFFF1F5F9),
                        iconColor: const Color(0xFF0F172A),
                        tooltip: 'TikTok',
                      ),
                      _buildSocialIcon(
                        icon: Icons.play_arrow_rounded,
                        value: owner.socialLinks.youtube,
                        bgColor: const Color(0xFFFEF2F2),
                        iconColor: const Color(0xFFEF4444),
                        tooltip: 'YouTube',
                      ),
                      _buildSocialIcon(
                        icon: Icons.public_rounded,
                        value: owner.socialLinks.customDomain,
                        bgColor: const Color(0xFFFAF5FF),
                        iconColor: const Color(0xFF8B5CF6),
                        tooltip: 'Custom Domain',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 8),

                // 4. OPERATIONS ROW
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Vendor Actions',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF94A3B8),
                        letterSpacing: 0.3,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Edit
                        _buildActionButton(
                          icon: Icons.edit_outlined,
                          color: const Color(0xFF2563EB),
                          tooltip: 'Edit Store Owner',
                          onTap: onEdit,
                        ),
                        const SizedBox(width: 6),

                        // Suspend / Toggle
                        _buildActionButton(
                          icon: isSuspended ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: const Color(0xFFF59E0B),
                          tooltip: isSuspended ? 'Activate Store' : 'Suspend Store',
                          onTap: onToggleStatus,
                        ),
                        const SizedBox(width: 6),

                        // Block
                        _buildActionButton(
                          icon: isBlocked ? Icons.check_circle_outline_rounded : Icons.block_rounded,
                          color: const Color(0xFFEF4444),
                          tooltip: isBlocked ? 'Unblock Vendor' : 'Block Vendor',
                          onTap: () {
                            if (onToggleBlock != null) {
                              onToggleBlock!();
                            }
                          },
                        ),
                        const SizedBox(width: 6),

                        // Delete
                        _buildActionButton(
                          icon: Icons.delete_outline_rounded,
                          color: const Color(0xFF94A3B8),
                          tooltip: 'Delete Store',
                          onTap: () => _confirmDelete(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    if (owner.imageUrl != null && owner.imageUrl!.startsWith('http')) {
      return Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: Image.network(
            owner.imageUrl!,
            width: 44,
            height: 44,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) => _buildInitialsAvatar(),
          ),
        ),
      );
    }
    return _buildInitialsAvatar();
  }

  Widget _buildInitialsAvatar() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Center(
        child: Text(
          owner.initials,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Color(0xFF475569),
          ),
        ),
      ),
    );
  }

  Widget _buildBadge({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10.5, color: color),
          const SizedBox(width: 3.5),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialIcon({
    required IconData icon,
    required String? value,
    required Color bgColor,
    required Color iconColor,
    required String tooltip,
  }) {
    final hasValue = value != null && value.isNotEmpty && value != '-' && value != 'N/A';
    if (!hasValue) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4),
        child: Text(
          '—',
          style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 13, fontWeight: FontWeight.bold),
        ),
      );
    }

    return Tooltip(
      message: '$tooltip: $value',
      child: Container(
        padding: const EdgeInsets.all(5.5),
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 13, color: iconColor),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    HapticFeedback.heavyImpact();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: const [
            Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 24),
            SizedBox(width: 8),
            Text('Delete Store Owner', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          ],
        ),
        content: Text(
          'Are you sure you want to remove ${owner.name}? This will revoke vendor portal access.',
          style: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              onDelete();
            },
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onTap();
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }
}
