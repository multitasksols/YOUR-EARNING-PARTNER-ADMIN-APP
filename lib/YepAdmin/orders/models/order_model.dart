import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

enum OrderStatus {
  delivered,
  completed,
  pending,
  accepted,
  cancelled,
  processing,
  shipped,
  failed,
  returned,
  exchanged,
  all;

  String get label {
    switch (this) {
      case OrderStatus.delivered:
      case OrderStatus.completed:
        return 'DELIVERED';
      case OrderStatus.pending:
        return 'PENDING';
      case OrderStatus.accepted:
        return 'ACCEPTED';
      case OrderStatus.cancelled:
        return 'CANCELLED';
      case OrderStatus.processing:
        return 'PROCESSING';
      case OrderStatus.shipped:
        return 'SHIPPED';
      case OrderStatus.failed:
        return 'FAILED';
      case OrderStatus.returned:
        return 'RETURNED';
      case OrderStatus.exchanged:
        return 'EXCHANGED';
      case OrderStatus.all:
        return 'ALL';
    }
  }

  Color get color {
    switch (this) {
      case OrderStatus.delivered:
      case OrderStatus.completed:
        return const Color(0xFF16A34A); // Emerald green
      case OrderStatus.pending:
        return const Color(0xFFD97706); // Warm Amber
      case OrderStatus.accepted:
        return const Color(0xFF2563EB); // Royal Blue
      case OrderStatus.cancelled:
        return const Color(0xFFDC2626); // Crimson Red
      case OrderStatus.processing:
        return const Color(0xFF4F46E5); // Indigo
      case OrderStatus.shipped:
        return const Color(0xFF7C3AED); // Purple
      case OrderStatus.failed:
        return const Color(0xFFDC2626);
      case OrderStatus.returned:
        return const Color(0xFF64748B); // Slate
      case OrderStatus.exchanged:
        return const Color(0xFF0891B2); // Cyan
      case OrderStatus.all:
        return const Color(0xFF2563EB);
    }
  }

  Color get bgColor {
    switch (this) {
      case OrderStatus.delivered:
      case OrderStatus.completed:
        return const Color(0xFFDCFCE7); // Light green
      case OrderStatus.pending:
        return const Color(0xFFFEF3C7); // Light amber
      case OrderStatus.accepted:
        return const Color(0xFFDBEAFE); // Light blue
      case OrderStatus.cancelled:
        return const Color(0xFFFEE2E2); // Light red
      case OrderStatus.processing:
        return const Color(0xFFEEF2FF); // Light indigo
      case OrderStatus.shipped:
        return const Color(0xFFF3E8FF); // Light purple
      case OrderStatus.failed:
        return const Color(0xFFFEE2E2);
      case OrderStatus.returned:
        return const Color(0xFFF1F5F9);
      case OrderStatus.exchanged:
        return const Color(0xFFCFFAFE);
      case OrderStatus.all:
        return const Color(0xFFEFF6FF);
    }
  }
}

class OrderItemModel {
  final String name;
  final int quantity;
  final double price;
  final String? imageUrl;
  final String? vendorName;

  const OrderItemModel({
    required this.name,
    required this.quantity,
    required this.price,
    this.imageUrl,
    this.vendorName,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    String itemName = (json['title'] ??
        json['name'] ??
        json['productName'] ??
        (json['product'] is Map ? json['product']['title'] ?? json['product']['name'] : null) ??
        (json['product'] is String ? json['product'] : null))?.toString() ?? 'Product Item';

    int qty = 1;
    final rawQty = json['quantity'] ?? json['qty'] ?? json['count'] ?? json['itemQuantity'] ?? json['volume'];
    if (rawQty != null) {
      qty = (rawQty is num) ? (rawQty as num).toInt() : int.tryParse(rawQty.toString()) ?? 1;
    }

    double itemPrice = 0.0;
    if (json['price'] != null) {
      itemPrice = (json['price'] is num) ? (json['price'] as num).toDouble() : double.tryParse(json['price'].toString()) ?? 0.0;
    }

    String? img = json['image']?.toString() ??
        json['imageUrl']?.toString() ??
        (json['product'] is Map ? json['product']['thumbnail'] ?? json['product']['image'] : null)?.toString();

    String? vName;
    if (json['seller'] is Map) {
      vName = json['seller']['storeName']?.toString() ?? json['seller']['name']?.toString();
    } else if (json['vendor'] is Map) {
      vName = json['vendor']['name']?.toString() ?? json['vendor']['storeName']?.toString();
    }

    return OrderItemModel(
      name: itemName,
      quantity: qty,
      price: itemPrice,
      imageUrl: img,
      vendorName: vName,
    );
  }
}

class OrderModel {
  final String id;
  final String rawId;
  final String productName;
  final String? productImageUrl;
  final int itemCount;
  final String customerName;
  final String customerType; // 'SELF' or 'CLIENT'
  final String customerEmail;
  final String customerPhone;
  final String vendorName;
  final String vendorRole;
  final String timeline;
  final DateTime? createdAt;
  final double revenue;
  final OrderStatus status;
  final String paymentMethod;
  final String paymentStatus;
  final String shippingAddressText;
  final List<OrderItemModel> items;

  const OrderModel({
    required this.id,
    this.rawId = '',
    required this.productName,
    this.productImageUrl,
    required this.itemCount,
    required this.customerName,
    this.customerType = 'SELF',
    this.customerEmail = '',
    this.customerPhone = '',
    required this.vendorName,
    this.vendorRole = 'Store Owner',
    required this.timeline,
    this.createdAt,
    required this.revenue,
    required this.status,
    this.paymentMethod = 'COD',
    this.paymentStatus = 'Pending',
    this.shippingAddressText = '',
    this.items = const [],
  });

  OrderModel copyWith({
    String? id,
    String? rawId,
    String? productName,
    String? productImageUrl,
    int? itemCount,
    String? customerName,
    String? customerType,
    String? customerEmail,
    String? customerPhone,
    String? vendorName,
    String? vendorRole,
    String? timeline,
    DateTime? createdAt,
    double? revenue,
    OrderStatus? status,
    String? paymentMethod,
    String? paymentStatus,
    String? shippingAddressText,
    List<OrderItemModel>? items,
  }) {
    return OrderModel(
      id: id ?? this.id,
      rawId: rawId ?? this.rawId,
      productName: productName ?? this.productName,
      productImageUrl: productImageUrl ?? this.productImageUrl,
      itemCount: itemCount ?? this.itemCount,
      customerName: customerName ?? this.customerName,
      customerType: customerType ?? this.customerType,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      vendorName: vendorName ?? this.vendorName,
      vendorRole: vendorRole ?? this.vendorRole,
      timeline: timeline ?? this.timeline,
      createdAt: createdAt ?? this.createdAt,
      revenue: revenue ?? this.revenue,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      shippingAddressText: shippingAddressText ?? this.shippingAddressText,
      items: items ?? this.items,
    );
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    // Map backend status to OrderStatus enum matching website
    OrderStatus parseStatus(String? s) {
      final str = s?.toLowerCase().trim() ?? '';
      switch (str) {
        case 'delivered': return OrderStatus.delivered;
        case 'completed': return OrderStatus.delivered;
        case 'pending': return OrderStatus.pending;
        case 'accepted': 
        case 'confirmed': return OrderStatus.accepted;
        case 'cancelled': 
        case 'canceled': return OrderStatus.cancelled;
        case 'processing': 
        case 'in_progress':
        case 'in progress': return OrderStatus.processing;
        case 'shipped': 
        case 'dispatched': return OrderStatus.shipped;
        case 'returned': return OrderStatus.returned;
        case 'exchanged': return OrderStatus.exchanged;
        case 'failed': return OrderStatus.failed;
        default: 
          if (str.contains('deliver') || str.contains('complete')) return OrderStatus.delivered;
          if (str.contains('process')) return OrderStatus.processing;
          if (str.contains('ship')) return OrderStatus.shipped;
          if (str.contains('accept')) return OrderStatus.accepted;
          if (str.contains('cancel')) return OrderStatus.cancelled;
          if (str.contains('return')) return OrderStatus.returned;
          if (str.contains('exchange')) return OrderStatus.exchanged;
          return OrderStatus.pending;
      }
    }

    // Customer parsing
    String customer = '';
    String email = '';
    String phone = '';

    void checkCustomer(dynamic val) {
      if (customer.isNotEmpty || val == null) return;
      if (val is String && val.trim().isNotEmpty) {
        customer = val.trim();
      } else if (val is Map) {
        final fn = val['firstname'] ?? val['firstName'] ?? '';
        final ln = val['lastname'] ?? val['lastName'] ?? '';
        final full = '$fn $ln'.trim();
        if (full.isNotEmpty) {
          customer = full;
        } else {
          final n = val['name'] ?? val['fullName'] ?? val['username'] ?? val['email'];
          if (n != null && n.toString().trim().isNotEmpty) {
            customer = n.toString().trim();
          }
        }
        if (email.isEmpty) email = val['email']?.toString() ?? '';
        if (phone.isEmpty) phone = val['phone']?.toString() ?? val['phoneNumber']?.toString() ?? '';
      }
    }

    checkCustomer(json['user']);
    checkCustomer(json['customer']);
    checkCustomer(json['buyer']);
    checkCustomer(json['shippingAddress']);

    if (customer.isEmpty) {
      customer = json['customerName']?.toString() ?? 'Customer';
    }

    // Customer Type badge: SELF vs CLIENT
    String customerType = 'SELF';
    final rawType = (json['orderFor'] ?? json['orderType'] ?? json['type'] ?? json['clientType'] ?? json['customerType'] ?? json['buyerType'])?.toString().toUpperCase();
    if (rawType != null) {
      if (rawType.contains('CLIENT')) {
        customerType = 'CLIENT';
      } else if (rawType.contains('SELF')) {
        customerType = 'SELF';
      }
    } else if (json['isSelf'] == false || json['isClient'] == true || json['isClientOrder'] == true) {
      customerType = 'CLIENT';
    }

    // Shipping Address formatting
    String addressStr = '';
    if (json['shippingAddress'] is Map) {
      final sa = json['shippingAddress'] as Map;
      final parts = [
        sa['addressLine1'] ?? sa['address'] ?? sa['street'],
        sa['addressLine2'],
        sa['city'],
        sa['state'],
        sa['postalCode'] ?? sa['zipCode'],
        sa['country'],
      ].where((e) => e != null && e.toString().trim().isNotEmpty).map((e) => e.toString().trim()).toList();
      addressStr = parts.join(', ');
    }

    // Parse order items
    final List<OrderItemModel> parsedItems = [];
    final rawItemList = json['items'] ?? json['orderItems'] ?? json['products'] ?? json['orderProducts'] ?? json['cartItems'];
    if (rawItemList is List) {
      for (final itm in rawItemList) {
        if (itm is Map) {
          parsedItems.add(OrderItemModel.fromJson(Map<String, dynamic>.from(itm)));
        }
      }
    }

    // Vendor / Store Owner Name (SA)
    String vendor = '';
    void checkVendor(dynamic val) {
      if (vendor.isNotEmpty || val == null) return;
      if (val is String && val.trim().isNotEmpty) {
        vendor = val.trim();
      } else if (val is Map) {
        final n = val['storeName'] ?? val['name'] ?? val['fullName'] ?? val['ownerName'] ?? val['email'];
        if (n != null && n.toString().trim().isNotEmpty) {
          vendor = n.toString().trim();
        }
      }
    }

    checkVendor(json['storeOwner']);
    checkVendor(json['store']);
    checkVendor(json['seller']);
    checkVendor(json['vendor']);
    checkVendor(json['reseller']);
    if (parsedItems.isNotEmpty && parsedItems.first.vendorName != null) {
      checkVendor(parsedItems.first.vendorName);
    }
    if (json['items'] is List && (json['items'] as List).isNotEmpty) {
      final firstItem = json['items'][0];
      if (firstItem is Map) {
        checkVendor(firstItem['seller']);
        checkVendor(firstItem['vendor']);
        checkVendor(firstItem['store']);
        checkVendor(firstItem['storeOwner']);
      }
    }
    if (vendor.isEmpty) vendor = 'Store Owner';

    // Product Title & Image
    String productName = 'Product';
    String? productImg;
    if (parsedItems.isNotEmpty) {
      productName = parsedItems.first.name;
      productImg = parsedItems.first.imageUrl;
    } else if (json['productName'] != null) {
      productName = json['productName'].toString();
    } else if (json['title'] != null) {
      productName = json['title'].toString();
    }

    // Calculate total count
    int totalItems = 0;
    if (parsedItems.isNotEmpty) {
      totalItems = parsedItems.fold(0, (sum, i) => sum + (i.quantity > 0 ? i.quantity : 1));
    } else {
      final rawCount = json['itemCount'] ?? json['totalItems'] ?? json['totalQuantity'] ?? json['totalQty'] ?? json['quantity'] ?? json['count'];
      if (rawCount != null) {
        totalItems = (rawCount is num) ? (rawCount as num).toInt() : int.tryParse(rawCount.toString()) ?? 1;
      } else {
        totalItems = 1;
      }
    }

    // Date / Timeline
    DateTime? dt;
    final rawDate = json['createdAt'] ?? json['date'] ?? json['orderDate'] ?? json['timeline'];
    if (rawDate != null) {
      dt = DateTime.tryParse(rawDate.toString());
    }

    String timelineStr = '';
    if (dt != null) {
      // In website: "SEP 04, 2026 • 11:39 AM"
      timelineStr = DateFormat('MMM dd, yyyy • hh:mm a').format(dt.toLocal()).toUpperCase();
    } else if (json['timeline'] != null && json['timeline'].toString().isNotEmpty) {
      timelineStr = json['timeline'].toString().toUpperCase();
    } else {
      timelineStr = DateFormat('MMM dd, yyyy • hh:mm a').format(DateTime.now()).toUpperCase();
    }

    // 5-character ID (matching website e.g. TQLTD, NOJR5, IGA9R)
    String rawId = json['_id']?.toString() ?? json['id']?.toString() ?? '';
    String orderNum = json['orderNumber']?.toString() ?? json['customId']?.toString() ?? json['orderId']?.toString() ?? '';
    String shortId = orderNum.isNotEmpty
        ? orderNum.toUpperCase()
        : (rawId.length >= 5 ? rawId.substring(rawId.length - 5).toUpperCase() : rawId.toUpperCase());
    if (shortId.isEmpty) shortId = 'ORD01';

    // Revenue
    double rev = 0.0;
    final rawRev = json['totalAmount'] ?? json['subtotal'] ?? json['grandTotal'] ?? json['total'] ?? json['revenue'] ?? json['amount'];
    if (rawRev != null) {
      rev = (rawRev is num) ? rawRev.toDouble() : double.tryParse(rawRev.toString()) ?? 0.0;
    }

    // Payment Info
    String payMethod = 'COD';
    String payStatus = 'Pending';
    if (json['paymentMethod'] != null) {
      payMethod = json['paymentMethod'].toString().toUpperCase();
    } else if (json['paymentInfo'] is Map && json['paymentInfo']['method'] != null) {
      payMethod = json['paymentInfo']['method'].toString().toUpperCase();
    }

    if (json['paymentStatus'] != null) {
      payStatus = json['paymentStatus'].toString();
    } else if (json['paymentInfo'] is Map && json['paymentInfo']['status'] != null) {
      payStatus = json['paymentInfo']['status'].toString();
    }

    return OrderModel(
      id: shortId,
      rawId: rawId,
      productName: productName,
      productImageUrl: productImg,
      itemCount: totalItems,
      customerName: customer,
      customerType: customerType,
      customerEmail: email,
      customerPhone: phone,
      vendorName: vendor,
      vendorRole: 'Store Owner',
      timeline: timelineStr,
      createdAt: dt,
      revenue: rev,
      status: parseStatus(json['status']?.toString()),
      paymentMethod: payMethod,
      paymentStatus: payStatus,
      shippingAddressText: addressStr,
      items: parsedItems,
    );
  }
}
