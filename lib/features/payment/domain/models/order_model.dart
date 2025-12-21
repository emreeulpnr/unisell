enum OrderStatus {
  pendingPayment,
  escrow,
  completed,
  cancelled;

  String get toSupabaseString {
    switch (this) {
      case OrderStatus.pendingPayment:
        return 'pending_payment';
      case OrderStatus.escrow:
        return 'escrow';
      case OrderStatus.completed:
        return 'completed';
      case OrderStatus.cancelled:
        return 'cancelled';
    }
  }

  static OrderStatus fromSupabaseString(String status) {
    switch (status) {
      case 'pending_payment':
        return OrderStatus.pendingPayment;
      case 'escrow':
        return OrderStatus.escrow;
      case 'completed':
        return OrderStatus.completed;
      case 'cancelled':
        return OrderStatus.cancelled;
      default:
        return OrderStatus.pendingPayment;
    }
  }
}

class OrderModel {
  final String id;
  final String buyerId;
  final String sellerId;
  final String productId;
  final double amount;
  final OrderStatus status;
  final DateTime createdAt;

  // Optional: detailed product info for UI if joined
  final String? productName;
  final String? productImage;

  OrderModel({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.productId,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.productName,
    this.productImage,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      buyerId: json['buyer_id'] as String,
      sellerId: json['seller_id'] as String,
      productId: json['product_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: OrderStatus.fromSupabaseString(json['status'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      // Handling joined product data if available
      productName: json['products'] != null ? json['products']['title'] : null,
      productImage: json['products'] != null
          ? json['products']['image_url']
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'buyer_id': buyerId,
      'seller_id': sellerId,
      'product_id': productId,
      'amount': amount,
      'status': status.toSupabaseString,
    };
  }
}
