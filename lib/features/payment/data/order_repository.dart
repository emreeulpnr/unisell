import 'package:supabase_flutter/supabase_flutter.dart';
import '../domain/models/order_model.dart';

class OrderRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Creates a new order in 'pending_payment' or 'escrow' state.
  /// Ideally, we create it in 'pending', then update to 'escrow' after success.
  Future<OrderModel> createOrder({
    required String buyerId,
    required String sellerId,
    required String productId,
    required double amount,
  }) async {
    final response = await _client
        .from('orders')
        .insert({
          'buyer_id': buyerId,
          'seller_id': sellerId,
          'product_id': productId,
          'amount': amount,
          'status': OrderStatus
              .escrow
              .toSupabaseString, // Skipping pending for simplicity in mock
        })
        .select()
        .single();

    return OrderModel.fromJson(response);
  }

  /// Fetches orders for the current user (as buyer).
  Future<List<OrderModel>> getBuyerOrders() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return [];

    final response = await _client
        .from('orders')
        .select('*, products(title, image_url)')
        .eq('buyer_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((e) => OrderModel.fromJson(e)).toList();
  }

  /// Updates order status (e.g., to completed).
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    await _client
        .from('orders')
        .update({'status': status.toSupabaseString})
        .eq('id', orderId);
  }
}
