import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/providers/users_provider.dart';
import '../users/models/user_model.dart';
import 'dart:convert';
import '../users/widgets/user_card.dart';
import '../users/widgets/add_edit_user_sheet.dart';
import '../users/widgets/user_detail_sheet.dart';
import '../users/widgets/user_advanced_filter_sheet.dart';
import '../utils/export_helper/export_helper.dart';
import '../utils/export_helper/pdf_generator.dart';
import '../users/widgets/user_advanced_filter_sheet.dart';



class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedRole = 'All Personnel';
  String _selectedStatusTab = 'ALL PERSONNEL';
  int _selectedMetricIndex = 0;
  bool _isGridView = false;
  UserFilterState _advancedFilter = const UserFilterState();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<UserModel> _filterUsers(List<UserModel> users) {
    final query = _searchController.text.trim().toLowerCase();

    return users.where((user) {
      final matchesQuery = query.isEmpty ||
          user.name.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query) ||
          user.phone.contains(query) ||
          user.location.toLowerCase().contains(query) ||
          user.referralCode.toLowerCase().contains(query);

      final matchesRole = _selectedRole == 'All Personnel' ||
          (_selectedRole == 'Users' && user.role == UserRole.user) ||
          (_selectedRole == 'Store Owners' && user.role == UserRole.storeOwner) ||
          (_selectedRole == 'Administrators' && user.role == UserRole.admin);
          
      bool matchesStatus = true;
      if (_selectedStatusTab == 'PENDING APPROVAL') {
        matchesStatus = user.status == UserStatus.unverified || user.status == UserStatus.pending;
      } else if (_selectedStatusTab == 'ACTIVE USERS') {
        matchesStatus = user.status == UserStatus.active;
      } else if (_selectedStatusTab == 'SUSPENDED') {
        matchesStatus = user.status == UserStatus.suspended;
      } else if (_selectedStatusTab == 'ADMINISTRATORS') {
        matchesStatus = user.role == UserRole.admin;
      } else if (_selectedStatusTab == 'ONLINE NOW') {
        matchesStatus = user.isOnline;
      }

      bool matchesAdvanced = true;
      if (_advancedFilter.isActive) {
        if (_advancedFilter.name != null && !user.name.toLowerCase().contains(_advancedFilter.name!.toLowerCase())) matchesAdvanced = false;
        if (_advancedFilter.email != null && !user.email.toLowerCase().contains(_advancedFilter.email!.toLowerCase())) matchesAdvanced = false;
        // Profession is currently not fully separated in backend, wait what if it's not stored?
        // Let's mock profession by assuming it's null or in location, or skip it for now.
        // Actually, just skip profession if we don't have it on user model. (Wait, user model doesn't have profession!)
        if (_advancedFilter.region != null && !user.location.toLowerCase().contains(_advancedFilter.region!.toLowerCase())) matchesAdvanced = false;
        if (_advancedFilter.gender != null && user.gender != _advancedFilter.gender) matchesAdvanced = false;
        if (_advancedFilter.status != null && user.status != _advancedFilter.status) matchesAdvanced = false;
        
        // Date ranges
        if (_advancedFilter.joinedDateRange != null) {
          final joinedDate = user.registeredAt;
          if (joinedDate.isBefore(_advancedFilter.joinedDateRange!.start) || joinedDate.isAfter(_advancedFilter.joinedDateRange!.end.add(const Duration(days: 1)))) {
            matchesAdvanced = false;
          }
        }
        
        if (_advancedFilter.lastActiveRange != null) {
          final activeStr = user.lastActive;
          if (activeStr != 'N/A') {
            final activeDate = DateTime.tryParse(activeStr);
            if (activeDate != null) {
              if (activeDate.isBefore(_advancedFilter.lastActiveRange!.start) || activeDate.isAfter(_advancedFilter.lastActiveRange!.end.add(const Duration(days: 1)))) {
                matchesAdvanced = false;
              }
            }
          }
        }
      }

      return matchesQuery && matchesRole && matchesStatus && matchesAdvanced;
    }).toList();
  }

  void _showAddUserSheet() {
    AddEditUserSheet.show(
      context,
      onSave: (newUser) async {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Adding user...')));
        final success = await ref.read(usersProvider.notifier).addUser(newUser);
        if (context.mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('User created successfully!'), backgroundColor: Color(0xFF10B981)),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to create user'), backgroundColor: Color(0xFFEF4444)),
            );
          }
        }
      },
    );
  }

  void _showEditUserSheet(UserModel user) {
    AddEditUserSheet.show(
      context,
      user: user,
      onSave: (updatedUser) async {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Updating user...')));
        final success = await ref.read(usersProvider.notifier).updateUser(updatedUser);
        if (context.mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('User updated successfully!'), backgroundColor: Color(0xFF10B981)),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to update user'), backgroundColor: Color(0xFFEF4444)),
            );
          }
        }
      },
    );
  }

  void _showDetailSheet(UserModel user) {
    UserDetailSheet.show(
      context,
      user: user,
      onEdit: () => _showEditUserSheet(user),
      onDelete: () async {
        final success = await ref.read(usersProvider.notifier).deleteUser(user.id);
        if (context.mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('User deleted successfully!'), backgroundColor: Color(0xFF10B981)),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to delete user'), backgroundColor: Color(0xFFEF4444)),
            );
          }
        }
      },
      onToggleStatus: () async {
        final success = await ref.read(usersProvider.notifier).toggleStatus(user.id);
        if (context.mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Status updated successfully!'), backgroundColor: Color(0xFF10B981)),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to update status'), backgroundColor: Color(0xFFEF4444)),
            );
          }
        }
      },
      onChangeRole: (newRole) async {
        final success = await ref.read(usersProvider.notifier).changeRole(user.id, newRole);
        if (context.mounted) {
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Role updated successfully!'), backgroundColor: Color(0xFF10B981)),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to update role'), backgroundColor: Color(0xFFEF4444)),
            );
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(usersProvider);
    final filteredUsers = _filterUsers(users);

    final totalUsers = ref.watch(totalUsersCountProvider);
    final activeUsers = ref.watch(activeUsersCountProvider);
    final pendingUsers = ref.watch(pendingUsersCountProvider);
    final adminUsers = ref.watch(adminUsersCountProvider);
    
    // Mock metrics based on user list
    final suspendedCount = users.where((u) => u.status == UserStatus.suspended).length;
    final onlineCount = users.where((u) => u.isOnline).length;
    final maleCount = users.where((u) => u.gender == 'M').length;
    final femaleCount = users.where((u) => u.gender == 'F').length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A), size: 24),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Users',
          style: TextStyle(
            fontSize: 20, 
            fontWeight: FontWeight.w800, 
            color: Color(0xFF0F172A),
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: _showAddUserSheet,
            icon: const Icon(Icons.person_add_rounded, color: Color(0xFF2563EB)),
            tooltip: 'Add New User',
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF64748B)),
            tooltip: 'Options',
            onSelected: (val) {
              if (val == 'CSV') {
                final buffer = StringBuffer();
                buffer.writeln('ID,Name,Email,Phone,Role,Status,Location');
                for (final u in filteredUsers) {
                  buffer.writeln('${u.id},"${u.name}","${u.email}","${u.phone}",${u.role.label},${u.status.label},"${u.location}"');
                }
                downloadFile(buffer.toString(), 'users_export.csv');
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exported CSV successfully')));
              } else if (val == 'JSON') {
                final list = filteredUsers.map((u) => {
                  'id': u.id,
                  'name': u.name,
                  'email': u.email,
                  'phone': u.phone,
                  'role': u.role.label,
                  'status': u.status.label,
                  'location': u.location,
                  'registeredAt': u.registeredAt.toIso8601String(),
                }).toList();
                downloadFile(jsonEncode(list), 'users_export.json');
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exported JSON successfully')));
              } else if (val == 'PDF') {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Generating PDF...')));
                final headers = ['ID', 'Name', 'Email', 'Role', 'Status'];
                final data = filteredUsers.map((u) => [
                  u.id, u.name, u.email, u.role.label, u.status.label
                ]).toList();
                
                PdfGenerator.generateTablePdf('Users Report', headers, data).then((bytes) {
                  downloadFile(bytes, 'users_export.pdf');
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Exported PDF successfully')));
                });
              } else {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export $val not implemented')));
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'CSV', child: Text('Export CSV')),
              const PopupMenuItem(value: 'PDF', child: Text('Export PDF')),
              const PopupMenuItem(value: 'JSON', child: Text('Export JSON')),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Top Status Chips (Scrollable)
          SliverToBoxAdapter(
            child: Container(
              height: 48,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildStatusChip('ALL PERSONNEL', totalUsers),
                  const SizedBox(width: 8),
                  _buildStatusChip('PENDING APPROVAL', pendingUsers),
                  const SizedBox(width: 8),
                  _buildStatusChip('ACTIVE USERS', activeUsers),
                  const SizedBox(width: 8),
                  _buildStatusChip('SUSPENDED', suspendedCount),
                  const SizedBox(width: 8),
                  _buildStatusChip('ADMINISTRATORS', adminUsers),
                  const SizedBox(width: 8),
                  _buildStatusChip('ONLINE NOW', onlineCount),
                ],
              ),
            ),
          ),

          // Single interactive metric card with capsule buttons (Modern Dark Mode)
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF2563EB).withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // 4 Capsule buttons
                  Container(
                    height: 40,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _buildCapsule(0, 'Total'),
                        _buildCapsule(1, 'Gender'),
                        _buildCapsule(2, 'Nodes'),
                        _buildCapsule(3, 'Region'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  // The data for the selected metric
                  _buildSelectedMetricContent(
                    totalMatched: filteredUsers.length,
                    maleCount: maleCount,
                    femaleCount: femaleCount,
                    onlineCount: onlineCount,
                  ),
                ],
              ),
            ),
          ),

          // Filter and Search Bar
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      // View toggles
                      Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.list_rounded, size: 18),
                              color: !_isGridView ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
                              onPressed: () {
                                setState(() {
                                  _isGridView = false;
                                });
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.grid_view_rounded, size: 18),
                              color: _isGridView ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
                              onPressed: () {
                                setState(() {
                                  _isGridView = true;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Search
                      Expanded(
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                child: Icon(Icons.search_rounded, color: Color(0xFF94A3B8), size: 18),
                              ),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: (_) => setState(() {}),
                                  style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w500),
                                  decoration: const InputDecoration(
                                    hintText: 'Search by name, email, location...',
                                    hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.w600),
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 36,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              _buildFilterChip('All Personnel'),
                              const SizedBox(width: 8),
                              _buildFilterChip('Users'),
                              const SizedBox(width: 8),
                              _buildFilterChip('Store Owners'),
                              const SizedBox(width: 8),
                              _buildFilterChip('Administrators'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Advanced Filters
                      OutlinedButton.icon(
                        onPressed: () {
                          UserAdvancedFilterSheet.show(
                            context,
                            currentFilter: _advancedFilter,
                            onApply: (newFilter) {
                              setState(() {
                                _advancedFilter = newFilter;
                              });
                            },
                          );
                        },
                        icon: Icon(Icons.filter_alt_rounded, size: 14, color: _advancedFilter.isActive ? const Color(0xFF2563EB) : null),
                        label: Text('FILTERS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: _advancedFilter.isActive ? const Color(0xFF2563EB) : null)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _advancedFilter.isActive ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                          side: BorderSide(color: _advancedFilter.isActive ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0)),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          backgroundColor: _advancedFilter.isActive ? const Color(0xFFEFF6FF) : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Refresh Button
                      IconButton(
                        onPressed: () => setState(() {}),
                        icon: const Icon(Icons.refresh_rounded, size: 20, color: Color(0xFF94A3B8)),
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xFFF1F5F9),
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Users List
          filteredUsers.isEmpty
              ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      'No personnel found',
                      style: TextStyle(fontSize: 14, color: Colors.grey.shade500, fontWeight: FontWeight.w600),
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: _isGridView 
                    ? SliverGrid(
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final user = filteredUsers[index];
                            return UserCard(
                              user: user,
                              onTap: () => _showDetailSheet(user),
                              onEdit: () => _showEditUserSheet(user),
                              onDelete: () async {
                                final success = await ref.read(usersProvider.notifier).deleteUser(user.id);
                                if (context.mounted && !success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Failed to delete user'), backgroundColor: Color(0xFFEF4444)),
                                  );
                                }
                              },
                              onToggleStatus: () async {
                                final success = await ref.read(usersProvider.notifier).toggleStatus(user.id);
                                if (context.mounted && !success) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Failed to update status'), backgroundColor: Color(0xFFEF4444)),
                                  );
                                }
                              },
                            );
                          },
                          childCount: filteredUsers.length,
                        ),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final user = filteredUsers[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: UserCard(
                                user: user,
                                onTap: () => _showDetailSheet(user),
                                onEdit: () => _showEditUserSheet(user),
                                onDelete: () async {
                                  final success = await ref.read(usersProvider.notifier).deleteUser(user.id);
                                  if (context.mounted && !success) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Failed to delete user'), backgroundColor: Color(0xFFEF4444)),
                                    );
                                  }
                                },
                                onToggleStatus: () async {
                                  final success = await ref.read(usersProvider.notifier).toggleStatus(user.id);
                                  if (context.mounted && !success) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Failed to update status'), backgroundColor: Color(0xFFEF4444)),
                                    );
                                  }
                                },
                              ),
                            );
                          },
                          childCount: filteredUsers.length,
                        ),
                      ),
                ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, int count) {
    final isSelected = _selectedStatusTab == label;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedStatusTab = label;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEEF2FF) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? const Color(0xFF818CF8) : Colors.transparent),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: isSelected ? const Color(0xFF4F46E5) : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF4F46E5) : Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: isSelected ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCapsule(int index, String label) {
    final isSelected = _selectedMetricIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          Feedback.forTap(context);
          setState(() => _selectedMetricIndex = index);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
              color: isSelected ? const Color(0xFF0F172A) : Colors.white.withOpacity(0.7),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedMetricContent({
    required int totalMatched,
    required int maleCount,
    required int femaleCount,
    required int onlineCount,
  }) {
    IconData icon;
    String title, value, subtitle;
    String? extraBadge;
    Color iconBgColor, iconColor;

    switch (_selectedMetricIndex) {
      case 0:
        icon = Icons.grid_view_rounded;
        title = 'TOTAL MATCHED';
        value = '$totalMatched';
        subtitle = 'Personnel';
        iconBgColor = const Color(0xFF3B82F6).withOpacity(0.2);
        iconColor = const Color(0xFF60A5FA);
        break;
      case 1:
        icon = Icons.analytics_rounded;
        title = 'GENDER RATIO';
        value = '${maleCount}M ${femaleCount}F';
        subtitle = 'Users';
        iconBgColor = const Color(0xFF8B5CF6).withOpacity(0.2);
        iconColor = const Color(0xFFA78BFA);
        break;
      case 2:
        icon = Icons.sync_rounded;
        title = 'ACTIVE NODES';
        value = '$onlineCount';
        subtitle = 'Online';
        extraBadge = 'LIVE PULSE';
        iconBgColor = const Color(0xFF10B981).withOpacity(0.2);
        iconColor = const Color(0xFF34D399);
        break;
      case 3:
      default:
        icon = Icons.filter_alt_outlined;
        title = 'REGIONAL DENSITY';
        value = 'LAHORE';
        subtitle = 'TOP REGION';
        iconBgColor = const Color(0xFFF59E0B).withOpacity(0.2);
        iconColor = const Color(0xFFFBBF24);
        break;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: Row(
        key: ValueKey<int>(_selectedMetricIndex),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Icon(icon, size: 28, color: iconColor),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white.withOpacity(0.6), letterSpacing: 0.5),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      value,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Text(
                        subtitle,
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white.withOpacity(0.7)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (extraBadge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.2),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF10B981).withOpacity(0.3)),
              ),
              child: Text(
                extraBadge,
                style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Color(0xFF34D399), letterSpacing: 0.5),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedRole == label;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedRole = label;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2563EB) : Colors.white,
          border: Border.all(color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }
}
