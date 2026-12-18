import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AccessControlMatrixCard extends StatefulWidget {
  const AccessControlMatrixCard({super.key});

  @override
  State<AccessControlMatrixCard> createState() => _AccessControlMatrixCardState();
}

class _AccessControlMatrixCardState extends State<AccessControlMatrixCard> {
  final List<String> allModules = [
    'DASHBOARD', 'ORDERS', 'PRODUCTS', 'CATEGORIES', 'BLOGS', 'USERS',
    'REFERRALS', 'CAMPAIGNS', 'PAYMENTS', 'INBOX', 'SUPPORT/MESSAGES', 'SETTINGS'
  ];

  final Map<String, List<String>> rolePermissions = {
    'ADMIN': ['DASHBOARD', 'ORDERS', 'PRODUCTS', 'CATEGORIES', 'BLOGS', 'USERS', 'REFERRALS', 'CAMPAIGNS', 'PAYMENTS', 'INBOX', 'SUPPORT/MESSAGES', 'SETTINGS'],
    'MANAGER': ['DASHBOARD', 'ORDERS', 'PRODUCTS', 'CATEGORIES', 'CAMPAIGNS', 'INBOX', 'SUPPORT/MESSAGES'],
    'EDITOR': ['DASHBOARD', 'BLOGS', 'INBOX'],
    'AUTHOR': ['DASHBOARD', 'BLOGS'],
    'WRITER': ['DASHBOARD', 'BLOGS'],
  };

  void _togglePermission(String role, String module) {
    setState(() {
      if (rolePermissions[role]!.contains(module)) {
        rolePermissions[role]!.remove(module);
      } else {
        rolePermissions[role]!.add(module);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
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
                    gradient: const LinearGradient(colors: [Color(0xFFff9966), Color(0xFFff5e62)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [BoxShadow(color: const Color(0xFFff5e62).withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 4))],
                  ),
                  child: const Center(child: Icon(CupertinoIcons.lock_shield_fill, color: Colors.white, size: 20)),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Access Control Matrix', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: -0.4)),
                      const SizedBox(height: 2),
                      Text('Administrative roles & privileges', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const Divider(height: 1, color: Color(0xFFF2F2F7)),
          
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildSuperAdminCard(),
                const SizedBox(height: 16),
                _buildRoleCard('ADMIN', 'Can manage most aspects of the system', CupertinoIcons.person_3_fill),
                const SizedBox(height: 12),
                _buildRoleCard('MANAGER', 'Can manage orders, products and support', CupertinoIcons.person_2_fill),
                const SizedBox(height: 12),
                _buildRoleCard('EDITOR', 'Can manage content and categories', CupertinoIcons.pencil_outline),
                const SizedBox(height: 12),
                _buildRoleCard('AUTHOR', 'Can create and edit their own blogs', CupertinoIcons.pencil_ellipsis_rectangle),
                const SizedBox(height: 12),
                _buildRoleCard('WRITER', 'Can draft blogs', CupertinoIcons.doc_text_fill),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuperAdminCard() {
    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.destructiveRed.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: CupertinoColors.destructiveRed.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: CupertinoColors.destructiveRed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                  child: const Icon(CupertinoIcons.checkmark_shield_fill, color: CupertinoColors.destructiveRed, size: 20),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('SUPER ADMIN', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: CupertinoColors.destructiveRed)),
                      SizedBox(height: 2),
                      Text('Full access to everything', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: CupertinoColors.destructiveRed)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: CupertinoColors.destructiveRed.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
                  child: const Row(
                    children: [
                      Icon(CupertinoIcons.lock_fill, size: 10, color: CupertinoColors.destructiveRed),
                      SizedBox(width: 4),
                      Text('LOCKED', style: TextStyle(color: CupertinoColors.destructiveRed, fontSize: 10, fontWeight: FontWeight.bold)),
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleCard(String role, String description, IconData icon) {
    return _PremiumRoleCard(
      role: role,
      description: description,
      icon: icon,
      allModules: allModules,
      activeModules: rolePermissions[role] ?? [],
      onToggle: (module) => _togglePermission(role, module),
    );
  }
}

class _PremiumRoleCard extends StatefulWidget {
  final String role;
  final String description;
  final IconData icon;
  final List<String> allModules;
  final List<String> activeModules;
  final ValueChanged<String> onToggle;

  const _PremiumRoleCard({
    required this.role,
    required this.description,
    required this.icon,
    required this.allModules,
    required this.activeModules,
    required this.onToggle,
  });

  @override
  State<_PremiumRoleCard> createState() => _PremiumRoleCardState();
}

class _PremiumRoleCardState extends State<_PremiumRoleCard> with SingleTickerProviderStateMixin {
  bool _isExpanded = false;
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  late Animation<double> _sizeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 300));
    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.5).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _sizeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleExpand() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: _isExpanded ? const Color(0xFFF9F9FB) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _isExpanded ? CupertinoColors.activeBlue.withValues(alpha: 0.3) : const Color(0xFFE5E5EA)),
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: _toggleExpand,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: const Color(0xFFF2F2F7), borderRadius: BorderRadius.circular(10)),
                    child: Icon(widget.icon, color: CupertinoColors.activeBlue, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.role, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1C1C1E))),
                        const SizedBox(height: 2),
                        Text(widget.description, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                      ],
                    ),
                  ),
                  RotationTransition(
                    turns: _rotationAnimation,
                    child: const Icon(CupertinoIcons.chevron_down, color: CupertinoColors.systemGrey3, size: 20),
                  ),
                ],
              ),
            ),
          ),
          SizeTransition(
            sizeFactor: _sizeAnimation,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.allModules.map((module) {
                  final isActive = widget.activeModules.contains(module);
                  return GestureDetector(
                    onTap: () => widget.onToggle(module),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isActive ? CupertinoColors.activeBlue : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isActive ? CupertinoColors.activeBlue : const Color(0xFFE5E5EA)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(isActive ? CupertinoIcons.checkmark_alt_circle_fill : CupertinoIcons.circle, size: 14, color: isActive ? Colors.white : CupertinoColors.systemGrey3),
                          const SizedBox(width: 6),
                          Text(
                            module,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isActive ? Colors.white : const Color(0xFF8E8E93),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
