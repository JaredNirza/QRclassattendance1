class ServiceCatalogItem {
  final String id;
  final String name;
  final String category;
  final double price;
  final String description;

  const ServiceCatalogItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
  });

  factory ServiceCatalogItem.fromJson(Map<String, dynamic> json) {
    return ServiceCatalogItem(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? 'General',
      price: (json['price'] is num)
          ? (json['price'] as num).toDouble()
          : double.tryParse(json['price']?.toString() ?? '') ?? 0.0,
      description: json['description']?.toString() ?? '',
    );
  }
}
