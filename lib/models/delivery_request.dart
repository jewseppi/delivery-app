enum DeliveryStatus {
  pending,
  assigned,
  pickedUp,
  delivered,
  cancelled,
}

class DeliveryRequest {
  final String id;
  final String orderNumber;
  final String restaurantId;
  final String restaurantName;
  final String customerName;
  final String customerPhone;
  final String customerAddress;
  final List<OrderItem> items;
  final double totalAmount;
  final double deliveryFee;
  final int applicationsCount;
  final DeliveryStatus status;
  final DateTime createdAt;
  final DateTime? assignedAt;
  final DateTime? pickedUpAt;
  final DateTime? deliveredAt;
  final String? driverId;
  final String? driverName;
  final String? notes;

  DeliveryRequest({
    required this.id,
    required this.orderNumber,
    required this.restaurantId,
    required this.restaurantName,
    required this.customerName,
    required this.customerPhone,
    required this.customerAddress,
    required this.items,
    required this.totalAmount,
    required this.deliveryFee,
    this.applicationsCount = 0,
    required this.status,
    required this.createdAt,
    this.assignedAt,
    this.pickedUpAt,
    this.deliveredAt,
    this.driverId,
    this.driverName,
    this.notes,
  });

  factory DeliveryRequest.fromJson(Map<String, dynamic> json) {
    return DeliveryRequest(
      id: json['id']?.toString() ?? '',
      orderNumber: json['order_number']?.toString() ?? json['orderNumber']?.toString() ?? '',
      restaurantId: json['restaurant_id']?.toString() ?? '',
      restaurantName: json['restaurant_name']?.toString() ?? '',
      customerName: json['customer_name']?.toString() ?? '',
      customerPhone: json['customer_phone']?.toString() ?? '',
      customerAddress: json['customer_address']?.toString() ?? '',
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => OrderItem.fromJson(item))
          .toList() ?? [],
      totalAmount: _parseDouble(json['total_amount']),
      deliveryFee: _parseDouble(json['delivery_fee']),
      applicationsCount: _parseInt(json['applications_count']),
      status: _parseDeliveryStatus(json['status']),
      createdAt: _parseDateTime(json['created_at']),
      assignedAt: _parseDateTime(json['assigned_at']),
      pickedUpAt: _parseDateTime(json['picked_up_at']),
      deliveredAt: _parseDateTime(json['delivered_at']),
      driverId: json['driver_id']?.toString(),
      driverName: json['driver_name']?.toString(),
      notes: json['notes']?.toString(),
    );
  }

  // Helper method to safely parse doubles from various formats
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  // Helper method to safely parse integers
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  // Helper method to safely parse DateTime
  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value) ?? DateTime.now();
    }
    return DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'restaurant_id': restaurantId,
      'restaurant_name': restaurantName,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_address': customerAddress,
      'items': items.map((item) => item.toJson()).toList(),
      'total_amount': totalAmount,
      'delivery_fee': deliveryFee,
      'applications_count': applicationsCount,
      'status': status.name,
      'created_at': createdAt.toIso8601String(),
      'assigned_at': assignedAt?.toIso8601String(),
      'picked_up_at': pickedUpAt?.toIso8601String(),
      'delivered_at': deliveredAt?.toIso8601String(),
      'driver_id': driverId,
      'driver_name': driverName,
      'notes': notes,
    };
  }

  static DeliveryStatus _parseDeliveryStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return DeliveryStatus.pending;
      case 'assigned':
        return DeliveryStatus.assigned;
      case 'picked_up':
      case 'pickedup':
        return DeliveryStatus.pickedUp;
      case 'delivered':
        return DeliveryStatus.delivered;
      case 'cancelled':
        return DeliveryStatus.cancelled;
      default:
        return DeliveryStatus.pending;
    }
  }

  DeliveryRequest copyWith({
    String? id,
    String? orderNumber,
    String? restaurantId,
    String? restaurantName,
    String? customerName,
    String? customerPhone,
    String? customerAddress,
    List<OrderItem>? items,
    double? totalAmount,
    double? deliveryFee,
    int? applicationsCount,
    DeliveryStatus? status,
    DateTime? createdAt,
    DateTime? assignedAt,
    DateTime? pickedUpAt,
    DateTime? deliveredAt,
    String? driverId,
    String? driverName,
    String? notes,
  }) {
    return DeliveryRequest(
      id: id ?? this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      restaurantId: restaurantId ?? this.restaurantId,
      restaurantName: restaurantName ?? this.restaurantName,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerAddress: customerAddress ?? this.customerAddress,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      applicationsCount: applicationsCount ?? this.applicationsCount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      assignedAt: assignedAt ?? this.assignedAt,
      pickedUpAt: pickedUpAt ?? this.pickedUpAt,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      driverId: driverId ?? this.driverId,
      driverName: driverName ?? this.driverName,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() {
    return 'DeliveryRequest(id: $id, restaurantName: $restaurantName, customerName: $customerName, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DeliveryRequest && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class OrderItem {
  final String id;
  final String name;
  final int quantity;
  final double price;
  final String? notes;

  OrderItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.price,
    this.notes,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      quantity: DeliveryRequest._parseInt(json['quantity']),
      price: DeliveryRequest._parseDouble(json['price']),
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'price': price,
      'notes': notes,
    };
  }

  double get totalPrice => price * quantity;

  @override
  String toString() {
    return 'OrderItem(name: $name, quantity: $quantity, price: \$${price.toStringAsFixed(2)})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderItem && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}