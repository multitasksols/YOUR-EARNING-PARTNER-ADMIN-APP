import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/blog_model.dart';

class BlogCard extends StatelessWidget {
  final BlogModel blog;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleStatus;

  const BlogCard({
    super.key,
    required this.blog,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
  });

  @override
  Widget build(BuildContext context) {
    final isPublished = blog.status == BlogStatus.published;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildIconBadge(),
                    const SizedBox(width: 12),
                    Expanded(child: _buildTitleAndExcerpt()),
                    _buildStatusBadge(),
                  ],
                ),
                const SizedBox(height: 10),
                Divider(height: 1, color: Colors.grey.shade100),
                const SizedBox(height: 10),
                _buildAuthorRow(),
                const SizedBox(height: 10),
                _buildBottomRow(context, isPublished),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconBadge() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: blog.iconColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        blog.icon,
        color: blog.iconColor,
        size: 22,
      ),
    );
  }

  Widget _buildTitleAndExcerpt() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                blog.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                  letterSpacing: -0.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          blog.excerpt,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: blog.status.bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: blog.status.color.withOpacity(0.2)),
      ),
      child: Text(
        blog.status.label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.4,
          color: blog.status.color,
        ),
      ),
    );
  }

  Widget _buildAuthorRow() {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: const Color(0xFFE2E8F0),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              blog.author.isNotEmpty ? blog.author[0].toUpperCase() : 'A',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '${blog.author} • ${blog.formattedDate}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.schedule_rounded, size: 13, color: Colors.grey.shade500),
            const SizedBox(width: 3),
            Text(
              '${blog.readTimeMinutes} min read',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomRow(BuildContext context, bool isPublished) {
    return Row(
      children: [
        Expanded(
          child: Row(
            children: [
              _buildViewsChip(),
              const SizedBox(width: 6),
              if (blog.isFeatured)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, size: 10, color: const Color(0xFFD97706)),
                      const SizedBox(width: 2),
                      Text(
                        'Featured',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFFB45309),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Row(
          children: [
            _actionButton(
              icon: isPublished ? Icons.visibility_off_rounded : Icons.check_circle_rounded,
              color: isPublished ? const Color(0xFFF59E0B) : const Color(0xFF10B981),
              onTap: () {
                HapticFeedback.lightImpact();
                onToggleStatus();
              },
            ),
            const SizedBox(width: 6),
            _actionButton(
              icon: Icons.edit_rounded,
              color: const Color(0xFF2563EB),
              onTap: () {
                HapticFeedback.lightImpact();
                onEdit();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildViewsChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.remove_red_eye_outlined, size: 12, color: Colors.grey.shade500),
          const SizedBox(width: 4),
          Text(
            '${blog.viewsCount} views',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}
