import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AnnouncementHeadlineCard extends StatelessWidget {
  final bool isActive;
  final ValueChanged<bool> onToggle;
  final int scrollDuration;
  final ValueChanged<double> onDurationChange;
  final TextEditingController messageController;

  const AnnouncementHeadlineCard({
    super.key,
    required this.isActive,
    required this.onToggle,
    required this.scrollDuration,
    required this.onDurationChange,
    required this.messageController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFF4CA1AF), Color(0xFFC4E0E5)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: const Color(0xFF4CA1AF).withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                  child: const Center(child: Icon(CupertinoIcons.textformat_size, color: Colors.white, size: 20)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Announcement', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: -0.4)),
                      const SizedBox(height: 2),
                      Text('Scrolling dashboard message', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
                CupertinoSwitch(value: isActive, onChanged: onToggle, activeColor: CupertinoColors.activeBlue),
              ],
            ),
          ),
          
          const Divider(height: 1, indent: 20, endIndent: 20, color: Color(0xFFF2F2F7)),
          
          // Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Scroll Duration', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    Text('${scrollDuration}s', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: CupertinoColors.activeBlue)),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: CupertinoSlider(
                    value: scrollDuration.toDouble().clamp(1.0, 120.0),
                    min: 1,
                    max: 120,
                    activeColor: CupertinoColors.activeBlue,
                    onChanged: onDurationChange,
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Message', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                CupertinoTextField(
                  controller: messageController,
                  maxLines: 3,
                  padding: const EdgeInsets.all(16),
                  placeholder: 'Enter scrolling text...',
                  placeholderStyle: TextStyle(color: CupertinoColors.systemGrey3, fontSize: 15),
                  style: const TextStyle(fontSize: 15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
            ),
          ),
          
          // Premium Terminal Preview matching website
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Container(
              height: 110,
              decoration: BoxDecoration(
                color: const Color(0xFF18181B), // Dark terminal background
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Row(
                      children: [
                        const CircleAvatar(radius: 4, backgroundColor: Color(0xFFEF4444)),
                        const SizedBox(width: 6),
                        const CircleAvatar(radius: 4, backgroundColor: Color(0xFFF59E0B)),
                        const SizedBox(width: 6),
                        const CircleAvatar(radius: 4, backgroundColor: Color(0xFF10B981)),
                        const SizedBox(width: 10),
                        const Text(
                          'TERMINAL PREVIEW',
                          style: TextStyle(
                            color: Color(0xFF9CA3AF),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB), // Vibrant royal blue from website
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: AnimatedBuilder(
                        animation: messageController,
                        builder: (context, _) {
                          final text = messageController.text.trim().isEmpty
                              ? 'NO TICKER MESSAGE DEFINED'
                              : messageController.text;
                          return Text(
                            text,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
