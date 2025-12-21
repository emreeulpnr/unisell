import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'widgets/product_card.dart';
import 'note_detail_screen.dart';
import '../domain/product_model.dart';
import '../../payment/presentation/screens/buyer_orders_screen.dart';

class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  String _selectedCategory = "Tümü";
  final TextEditingController _searchController = TextEditingController();
  Future<List<Product>>? _productsFuture;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  void _fetchProducts() {
    setState(() {
      _productsFuture = Supabase.instance.client
          .from('products')
          .select('*, profiles(full_name)')
          .order('created_at', ascending: false)
          .withConverter<List<Product>>(
            (data) => List<Map<String, dynamic>>.from(
              data,
            ).map((x) => Product.fromJson(x)).toList(),
          );
    });
  }

  void _onCategorySelected(String category) {
    if (category == "Siparişlerim") {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const BuyerOrdersScreen()),
      );
      return;
    }
    setState(() {
      _selectedCategory = category;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor:
          Colors.transparent, // Keep transparent to blend if needed
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppTheme.primaryColor),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Icon(
                    Icons.grid_view_rounded,
                    color: Colors.white,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Kategoriler",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildDrawerItem("Tümü", Icons.apps),
                  _buildDrawerItem(
                    "Siparişlerim",
                    Icons.shopping_bag_outlined,
                  ), // Added
                  _buildDrawerItem("Ders Notları", Icons.description),
                  _buildDrawerItem("Ders Kitapları", Icons.menu_book),
                  _buildDrawerItem("Elektronik", Icons.devices),
                  _buildDrawerItem("Ev Eşyası", Icons.chair),
                ],
              ),
            ),
          ],
        ),
      ),
      body: CustomScrollView(
        slivers: [
          // 1. Creative Header (No AppBar)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Menu Button (Super Menu Trigger)
                      GestureDetector(
                        onTap: () => _scaffoldKey.currentState?.openDrawer(),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: const Icon(
                            Icons.menu_rounded,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Merhaba, Öğrenci 👋",
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 14,
                            ),
                          ),
                          const Text(
                            "Bugün ne arıyorsun?",
                            style: TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: const Icon(
                          Icons.notifications_outlined,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Search Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: AppTheme.primaryColor),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) => setState(() {}),
                            decoration: InputDecoration(
                              hintText: "Kitap, not veya eşya ara...",
                              hintStyle: TextStyle(color: Colors.grey.shade400),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              isDense: true,
                            ),
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            child: Icon(
                              Icons.close,
                              color: Colors.grey.shade400,
                              size: 20,
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.tune,
                              color: AppTheme.primaryColor,
                              size: 20,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Categories
          SliverToBoxAdapter(
            child: SizedBox(
              height: 60,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                children: [
                  _CategoryPill(
                    label: "Tümü",
                    isSelected: _selectedCategory == "Tümü",
                    onTap: () => _onCategorySelected("Tümü"),
                  ),
                  _CategoryPill(
                    label: "Ders Kitapları",
                    isSelected: _selectedCategory == "Ders Kitapları",
                    onTap: () => _onCategorySelected("Ders Kitapları"),
                  ),
                  _CategoryPill(
                    label: "Elektronik",
                    isSelected: _selectedCategory == "Elektronik",
                    onTap: () => _onCategorySelected("Elektronik"),
                  ),
                  _CategoryPill(
                    label: "Ders Notları",
                    isSelected: _selectedCategory == "Ders Notları",
                    onTap: () => _onCategorySelected("Ders Notları"),
                  ),
                  _CategoryPill(
                    label: "Ev Eşyası",
                    isSelected: _selectedCategory == "Ev Eşyası",
                    onTap: () => _onCategorySelected("Ev Eşyası"),
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // 3. Grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            sliver: FutureBuilder<List<Product>>(
              future: _productsFuture ??= Supabase.instance.client
                  .from('products')
                  .select('*, profiles(full_name)')
                  .order('created_at', ascending: false)
                  .withConverter<List<Product>>(
                    (data) => List<Map<String, dynamic>>.from(
                      data,
                    ).map((x) => Product.fromJson(x)).toList(),
                  ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SliverToBoxAdapter(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return SliverToBoxAdapter(
                    child: Center(child: Text('Hata: ${snapshot.error}')),
                  );
                }

                final products = snapshot.data ?? [];

                // Searching Logic
                final query = _searchController.text.toLowerCase().trim();
                final filteredProducts = products.where((p) {
                  final matchesCategory =
                      _selectedCategory == "Tümü" ||
                      p.category == _selectedCategory;

                  final matchesSearch =
                      query.isEmpty ||
                      (p.title.toLowerCase().contains(query)) ||
                      (p.description?.toLowerCase().contains(query) ?? false);

                  return matchesCategory && matchesSearch;
                }).toList();

                if (filteredProducts.isEmpty) {
                  return const SliverToBoxAdapter(
                    child: Center(child: Text('Henüz hiç ilan yok.')),
                  );
                }

                return SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 0.75,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final product = filteredProducts[index];
                    return ProductCard(
                      product: product,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                NoteDetailScreen(product: product),
                          ),
                        ).then((_) {
                          // Optionally refresh data but keep search?
                          // For now just setState
                          setState(() {
                            _fetchProducts(); // Refresh list on return in case of changes
                          });
                        });
                      },
                    );
                  }, childCount: filteredProducts.length),
                );
              },
            ),
          ),

          // Bottom Spacer
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(String title, IconData icon) {
    final isSelected = _selectedCategory == title;
    return ListTile(
      leading: Icon(
        icon,
        color: isSelected ? AppTheme.primaryColor : Colors.grey.shade600,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isSelected ? AppTheme.primaryColor : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
        ),
      ),
      selected: isSelected,
      selectedTileColor: AppTheme.primaryColor.withOpacity(0.1),
      onTap: () {
        _onCategorySelected(title);
        Navigator.pop(context); // Close drawer
      },
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  const _CategoryPill({
    required this.label,
    required this.isSelected,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey.shade200,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppTheme.primaryColor.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade600,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
