import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ProductLifecycleCard extends StatelessWidget {
  final TextEditingController daysController;

  const ProductLifecycleCard({
    super.key,
    required this.daysController,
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
                    gradient: const LinearGradient(colors: [Color(0xFFF2994A), Color(0xFFF2C94C)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: const Color(0xFFF2994A).withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                  child: const Center(child: Icon(CupertinoIcons.briefcase_fill, color: Colors.white, size: 20)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Product Lifecycle', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: -0.4)),
                      const SizedBox(height: 2),
                      Text('Platform periods and rules', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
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
                const Text('New Arrivals Duration', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(
                  'How long should a product be marked as "New"?',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.3),
                ),
                const SizedBox(height: 16),
                CupertinoTextField(
                  controller: daysController,
                  keyboardType: TextInputType.number,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  suffix: const Padding(
                    padding: EdgeInsets.only(right: 16),
                    child: Text('Days', style: TextStyle(color: CupertinoColors.systemGrey, fontWeight: FontWeight.w500)),
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
