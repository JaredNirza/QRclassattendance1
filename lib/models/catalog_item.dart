import 'package:cloud_firestore/cloud_firestore.dart';

class CatalogItem {
  final String id;
  final String title;
  final String category;
  final String description;
  final bool isActive;
  final double price;
  final String image;

  CatalogItem({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    this.isActive = true,
    this.price = 0.0,
    this.image = '',
  });

  CatalogItem copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    bool? isActive,
    double? price,
    String? image,
  }) {
    return CatalogItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      price: price ?? this.price,
      image: image ?? this.image,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'category': category,
    'description': description,
    'isActive': isActive,
    'price': price,
    'image': image,
  };

  factory CatalogItem.fromMap(Map<String, dynamic> map, [String? docId]) {
    return CatalogItem(
      id: (map['id']?.toString() ?? docId ?? '').trim(),
      title: map['title']?.toString() ?? '',
      category: map['category']?.toString() ?? 'General',
      description: map['description']?.toString() ?? '',
      isActive: map['isActive'] == null ? true : (map['isActive'] == true),
      price: map['price'] != null
          ? double.tryParse(map['price'].toString()) ?? 0.0
          : 0.0,
      image: map['image']?.toString() ?? '',
    );
  }

  factory CatalogItem.fromJson(Map<String, dynamic> json) {
    return CatalogItem.fromMap(json);
  }

  factory CatalogItem.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    return CatalogItem.fromMap(doc.data() ?? {}, doc.id);
  }
}

