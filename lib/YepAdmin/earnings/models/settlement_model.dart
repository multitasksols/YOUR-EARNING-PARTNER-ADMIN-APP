import 'package:flutter/material.dart';

class SettlementModel {
  final String id;
  final DateTime date;
  final String beneficiaryName;
  final String beneficiaryEmail;
  final double totalValue;
  final double allocation;
  final String allocationLabel;
  final double netProfit;
  final String status;

  const SettlementModel({
    required this.id,
    required this.date,
    required this.beneficiaryName,
    required this.beneficiaryEmail,
    required this.totalValue,
    required this.allocation,
    required this.allocationLabel,
    required this.netProfit,
    this.status = 'Settled',
  });

  String get formattedDate => '${date.day}/${date.month}/${date.year}';
  static String formatCurrency(double amount) => 'Rs. ${amount.toStringAsFixed(0)}';

  SettlementModel copyWith({
    String? id,
    DateTime? date,
    String? beneficiaryName,
    String? beneficiaryEmail,
    double? totalValue,
    double? allocation,
    String? allocationLabel,
    double? netProfit,
    String? status,
  }) {
    return SettlementModel(
      id: id ?? this.id,
      date: date ?? this.date,
      beneficiaryName: beneficiaryName ?? this.beneficiaryName,
      beneficiaryEmail: beneficiaryEmail ?? this.beneficiaryEmail,
      totalValue: totalValue ?? this.totalValue,
      allocation: allocation ?? this.allocation,
      allocationLabel: allocationLabel ?? this.allocationLabel,
      netProfit: netProfit ?? this.netProfit,
      status: status ?? this.status,
    );
  }

  factory SettlementModel.fromJson(Map<String, dynamic> json) {
    // Extract ID (e.g. order number or transaction id, shortened with #)
    final rawId = json['id']?.toString() ??
        json['_id']?.toString() ??
        json['orderId']?.toString() ??
        json['transactionId']?.toString() ??
        '';
    String formattedId = rawId;
    if (formattedId.isNotEmpty && !formattedId.startsWith('#')) {
      if (formattedId.length > 8) {
        formattedId = '#${formattedId.substring(formattedId.length - 6).toUpperCase()}';
      } else {
        formattedId = '#$formattedId';
      }
    }

    // Extract Date
    DateTime parsedDate = DateTime.now();
    final rawDate = json['date'] ?? json['createdAt'] ?? json['timestamp'] ?? json['settledAt'];
    if (rawDate != null) {
      parsedDate = DateTime.tryParse(rawDate.toString()) ?? DateTime.now();
    }

    // Extract Beneficiary
    String benName = '';
    String benEmail = '';

    if (json['beneficiary'] is Map) {
      final b = json['beneficiary'] as Map;
      benName = b['name']?.toString() ?? b['storeName']?.toString() ?? '';
      benEmail = b['email']?.toString() ?? '';
    } else if (json['vendor'] is Map) {
      final v = json['vendor'] as Map;
      benName = v['storeName']?.toString() ?? v['name']?.toString() ?? '';
      benEmail = v['email']?.toString() ?? '';
    } else if (json['seller'] is Map) {
      final s = json['seller'] as Map;
      benName = s['storeName']?.toString() ?? s['name']?.toString() ?? '';
      benEmail = s['email']?.toString() ?? '';
    } else if (json['user'] is Map) {
      final u = json['user'] as Map;
      benName = u['name']?.toString() ?? '';
      benEmail = u['email']?.toString() ?? '';
    }

    if (benName.isEmpty) {
      benName = json['beneficiaryName']?.toString() ??
          json['vendorName']?.toString() ??
          json['sellerName']?.toString() ??
          json['storeName']?.toString() ??
          'Seller Account';
    }

    if (benEmail.isEmpty) {
      benEmail = json['beneficiaryEmail']?.toString() ??
          json['vendorEmail']?.toString() ??
          json['sellerEmail']?.toString() ??
          json['email']?.toString() ??
          'vendor@yep.com';
    }

    // Values
    final double total = num.tryParse(json['totalValue']?.toString() ??
            json['amount']?.toString() ??
            json['totalAmount']?.toString() ??
            json['revenue']?.toString() ??
            '0')
        ?.toDouble() ??
        0.0;

    double alloc = num.tryParse(json['allocation']?.toString() ??
            json['sellerShare']?.toString() ??
            json['vendorAmount']?.toString() ??
            json['payoutAmount']?.toString() ??
            '0')
        ?.toDouble() ??
        0.0;

    double profit = num.tryParse(json['netProfit']?.toString() ??
            json['platformFee']?.toString() ??
            json['adminProfit']?.toString() ??
            json['commission']?.toString() ??
            '0')
        ?.toDouble() ??
        0.0;

    // If allocation or profit is not explicitly separated, use standard 80/20 platform breakdown
    if (alloc == 0.0 && profit == 0.0 && total > 0.0) {
      profit = (total * 0.15); // 15% platform share
      alloc = total - profit;   // 85% vendor allocation
    } else if (alloc == 0.0 && total > profit) {
      alloc = total - profit;
    } else if (profit == 0.0 && total > alloc) {
      profit = total - alloc;
    }

    final String allocLabel = json['allocationLabel']?.toString() ?? 'SELLER';
    final String statusStr = json['status']?.toString() ?? 'Settled';

    return SettlementModel(
      id: formattedId.isNotEmpty ? formattedId : '#TXN001',
      date: parsedDate,
      beneficiaryName: benName,
      beneficiaryEmail: benEmail,
      totalValue: total,
      allocation: alloc,
      allocationLabel: allocLabel,
      netProfit: profit,
      status: statusStr,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'beneficiaryName': beneficiaryName,
    'beneficiaryEmail': beneficiaryEmail,
    'totalValue': totalValue,
    'allocation': allocation,
    'allocationLabel': allocationLabel,
    'netProfit': netProfit,
    'status': status,
  };
}

class VendorRankingModel {
  final int rank;
  final String vendorName;
  final String storeName;
  final double totalSales;
  final double platformShare;
  final int ordersCount;

  const VendorRankingModel({
    required this.rank,
    required this.vendorName,
    required this.storeName,
    required this.totalSales,
    required this.platformShare,
    required this.ordersCount,
  });

  factory VendorRankingModel.fromJson(Map<String, dynamic> json, {int? defaultRank}) {
    final String vName = json['vendorName']?.toString() ??
        json['name']?.toString() ??
        json['ownerName']?.toString() ??
        'Vendor';

    final String sName = json['storeName']?.toString() ??
        json['store']?.toString() ??
        (vName.isNotEmpty ? "${vName.toUpperCase()}'S STORE" : 'STOREFRONT');

    final double sales = num.tryParse(json['totalSales']?.toString() ??
            json['sales']?.toString() ??
            json['revenue']?.toString() ??
            json['amount']?.toString() ??
            '0')
        ?.toDouble() ??
        0.0;

    double share = num.tryParse(json['platformShare']?.toString() ??
            json['profit']?.toString() ??
            json['commission']?.toString() ??
            '0')
        ?.toDouble() ??
        0.0;

    if (share == 0.0 && sales > 0.0) {
      share = sales * 0.12;
    }

    final int orders = num.tryParse(json['ordersCount']?.toString() ??
            json['totalOrders']?.toString() ??
            json['orders']?.toString() ??
            '0')
        ?.toInt() ??
        0;

    final int r = num.tryParse(json['rank']?.toString() ?? '')?.toInt() ?? (defaultRank ?? 1);

    return VendorRankingModel(
      rank: r,
      vendorName: vName,
      storeName: sName,
      totalSales: sales,
      platformShare: share,
      ordersCount: orders,
    );
  }

  Map<String, dynamic> toJson() => {
    'rank': rank,
    'vendorName': vendorName,
    'storeName': storeName,
    'totalSales': totalSales,
    'platformShare': platformShare,
    'ordersCount': ordersCount,
  };
}
