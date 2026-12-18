import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yep_admin/providers/user_stores_provider.dart';
import '../models/user_store_model.dart';

class AddEditStoreSheet extends ConsumerStatefulWidget {
  final UserStoreModel? store;
  final void Function(UserStoreModel)? onSave;

  const AddEditStoreSheet({
    super.key,
    this.store,
    this.onSave,
  });

  static void show(
    BuildContext context, {
    UserStoreModel? store,
    void Function(UserStoreModel)? onSave,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AddEditStoreSheet(
        store: store,
        onSave: onSave,
      ),
    );
  }

  @override
  ConsumerState<AddEditStoreSheet> createState() => _AddEditStoreSheetState();
}

class _AddEditStoreSheetState extends ConsumerState<AddEditStoreSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _storeNameController;
  late TextEditingController _ownerNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _clusterController;

  @override
  void initState() {
    super.initState();
    _storeNameController = TextEditingController(text: widget.store?.storeName ?? '');
    _ownerNameController = TextEditingController(text: widget.store?.ownerName ?? '');
    _emailController = TextEditingController(text: widget.store?.ownerEmail ?? '');
    _phoneController = TextEditingController(text: widget.store?.ownerPhone ?? '');
    _clusterController = TextEditingController(text: widget.store?.cluster ?? '');
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _ownerNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _clusterController.dispose();
    super.dispose();
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final store = UserStoreModel(
        id: widget.store?.id ?? 'store-${DateTime.now().millisecondsSinceEpoch}',
        storeName: _storeNameController.text.trim(),
        handle: '@${_storeNameController.text.trim().split(' ').first.toLowerCase()}',
        ownerName: _ownerNameController.text.trim(),
        ownerEmail: _emailController.text.trim(),
        ownerPhone: _phoneController.text.trim(),
        initials: _ownerNameController.text.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase(),
        status: widget.store?.status ?? UserStoreStatus.active,
        cluster: _clusterController.text.trim(),
        createdAt: widget.store?.createdAt ?? DateTime.now(),
        avatarColor: widget.store?.avatarColor ?? const Color(0xFF2563EB),
        socialChannels: const SocialChannels(),
      );
      widget.onSave?.call(store);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Text(
                    widget.store == null ? 'Add Store' : 'Edit Store',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _storeNameController,
                    decoration: const InputDecoration(
                      labelText: 'Store Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ownerNameController,
                    decoration: const InputDecoration(
                      labelText: 'Owner Name',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _clusterController,
                    decoration: const InputDecoration(
                      labelText: 'Cluster',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        widget.store == null ? 'Create Store' : 'Update Store',
                        style: const TextStyle(color: Colors.white),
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
