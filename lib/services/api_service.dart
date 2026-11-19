import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/catalog_item.dart';

class ApiService {
  static const String defaultApiUrl = 'https://fakestoreapi.com/products';

  String rawJsonResponse = '';

  final List<CatalogItem> _fallbackCatalog = [
    CatalogItem(
      id: 'item-001',
      title: 'CITE Department Official Lanyard & ID Card Case',
      category: 'Merchandise',
      description: 'Official school sublimation lanyard with clear RFID card protector.',
      price: 150.0,
      image: 'https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_.jpg',
      isActive: true,
    ),
    CatalogItem(
      id: 'item-002',
      title: 'CITE Department Official Polo Shirt',
      category: 'Apparel',
      description: 'Breathable honeycomb cotton with embroidered IT department seal.',
      price: 450.0,
      image: 'https://fakestoreapi.com/img/71-3HjGNDUL._AC_SY879._SX._UX._SY._UY_.jpg',
      isActive: true,
    ),
    CatalogItem(
      id: 'item-003',
      title: 'RFID Student Smart Card Replacement',
      category: 'Student Services',
      description: 'Digital smart card re-issuance with laboratory access synchronization.',
      price: 200.0,
      image: 'https://fakestoreapi.com/img/71li-ujtlUL._AC_UX679_.jpg',
      isActive: true,
    ),
    CatalogItem(
      id: 'item-004',
      title: 'Laboratory Locker Keycard Rental (Per Term)',
      category: 'Student Services',
      description: 'Semester locker rental keycard access for CITE computer laboratories.',
      price: 100.0,
      image: 'https://fakestoreapi.com/img/71YXzeOuslL._AC_UY879_.jpg',
      isActive: true,
    ),
    CatalogItem(
      id: 'item-005',
      title: 'CITE Tech Journal & Sticker Pack',
      category: 'Merchandise',
      description: 'Official CITE tech sticker bundle for laptops and dot-grid journal.',
      price: 120.0,
      image: 'https://fakestoreapi.com/img/61IBBVJvSDL._AC_SY879_.jpg',
      isActive: false,
    ),
  ];

  /// Fetches Service Catalog items via HTTP GET with offline mock JSON fallbacks
  Future<List<CatalogItem>> fetchCatalogItems({String? customUrl}) async {
    final url = customUrl ?? defaultApiUrl;

    try {
      final response = await http
          .get(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        rawJsonResponse = response.body;
        final dynamic decoded = jsonDecode(response.body);

        if (decoded is List) {
          return decoded.map((item) {
            final map = item as Map<String, dynamic>;
            return CatalogItem(
              id: map['id']?.toString() ?? '',
              title: map['title']?.toString() ?? 'Service Item',
              category: map['category']?.toString() ?? 'General',
              description: map['description']?.toString() ?? '',
              price: map['price'] != null
                  ? double.tryParse(map['price'].toString()) ?? 0.0
                  : 0.0,
              image: map['image']?.toString() ?? '',
              isActive: true,
            );
          }).toList();
        }
      }
      throw Exception('Server responded with status code ${response.statusCode}');
    } catch (e) {
      // Use fallback catalog
      rawJsonResponse = const JsonEncoder.withIndent('  ').convert(
        _fallbackCatalog.map((item) => item.toMap()).toList(),
      );
      return List<CatalogItem>.from(_fallbackCatalog);
    }
  }

  /// Adds a new catalog item via POST (with fallback)
  Future<CatalogItem> addCatalogItem(CatalogItem item, {String? customUrl}) async {
    final url = customUrl ?? defaultApiUrl;

    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(item.toMap()),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200 || response.statusCode == 201) {
        rawJsonResponse = response.body;
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        return CatalogItem.fromMap(decoded, item.id);
      }
    } catch (_) {}

    // Fallback locally
    final newItem = item.copyWith(
      id: 'srv-${DateTime.now().millisecondsSinceEpoch}',
    );
    _fallbackCatalog.insert(0, newItem);
    rawJsonResponse = const JsonEncoder.withIndent('  ').convert(newItem.toMap());
    return newItem;
  }
}

