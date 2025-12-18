import 'package:flutter/material.dart';

class Product {
  final String id;
  final String title;
  final String price;
  final String imageUrl;
  final String university;
  final String category; // "Ders Notları", "Ders Kitapları", etc.
  final String? description;
  final String? sellerName;
  final String? localImagePath;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.imageUrl,
    required this.university,
    required this.category,
    this.description,
    this.sellerName,
    this.localImagePath,
  });
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String,
      title: json['title'] as String,
      price: json['price'] as String,
      imageUrl: json['image_url'] as String? ?? '',
      university: json['university'] as String,
      category: json['category'] as String,
      description: json['description'] as String?,
      sellerName: json['profiles']?['full_name'] as String?, // Joined query
      localImagePath: null, // Local path is only for upload time
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'price': price,
      'image_url': imageUrl,
      'university': university,
      'category': category,
      'description': description,
      // 'seller_id': ... handled by supabase auth on insert
    };
  }
}

// Mock Data
final ValueNotifier<List<Product>> productsNotifier = ValueNotifier([
  const Product(
    id: '1',
    title: 'Calculus 1 (James Stewart)',
    price: '₺150',
    university: 'İTÜ - Maslak',
    category: 'Ders Kitapları',
    imageUrl:
        'https://m.media-amazon.com/images/I/71ai6WkK4aL._AC_UF1000,1000_QL80_.jpg',
  ),
  const Product(
    id: '2',
    title: 'Physics 2 Notları (Temiz)',
    price: '₺50',
    university: 'Koç Üniversitesi',
    category: 'Ders Notları',
    imageUrl: '',
    description:
        'Vize ve final için çıkmış sorular ve çözümleri içerir. El yazısı okunaklı.',
    sellerName: 'Ali Y.',
  ),
  const Product(
    id: '3',
    title: 'Makine Mühendisliği Giriş',
    price: '₺200',
    university: 'ODTÜ',
    category: 'Ders Kitapları',
    imageUrl: '',
  ),
  const Product(
    id: '4',
    title: 'Linear Algebra Soru Bankası',
    price: '₺80',
    university: 'YTÜ',
    category: 'Ders Notları',
    imageUrl: '',
    description: 'Sadece sorular var, çözümler yok.',
    sellerName: 'Ayşe K.',
  ),
  const Product(
    id: '5',
    title: 'iPhone 11 (64GB)',
    price: '₺12.000',
    university: 'Boğaziçi',
    category: 'Elektronik',
    imageUrl: '',
  ),
  const Product(
    id: '6',
    title: 'Data Structures Notları (C++)',
    price: '₺40',
    university: 'İTÜ',
    category: 'Ders Notları',
    imageUrl: '',
    sellerName: 'Mehmet',
  ),
]);
