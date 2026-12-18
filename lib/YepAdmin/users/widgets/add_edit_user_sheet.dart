import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AddEditUserSheet extends StatefulWidget {
  final UserModel? initialUser;
  final ValueChanged<UserModel> onSave;

  const AddEditUserSheet({
    super.key,
    this.initialUser,
    required this.onSave,
  });

  static void show(
    BuildContext context, {
    UserModel? user,
    required ValueChanged<UserModel> onSave,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEditUserSheet(
        initialUser: user,
        onSave: onSave,
      ),
    );
  }

  @override
  State<AddEditUserSheet> createState() => _AddEditUserSheetState();
}

class _AddEditUserSheetState extends State<AddEditUserSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _locationController;
  late TextEditingController _referralController;
  late TextEditingController _whatsappController;
  late TextEditingController _professionController;
  late TextEditingController _dobController;
  late TextEditingController _bankNameController;
  late TextEditingController _accountHolderController;
  late TextEditingController _accountNumberController;

  late UserRole _role;
  late UserStatus _status;
  late String _gender;

  @override
  void initState() {
    super.initState();
    final u = widget.initialUser;
    _nameController = TextEditingController(text: u?.name ?? '');
    _emailController = TextEditingController(text: u?.email ?? '');
    _phoneController = TextEditingController(text: u?.phone ?? '+92 300 ');
    _locationController = TextEditingController(text: u?.location ?? 'Lahore');
    _referralController = TextEditingController(text: u?.referralCode ?? 'YEP-${DateTime.now().millisecond}');
    _whatsappController = TextEditingController(text: u?.whatsapp == 'N/A' ? '' : u?.whatsapp);
    _professionController = TextEditingController(text: u?.profession == 'N/A' ? '' : u?.profession);
    _dobController = TextEditingController(text: u?.dateOfBirth == 'N/A' ? '' : u?.dateOfBirth);
    _bankNameController = TextEditingController(text: u?.bankName == 'N/A' ? '' : u?.bankName);
    _accountHolderController = TextEditingController(text: u?.accountHolder == 'N/A' ? '' : u?.accountHolder);
    _accountNumberController = TextEditingController(text: u?.accountNumber == 'N/A' ? '' : u?.accountNumber);

    _role = u?.role ?? UserRole.user;
    _status = u?.status ?? UserStatus.active;
    _gender = u?.gender ?? 'M';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _referralController.dispose();
    _whatsappController.dispose();
    _professionController.dispose();
    _dobController.dispose();
    _bankNameController.dispose();
    _accountHolderController.dispose();
    _accountNumberController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final user = UserModel(
        id: widget.initialUser?.id ?? 'u-${DateTime.now().millisecondsSinceEpoch}',
        name: _nameController.text.trim().toUpperCase(),
        email: _emailController.text.trim().toLowerCase(),
        phone: _phoneController.text.trim(),
        role: _role,
        status: _status,
        registeredAt: widget.initialUser?.registeredAt ?? DateTime.now(),
        location: _locationController.text.trim(),
        referralCode: _referralController.text.trim(),
        gender: _gender,
        isOnline: widget.initialUser?.isOnline ?? false,
        avatarColor: widget.initialUser?.avatarColor ?? const Color(0xFF2563EB),
        whatsapp: _whatsappController.text.trim().isEmpty ? 'N/A' : _whatsappController.text.trim(),
        profession: _professionController.text.trim().isEmpty ? 'N/A' : _professionController.text.trim(),
        dateOfBirth: _dobController.text.trim().isEmpty ? 'N/A' : _dobController.text.trim(),
        bankName: _bankNameController.text.trim().isEmpty ? 'N/A' : _bankNameController.text.trim(),
        accountHolder: _accountHolderController.text.trim().isEmpty ? 'N/A' : _accountHolderController.text.trim(),
        accountNumber: _accountNumberController.text.trim().isEmpty ? 'N/A' : _accountNumberController.text.trim(),
        lastActive: widget.initialUser?.lastActive ?? 'N/A',
        isVerified: widget.initialUser?.isVerified ?? false,
      );

      widget.onSave(user);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialUser != null;
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: keyboardHeight + 16,
      ),
      child: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.person_add_outlined, color: Color(0xFF2563EB), size: 20),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        isEditing ? 'Edit Personnel' : 'Add New Personnel',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFFF1F5F9),
                      padding: const EdgeInsets.all(6),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Scrollable Form
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Full Name
                      _buildLabel('Full Name *'),
                      TextFormField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.characters,
                        style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
                        decoration: _inputDecoration('e.g. MUHAMMAD ADNAN'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
                      ),
                      const SizedBox(height: 12),

                      // Email
                      _buildLabel('Email Address *'),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(fontSize: 13),
                        decoration: _inputDecoration('e.g. adnan@gmail.com'),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) return 'Email is required';
                          if (!v.contains('@')) return 'Enter a valid email';
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),

                      // Phone & Location in Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Phone Number'),
                                TextFormField(
                                  controller: _phoneController,
                                  keyboardType: TextInputType.phone,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _inputDecoration('+92 300 ...'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('City / Region'),
                                TextFormField(
                                  controller: _locationController,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _inputDecoration('e.g. Lahore'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Role & Status in Row
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Role
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Role *'),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<UserRole>(
                                      value: _role,
                                      isExpanded: true,
                                      icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF64748B)),
                                      items: UserRole.values.map((r) {
                                        return DropdownMenuItem(value: r, child: Text(r.label, style: const TextStyle(fontSize: 12)));
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) setState(() => _role = val);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),

                          // Status
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Status *'),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<UserStatus>(
                                      value: _status,
                                      isExpanded: true,
                                      icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF64748B)),
                                      items: UserStatus.values.map((s) {
                                        return DropdownMenuItem(value: s, child: Text(s.label, style: const TextStyle(fontSize: 12)));
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) setState(() => _status = val);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Gender & Referral Code
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Gender'),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _genderButton('Male (M)', _gender == 'M', () => setState(() => _gender = 'M')),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: _genderButton('Female (F)', _gender == 'F', () => setState(() => _gender = 'F')),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Referral Code'),
                                TextFormField(
                                  controller: _referralController,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _inputDecoration('e.g. YEP-01'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // WhatsApp & Profession
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('WhatsApp'),
                                TextFormField(
                                  controller: _whatsappController,
                                  keyboardType: TextInputType.phone,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _inputDecoration('+92 300 ...'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Profession'),
                                TextFormField(
                                  controller: _professionController,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _inputDecoration('e.g. Developer'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      
                      // Date of Birth & Bank Name
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Date of Birth'),
                                TextFormField(
                                  controller: _dobController,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _inputDecoration('DD/MM/YYYY'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Bank Name'),
                                TextFormField(
                                  controller: _bankNameController,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _inputDecoration('e.g. Meezan Bank'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Account Holder & Account Number
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Account Holder'),
                                TextFormField(
                                  controller: _accountHolderController,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _inputDecoration('Holder Name'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildLabel('Account Number'),
                                TextFormField(
                                  controller: _accountNumberController,
                                  style: const TextStyle(fontSize: 13),
                                  decoration: _inputDecoration('Account No.'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.check, size: 16, color: Colors.white),
                      label: Text(
                        isEditing ? 'Save Changes' : 'Add User',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
      ),
    );
  }

  Widget _genderButton(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSelected ? const Color(0xFF2563EB) : Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF334155),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: Colors.grey.shade400),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
      ),
    );
  }
}
