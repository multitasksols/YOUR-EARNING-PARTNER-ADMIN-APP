import 'package:flutter/material.dart';

class VerificationHubCard extends StatelessWidget {
  final int pendingCount;
  final VoidCallback? onSimulateSample;

  const VerificationHubCard({
    super.key,
    required this.pendingCount,
    this.onSimulateSample,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Blue checkmark icon in circular avatar (exact match to desktop screenshot)
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFDBEAFE), width: 2),
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Color(0xFF2563EB),
              size: 28,
            ),
          ),
          const SizedBox(height: 12),

          // Title
          const Text(
            'Verification Hub',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 8),

          // Subtitle / Description from screenshot
          Text(
            'Review new user registrations. Users will be notified via email once you approve or reject their application.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),

          // Quick status pill or action
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: pendingCount > 0
                  ? const Color(0xFFFEF3C7)
                  : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  pendingCount > 0
                      ? Icons.pending_actions_rounded
                      : Icons.verified_user_outlined,
                  size: 16,
                  color: pendingCount > 0
                      ? const Color(0xFFD97706)
                      : const Color(0xFF64748B),
                ),
                const SizedBox(width: 6),
                Text(
                  pendingCount > 0
                      ? '$pendingCount Application${pendingCount > 1 ? 's' : ''} Awaiting Review'
                      : 'All Registrations Cleared',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: pendingCount > 0
                        ? const Color(0xFFB45309)
                        : const Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),

          if (pendingCount == 0 && onSimulateSample != null) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onSimulateSample,
              icon: const Icon(Icons.add_circle_outline, size: 16),
              label: const Text(
                'Load Sample Applications',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF2563EB),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
