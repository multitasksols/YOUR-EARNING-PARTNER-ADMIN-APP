import 'package:flutter/material.dart';

class RevenueByDomainCard extends StatelessWidget {
  final List<Map<String, dynamic>> data;
  const RevenueByDomainCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    double totalRevenue = 0;
    for (var d in data) {
      totalRevenue += (d['revenue'] as num? ?? 0).toDouble();
    }

    final colors = [
      const Color(0xFF2563EB),
      const Color(0xFF3B82F6),
      const Color(0xFF60A5FA),
      const Color(0xFF93C5FD),
      const Color(0xFFBFDBFE),
    ];

    final domains = data.asMap().entries.map((entry) {
      final item = entry.value;
      final name = item['_id']?.toString() ?? 'Unknown';
      final revenue = (item['revenue'] as num? ?? 0).toDouble();
      final pct = totalRevenue > 0 ? revenue / totalRevenue : 0.0;
      final color = colors[entry.key % colors.length];
      return _DomainRevenue(name, revenue.toInt(), pct, color);
    }).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Revenue by Domain',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Domain sales distribution',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
              const Icon(Icons.language, size: 20, color: Color(0xFF2563EB)),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children: domains.map((domain) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            domain.name,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF334155),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Rs ${domain.amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Stack(
                      children: [
                        Container(
                          height: 8,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        FractionallySizedBox(
                          widthFactor: domain.fraction,
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: domain.color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _DomainRevenue {
  final String name;
  final int amount;
  final double fraction;
  final Color color;

  _DomainRevenue(this.name, this.amount, this.fraction, this.color);
}
