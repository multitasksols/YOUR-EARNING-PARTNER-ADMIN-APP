import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:yep_admin/YepAdmin/store_owners/models/store_owner_model.dart';

class OnboardOwnerSheet extends StatefulWidget {
  final StoreOwnerModel? initialOwner;
  final ValueChanged<StoreOwnerModel> onSave;

  const OnboardOwnerSheet({
    super.key,
    this.initialOwner,
    required this.onSave,
  });

  static void show(
    BuildContext context, {
    StoreOwnerModel? owner,
    required ValueChanged<StoreOwnerModel> onSave,
  }) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.55),
      builder: (context) => OnboardOwnerSheet(
        initialOwner: owner,
        onSave: onSave,
      ),
    );
  }

  @override
  State<OnboardOwnerSheet> createState() => _OnboardOwnerSheetState();
}

class _OnboardOwnerSheetState extends State<OnboardOwnerSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  OwnerStatus _status = OwnerStatus.active;

  @override
  void initState() {
    super.initState();
    final o = widget.initialOwner;
    _nameController = TextEditingController(text: o?.name ?? '');
    _usernameController = TextEditingController(text: o?.username ?? '');
    _emailController = TextEditingController(text: o?.email ?? '');
    _phoneController = TextEditingController(text: o?.phone ?? '');
    _status = o?.status ?? OwnerStatus.active;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      HapticFeedback.mediumImpact();
      final name = _nameController.text.trim();
      final rawUsername = _usernameController.text.trim();
      final username = rawUsername.startsWith('@') ? rawUsername : '@$rawUsername';

      // compute initials
      final parts = name.split(' ').where((s) => s.isNotEmpty).toList();
      final initials = parts.length > 1
          ? '${parts[0][0]}${parts[1][0]}'.toUpperCase()
          : (name.length >= 2 ? name.substring(0, 2).toUpperCase() : name.toUpperCase());

      final updatedOwner = StoreOwnerModel(
        id: widget.initialOwner?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: name.toUpperCase(),
        username: username.toLowerCase(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        status: _status,
        initials: initials,
        avatarColor: widget.initialOwner?.avatarColor ?? const Color(0xFF6366F1),
      );

      widget.onSave(updatedOwner);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialOwner != null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 12,
        bottom: bottomInset > 0 ? bottomInset + 16 : MediaQuery.of(context).padding.bottom + 20,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top drag handle
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                // Header Row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isEditing
                            ? const Color(0xFF6366F1).withValues(alpha: 0.12)
                            : const Color(0xFF0F172A).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        isEditing ? Icons.manage_accounts_rounded : Icons.person_add_alt_1_rounded,
                        color: isEditing ? const Color(0xFF6366F1) : const Color(0xFF0F172A),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEditing ? 'Edit Store Owner' : 'Onboard Store Owner',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0F172A),
                              letterSpacing: -0.3,
                            ),
                          ),
                          Text(
                            isEditing
                                ? 'Update vendor profile, credentials & status'
                                : 'Register and authorize a new platform seller',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF64748B)),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),

                const SizedBox(height: 18),
                Divider(height: 1, color: Colors.grey.shade200),
                const SizedBox(height: 18),

                // Full Name
                _buildTextField(
                  controller: _nameController,
                  label: 'Full Name / Business Name',
                  hint: 'e.g. ZEESHAN HAIDER',
                  icon: Icons.person_outline_rounded,
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Name is required' : null,
                ),

                const SizedBox(height: 14),

                // Username / Handle
                _buildTextField(
                  controller: _usernameController,
                  label: 'Store Handle / Username',
                  hint: 'e.g. @zeeshan_store',
                  icon: Icons.alternate_email_rounded,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Username is required' : null,
                ),

                const SizedBox(height: 14),

                // Email Address
                _buildTextField(
                  controller: _emailController,
                  label: 'Official Email Address',
                  hint: 'e.g. vendor@yep.com',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Email is required';
                    if (!v.contains('@') || !v.contains('.')) return 'Enter a valid email';
                    return null;
                  },
                ),

                const SizedBox(height: 14),

                // Phone Number
                _buildTextField(
                  controller: _phoneController,
                  label: 'Contact Phone Number',
                  hint: 'e.g. 03157470812',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (v) => v == null || v.trim().isEmpty ? 'Phone number is required' : null,
                ),

                const SizedBox(height: 16),

                // Status Selector
                const Text(
                  'Account Status',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: OwnerStatus.values.map((st) {
                    final isSel = _status == st;
                    Color color;
                    switch (st) {
                      case OwnerStatus.active:
                        color = const Color(0xFF10B981);
                        break;
                      case OwnerStatus.suspended:
                        color = const Color(0xFFF59E0B);
                        break;
                      case OwnerStatus.blocked:
                        color = const Color(0xFFEF4444);
                        break;
                      case OwnerStatus.pending:
                        color = const Color(0xFF6366F1);
                        break;
                    }

                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _status = st);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSel ? color.withValues(alpha: 0.12) : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSel ? color : Colors.grey.shade300,
                            width: isSel ? 1.5 : 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: isSel ? color : Colors.grey.shade400,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              st.label,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                                color: isSel ? color : const Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 24),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F172A),
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isEditing ? Icons.check_circle_outline_rounded : Icons.person_add_alt_1_rounded,
                          size: 20,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isEditing ? 'Save Changes' : 'Confirm & Onboard Owner',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.2,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      validator: validator,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        color: Color(0xFF0F172A),
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: Colors.grey.shade600,
        ),
        floatingLabelStyle: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF2563EB),
        ),
        hintText: hint,
        hintStyle: TextStyle(
          fontSize: 12.5,
          color: Colors.grey.shade400,
          fontWeight: FontWeight.normal,
        ),
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFF64748B)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.6),
        ),
      ),
    );
  }
}
