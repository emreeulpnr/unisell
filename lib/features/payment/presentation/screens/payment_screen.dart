import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../marketplace/domain/product_model.dart';
import '../../data/order_repository.dart';
import '../../data/payment_service.dart';
import 'buyer_orders_screen.dart';

class PaymentScreen extends StatefulWidget {
  final Product product;

  const PaymentScreen({super.key, required this.product});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _cardController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  final _paymentService = PaymentService();
  final _orderRepository = OrderRepository();

  bool _isLoading = false;

  Future<void> _processPayment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // 1. Process Mock Payment
      final success = await _paymentService.processPayment(
        cardHolderName: _nameController.text,
        cardNumber: _cardController.text,
        expiryDate: _expiryController.text,
        cvv: _cvvController.text,
        amount: _parsePrice(widget.product.price),
      );

      if (!success) {
        throw Exception(
          "Ödeme işlemi başarısız oldu. Lütfen bilgileri kontrol edin.",
        );
      }

      // 2. Create Order in Supabase
      final userId = Supabase.instance.client.auth.currentUser!.id;
      // Note: In a real app, we'd validte seller_id presence.
      // For this mock, relying on it being there or using a fallback if null (shouldn't be in this flow)

      // We need to fetch seller_id properly if not in Product model fully (impl depends on data)
      // Assuming product.sellerName is display only, but we need ID.
      // For this Demo, we will fetch the product again to get owner_id or just proceed if we can't.
      // Actually, standard setup puts `user_id` on products table. Let's assume there is a `user_id` column on product.

      // QUICK FIX for the demo: Fetch the product owner ID from Supabase if not in local model
      // Or just cheat and use current user as seller if it's a test? No, distinct users needed.
      // Let's query the product specifically to get the owner.
      final productData = await Supabase.instance.client
          .from('products')
          .select('user_id') // standard supabase column usually
          .eq('id', widget.product.id)
          .single();

      final sellerId = productData['user_id'] as String;

      await _orderRepository.createOrder(
        buyerId: userId,
        sellerId: sellerId,
        productId: widget.product.id,
        amount: _parsePrice(widget.product.price),
      );

      if (!mounted) return;

      // 3. Success Feedback
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Ödeme başarılı! Para havuz hesabına alındı."),
          backgroundColor: Colors.green,
        ),
      );

      // 4. Navigate to Orders
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const BuyerOrdersScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  double _parsePrice(String price) {
    // Basic parser for "₺150" or "150 TL"
    final cleaned = price.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50], // Light background
      appBar: AppBar(
        title: const Text("Güvenli Ödeme"),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Product Summary Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(12),
                        image: widget.product.imageUrl.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(widget.product.imageUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: widget.product.imageUrl.isEmpty
                          ? const Icon(Icons.shopping_bag, color: Colors.grey)
                          : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.product.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.product.price,
                            style: const TextStyle(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              const Text(
                "Kart Bilgileri",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              // Card Form
              TextFormField(
                controller: _nameController,
                decoration: _inputDecoration("Kart Üzerindeki İsim"),
                validator: (v) => v!.isEmpty ? "Lütfen isim giriniz" : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cardController,
                decoration: _inputDecoration(
                  "Kart Numarası",
                  icon: Icons.credit_card,
                ),
                keyboardType: TextInputType.number,
                maxLength: 19,
                validator: (v) =>
                    v!.length < 16 ? "Geçersiz kart numarası" : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expiryController,
                      decoration: _inputDecoration("Ay/Yıl (MM/YY)"),
                      keyboardType: TextInputType.datetime,
                      validator: (v) => v!.isEmpty ? "Gerekli" : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _cvvController,
                      decoration: _inputDecoration("CVV"),
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 3,
                      validator: (v) => v!.length < 3 ? "Gerekli" : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Info Note
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: Colors.blue),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Ödemeniz onayınız olmadan satıcıya aktarılmaz. 'Güvenli Ödeme' kapsamında para havuzda tutulur.",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blueAccent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Pay Button
              ElevatedButton(
                onPressed: _isLoading ? null : _processPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        "Ödemeyi Tamamla",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: icon != null ? Icon(icon, color: Colors.grey) : null,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
}
