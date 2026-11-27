import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'core/configs/theme/app_colors.dart';
import 'service_catalog_detail_screen.dart';
import 'service_catalog_model.dart';

class ServiceCatalogListScreen extends StatefulWidget {
  const ServiceCatalogListScreen({super.key});

  @override
  State<ServiceCatalogListScreen> createState() =>
      _ServiceCatalogListScreenState();
}

class _ServiceCatalogListScreenState extends State<ServiceCatalogListScreen> {
  static const String _catalogUrl =
      'https://raw.githubusercontent.com/JaredNirza/QRclassattendance1/main/assets/data/service_catalog.json';
  static const String _localAssetPath = 'assets/data/service_catalog.json';

  late Future<List<ServiceCatalogItem>> _catalogFuture;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _catalogFuture = _fetchCatalogItems();
  }

  Future<List<ServiceCatalogItem>> _fetchCatalogItems() async {
    String jsonString;

    try {
      final response = await http
          .get(Uri.parse(_catalogUrl))
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        jsonString = response.body;
      } else {
        jsonString = await rootBundle.loadString(_localAssetPath);
      }
    } catch (_) {
      // Fall back to the bundled JSON asset when offline or before remote sync.
      jsonString = await rootBundle.loadString(_localAssetPath);
    }

    final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;
    return decoded
        .map((item) => ServiceCatalogItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  void _reloadCatalog() {
    setState(() {
      _selectedCategory = 'All';
      _catalogFuture = _fetchCatalogItems();
    });
  }

  void _openDetails(ServiceCatalogItem item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServiceCatalogDetailScreen(item: item),
      ),
    );
  }

  String _formatPrice(double price) {
    return price <= 0 ? 'Free' : 'PHP ${price.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        title: const Text('ServiceCatalog'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh Catalog',
            onPressed: _reloadCatalog,
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<ServiceCatalogItem>>(
          future: _catalogFuture,
          builder: (context, snapshot) {
            // 1. Loading State
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.primaryButton),
                    SizedBox(height: 14),
                    Text(
                      'Loading ServiceCatalog...',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            }

            // 2. Error State with Retry
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 52,
                        color: AppColors.danger,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Failed to load ServiceCatalog',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton.icon(
                        onPressed: _reloadCatalog,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryButton,
                          foregroundColor: AppColors.textWhite,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // 3. Empty State
            final items = snapshot.data ?? [];
            if (items.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 52,
                      color: AppColors.textSubtle,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'No services available.',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _reloadCatalog,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Reload'),
                    ),
                  ],
                ),
              );
            }

            // 4. Loaded State with Category Filter & Card ListView
            final categories = <String>{
              'All',
              ...items.map((item) => item.category),
            }.toList();

            final visibleItems = _selectedCategory == 'All'
                ? items
                : items
                    .where((item) => item.category == _selectedCategory)
                    .toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Category Filter Bar
                SizedBox(
                  height: 48,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    itemCount: categories.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = _selectedCategory == category;
                      return ChoiceChip(
                        label: Text(
                          category,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSelected
                                ? AppColors.textWhite
                                : AppColors.textDark,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.primaryButton,
                        backgroundColor: AppColors.cardContainer,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.primaryButton
                              : AppColors.pastelLilac,
                        ),
                        onSelected: (_) {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                      );
                    },
                  ),
                ),

                // Card List
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    itemCount: visibleItems.length,
                    itemBuilder: (context, index) {
                      final item = visibleItems[index];
                      return Card(
                        color: AppColors.cardContainer,
                        margin: const EdgeInsets.only(bottom: 14),
                        elevation: 2,
                        shadowColor:
                            AppColors.primaryButton.withValues(alpha: 0.10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                          side: const BorderSide(
                            color: AppColors.pastelLilac,
                            width: 1.2,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => _openDetails(item),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardPastel,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        item.category,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryButton,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      _formatPrice(item.price),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: item.price <= 0
                                            ? AppColors.success
                                            : AppColors.primaryButton,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textDark,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  item.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.textMuted,
                                    height: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      item.id,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSubtle,
                                      ),
                                    ),
                                    ElevatedButton.icon(
                                      onPressed: () => _openDetails(item),
                                      icon: const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 16,
                                      ),
                                      label: const Text(
                                        'View Details',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            AppColors.primaryButton,
                                        foregroundColor: AppColors.textWhite,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
