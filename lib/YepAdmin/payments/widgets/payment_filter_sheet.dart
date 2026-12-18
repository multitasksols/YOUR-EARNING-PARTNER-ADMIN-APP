import 'package:flutter/material.dart';

class PaymentFilterSheet extends StatefulWidget {
  final String bankingFilter;
  final String sortOrder;
  final bool onlyWithBalance;
  final Function(String bankingFilter, String sortOrder, bool onlyWithBalance)
      onApply;

  const PaymentFilterSheet({
    super.key,
    required this.bankingFilter,
    required this.sortOrder,
    required this.onlyWithBalance,
    required this.onApply,
  });

  @override
  State<PaymentFilterSheet> createState() => _PaymentFilterSheetState();
}

class _PaymentFilterSheetState extends State<PaymentFilterSheet> {
  late String _bankingFilter;
  late String _sortOrder;
  late bool _onlyWithBalance;

  @override
  void initState() {
    super.initState();
    _bankingFilter = widget.bankingFilter;
    _sortOrder = widget.sortOrder;
    _onlyWithBalance = widget.onlyWithBalance;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: 28,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Payment Filters',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _bankingFilter = 'All';
                    _sortOrder = 'Default';
                    _onlyWithBalance = false;
                  });
                },
                child: const Text('Reset'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Banking Status
          const Text(
            'Banking Node Status',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _buildChoiceChip('All', _bankingFilter == 'All', () {
                setState(() => _bankingFilter = 'All');
              }),
              _buildChoiceChip('Linked Only', _bankingFilter == 'Linked Only',
                  () {
                setState(() => _bankingFilter = 'Linked Only');
              }),
              _buildChoiceChip('Not Linked', _bankingFilter == 'Not Linked',
                  () {
                setState(() => _bankingFilter = 'Not Linked');
              }),
            ],
          ),
          const SizedBox(height: 18),

          // Sort By
          const Text(
            'Sort Payees By',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF334155),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _buildChoiceChip('Default', _sortOrder == 'Default', () {
                setState(() => _sortOrder = 'Default');
              }),
              _buildChoiceChip(
                  'Highest Available', _sortOrder == 'Highest Available', () {
                setState(() => _sortOrder = 'Highest Available');
              }),
              _buildChoiceChip(
                  'Highest Total Earned', _sortOrder == 'Highest Total Earned',
                  () {
                setState(() => _sortOrder = 'Highest Total Earned');
              }),
            ],
          ),
          const SizedBox(height: 18),

          // Toggle: Only with positive available balance
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Show Only Payees with Available Balance',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            ),
            value: _onlyWithBalance,
            activeColor: const Color(0xFF10B981),
            onChanged: (val) {
              setState(() => _onlyWithBalance = val);
            },
          ),
          const SizedBox(height: 20),

          // Apply Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                widget.onApply(_bankingFilter, _sortOrder, _onlyWithBalance);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Apply Filters',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceChip(String label, bool isSelected, VoidCallback onTap) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      selectedColor: const Color(0xFFE8F5E9),
      backgroundColor: const Color(0xFFF1F5F9),
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        color: isSelected ? const Color(0xFF10B981) : const Color(0xFF475569),
      ),
      side: BorderSide(
        color: isSelected ? const Color(0xFFA7F3D0) : const Color(0xFFE2E8F0),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }
}
