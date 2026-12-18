import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/user_model.dart';

class UserFilterState {
  final String? name;
  final String? email;
  final String? region;
  final String? gender;
  final String? profession;
  final UserStatus? status;
  final DateTimeRange? joinedDateRange;
  final DateTimeRange? lastActiveRange;
  final DateTimeRange? lastLoginRange;

  const UserFilterState({
    this.name,
    this.email,
    this.region,
    this.gender,
    this.profession,
    this.status,
    this.joinedDateRange,
    this.lastActiveRange,
    this.lastLoginRange,
  });

  bool get isActive =>
      (name != null && name!.isNotEmpty) ||
      (email != null && email!.isNotEmpty) ||
      (region != null && region != 'All Locations') ||
      (gender != null && gender != 'All Genders') ||
      (profession != null && profession != 'All Professions') ||
      status != null ||
      joinedDateRange != null ||
      lastActiveRange != null ||
      lastLoginRange != null;
}

class UserAdvancedFilterSheet extends StatefulWidget {
  final UserFilterState initialFilter;
  final ValueChanged<UserFilterState> onApply;

  const UserAdvancedFilterSheet({
    super.key,
    required this.initialFilter,
    required this.onApply,
  });

  static void show(
    BuildContext context, {
    required UserFilterState currentFilter,
    required ValueChanged<UserFilterState> onApply,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => UserAdvancedFilterSheet(
        initialFilter: currentFilter,
        onApply: onApply,
      ),
    );
  }

  @override
  State<UserAdvancedFilterSheet> createState() => _UserAdvancedFilterSheetState();
}

class _UserAdvancedFilterSheetState extends State<UserAdvancedFilterSheet> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late String _region;
  late String _gender;
  late String _profession;
  late UserStatus? _status;
  
  DateTimeRange? _joinedDateRange;
  DateTimeRange? _lastActiveRange;
  DateTimeRange? _lastLoginRange;

  final List<String> _regions = ['All Locations', 'Lahore', 'Karachi', 'Islamabad', 'Rawalpindi', 'Faisalabad', 'Multan', 'Sialkot', 'Gujranwala', 'Peshawar', 'Quetta'];
  final List<String> _genders = ['All Genders', 'Male', 'Female'];
  final List<String> _professions = ['All Professions', 'Software Engineer', 'Designer', 'Manager', 'Other'];
  
  // Create a mapping for Dropdown display of status
  final Map<UserStatus?, String> _statusMap = {
    null: 'All Status',
    UserStatus.active: 'Active',
    UserStatus.pending: 'Pending',
    UserStatus.unverified: 'Inactive',
    UserStatus.suspended: 'Suspended',
  };

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialFilter.name);
    _emailController = TextEditingController(text: widget.initialFilter.email);
    
    _region = widget.initialFilter.region ?? 'All Locations';
    if (widget.initialFilter.gender == 'M') _gender = 'Male';
    else if (widget.initialFilter.gender == 'F') _gender = 'Female';
    else _gender = 'All Genders';
    
    _profession = widget.initialFilter.profession ?? 'All Professions';
    _status = widget.initialFilter.status;
    _joinedDateRange = widget.initialFilter.joinedDateRange;
    _lastActiveRange = widget.initialFilter.lastActiveRange;
    _lastLoginRange = widget.initialFilter.lastLoginRange;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _nameController.clear();
      _emailController.clear();
      _region = 'All Locations';
      _gender = 'All Genders';
      _profession = 'All Professions';
      _status = null;
      _joinedDateRange = null;
      _lastActiveRange = null;
      _lastLoginRange = null;
    });
  }

  void _apply() {
    String? finalGender;
    if (_gender == 'Male') finalGender = 'M';
    else if (_gender == 'Female') finalGender = 'F';

    widget.onApply(
      UserFilterState(
        name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        region: _region == 'All Locations' ? null : _region,
        gender: finalGender,
        profession: _profession == 'All Professions' ? null : _profession,
        status: _status,
        joinedDateRange: _joinedDateRange,
        lastActiveRange: _lastActiveRange,
        lastLoginRange: _lastLoginRange,
      ),
    );
    Navigator.pop(context);
  }

  Future<void> _pickDateRange(String type) async {
    DateTimeRange? currentRange;
    if (type == 'joined') currentRange = _joinedDateRange;
    else if (type == 'active') currentRange = _lastActiveRange;
    else if (type == 'login') currentRange = _lastLoginRange;

    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: currentRange,
    );

    if (picked != null) {
      setState(() {
        if (type == 'joined') _joinedDateRange = picked;
        else if (type == 'active') _lastActiveRange = picked;
        else if (type == 'login') _lastLoginRange = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFF3F4F6),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // Handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            
            // Filters Body
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Grid of standard inputs
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        _buildTextField('USER NAME/ NAME', 'Enter Name', _nameController),
                        _buildTextField('EMAIL', 'Enter Email', _emailController),
                        _buildDropdown('LOCATION (CITY)', _region, _regions, (val) => setState(() => _region = val!)),
                        _buildDropdown('GENDER', _gender, _genders, (val) => setState(() => _gender = val!)),
                        _buildDropdown('PROFESSION', _profession, _professions, (val) => setState(() => _profession = val!)),
                        _buildStatusDropdown(),
                      ],
                    ),
                    const SizedBox(height: 30),
                    
                    const Divider(color: Color(0xFFE5E7EB), thickness: 1),
                    const SizedBox(height: 20),
                    
                    const Text(
                      'TARGETED CHRONOLOGICAL FILTERS',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFF4B5563), letterSpacing: 1.0),
                    ),
                    const SizedBox(height: 16),
                    
                    Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        _buildDateRangeCard('JOINED DATE RANGE', Colors.blue, 'joined', _joinedDateRange),
                        _buildDateRangeCard('LAST ACTIVE RANGE', Colors.green, 'active', _lastActiveRange),
                        _buildDateRangeCard('LAST LOGIN RANGE', Colors.purple, 'login', _lastLoginRange),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: _reset,
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFFEF4444),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    child: const Text('RESET FILTERS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _apply,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                    child: const Text('APPLY FILTERS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, String hint, TextEditingController controller) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 72) / 2, // 2 columns approx
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF9CA3AF), letterSpacing: 0.5)),
          const SizedBox(height: 6),
          Container(
            height: 48,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: controller,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(color: Color(0xFFD1D5DB)),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 72) / 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF9CA3AF), letterSpacing: 0.5)),
          const SizedBox(height: 6),
          Container(
            height: 48,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF9CA3AF)),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
                items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatusDropdown() {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 72) / 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('STATUS', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF9CA3AF), letterSpacing: 0.5)),
          const SizedBox(height: 6),
          Container(
            height: 48,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<UserStatus?>(
                value: _status,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down, color: Color(0xFF9CA3AF)),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF374151)),
                items: _statusMap.entries.map((e) => DropdownMenuItem(value: e.key, child: Text(e.value))).toList(),
                onChanged: (val) => setState(() => _status = val),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRangeCard(String title, Color dotColor, String type, DateTimeRange? range) {
    String text = 'mm/dd/yyyy     TO     mm/dd/yyyy';
    if (range != null) {
      final start = DateFormat('MM/dd/yyyy').format(range.start);
      final end = DateFormat('MM/dd/yyyy').format(range.end);
      text = '$start     TO     $end';
    }

    return Container(
      width: (MediaQuery.of(context).size.width - 72),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: dotColor, letterSpacing: 0.5)),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => _pickDateRange(type),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF9FAFB),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: range != null ? const Color(0xFF374151) : const Color(0xFFD1D5DB),
                    ),
                  ),
                  const Icon(Icons.calendar_today_rounded, size: 14, color: Color(0xFF9CA3AF)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
