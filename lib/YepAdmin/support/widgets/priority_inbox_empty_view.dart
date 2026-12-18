import 'package:flutter/material.dart';

class PriorityInboxEmptyView extends StatelessWidget {
  final VoidCallback? onResetSample;

  const PriorityInboxEmptyView({
    super.key,
    this.onResetSample,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Outlined Tray / Inbox Icon matching desktop screenshot
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Icon(
                Icons.inbox_outlined,
                size: 32,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(height: 16),

            // Title from screenshot
            const Text(
              'Priority Inbox',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),

            // Subtitle from screenshot
            Text(
              'Select a priority ticket from the sidebar to manage communication.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                color: Colors.grey.shade500,
              ),
            ),

            if (onResetSample != null) ...[
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: onResetSample,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text(
                  'Restore Support Tickets',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF111827),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
