import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/configs/theme/app_colors.dart';
import '../models/catalog_item.dart';
import '../providers/catalog_provider.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _showRawJson = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddDialog(BuildContext context) {
    final titleController = TextEditingController();
    final categoryController = TextEditingController(text: 'Student Services');
    final descController = TextEditingController();
    final priceController = TextEditingController(text: '0.00');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Add Service Catalog Item',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDialogLabel('Item Title'),
              TextField(
                controller: titleController,
                style: const TextStyle(color: AppColors.textDark),
                decoration: _dialogInputDeco('e.g., RFID Card Re-issuance'),
              ),
              const SizedBox(height: 12),
              _buildDialogLabel('Category'),
              TextField(
                controller: categoryController,
                style: const TextStyle(color: AppColors.textDark),
                decoration: _dialogInputDeco('e.g., Student Services, Apparel'),
              ),
              const SizedBox(height: 12),
              _buildDialogLabel('Price (PHP)'),
              TextField(
                controller: priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: AppColors.textDark),
                decoration: _dialogInputDeco('150.00'),
              ),
              const SizedBox(height: 12),
              _buildDialogLabel('Description'),
              TextField(
                controller: descController,
                maxLines: 3,
                style: const TextStyle(color: AppColors.textDark),
                decoration: _dialogInputDeco('Details about this service...'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryButton,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () async {
              if (titleController.text.trim().isEmpty) return;
              Navigator.pop(ctx);

              final newItem = CatalogItem(
                id: 'srv-${DateTime.now().millisecondsSinceEpoch}',
                title: titleController.text.trim(),
                category: categoryController.text.trim().isEmpty
                    ? 'General'
                    : categoryController.text.trim(),
                description: descController.text.trim(),
                price: double.tryParse(priceController.text.trim()) ?? 0.0,
                isActive: true,
              );

              final provider = Provider.of<CatalogProvider>(context, listen: false);
              await provider.addItem(newItem);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Added "${newItem.title}" to Service Catalog.'),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            child: const Text('Add Service', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.primaryButton,
        ),
      ),
    );
  }

  InputDecoration _dialogInputDeco(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textSubtle, fontSize: 13),
      filled: true,
      fillColor: AppColors.primaryBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.pastelLilac),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.pastelLilac),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryButton, width: 1.8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'CITE Service Catalog',
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _showRawJson ? Icons.view_agenda_rounded : Icons.code_rounded,
              color: AppColors.primaryButton,
            ),
            tooltip: _showRawJson ? 'View Catalog Cards' : 'View REST API JSON',
            onPressed: () {
              setState(() {
                _showRawJson = !_showRawJson;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.primaryButton),
            tooltip: 'Add Service',
            onPressed: () => _showAddDialog(context),
          ),
        ],
      ),
      body: Consumer<CatalogProvider>(
        builder: (context, provider, child) {
          return RefreshIndicator(
            color: AppColors.primaryButton,
            backgroundColor: Colors.white,
            onRefresh: () => provider.loadCatalog(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Status bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: const BoxDecoration(
                    color: AppColors.cardContainer,
                    border: Border(
                      bottom: BorderSide(color: AppColors.pastelLilac),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: provider.isLoading ? AppColors.warning : AppColors.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          provider.lastActionStatus,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.cardPastel,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${provider.filteredItems.length} items',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.primaryButton,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Search Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => provider.setSearchQuery(val),
                    style: const TextStyle(color: AppColors.textDark),
                    decoration: InputDecoration(
                      hintText: 'Search catalog items or services...',
                      hintStyle: const TextStyle(
                        color: AppColors.textSubtle,
                        fontSize: 14,
                      ),
                      prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, color: AppColors.textMuted, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                provider.setSearchQuery('');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.cardContainer,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.pastelLilac),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.pastelLilac),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: AppColors.primaryButton, width: 1.8),
                      ),
                    ),
                  ),
                ),

                // Category Chips
                SizedBox(
                  height: 42,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    itemCount: provider.categories.length,
                    itemBuilder: (ctx, idx) {
                      final cat = provider.categories[idx];
                      final isSelected = provider.selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            cat,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isSelected ? Colors.white : AppColors.textDark,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.primaryButton,
                          backgroundColor: AppColors.cardContainer,
                          side: BorderSide(
                            color: isSelected ? AppColors.primaryButton : AppColors.pastelLilac,
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          onSelected: (_) => provider.setCategory(cat),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 8),

                // Body content: Raw JSON or Cards list
                Expanded(
                  child: _showRawJson
                      ? _buildJsonViewer(provider)
                      : _buildCatalogList(provider),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildJsonViewer(CatalogProvider provider) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF261D33),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.pastelLilac),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'REST API Response (JSON)',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  color: AppColors.secondaryAccent,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, size: 18, color: Colors.white70),
                tooltip: 'Re-fetch API',
                onPressed: () => provider.loadCatalog(),
              ),
            ],
          ),
          const Divider(color: Colors.white12),
          Expanded(
            child: SingleChildScrollView(
              child: SelectableText(
                provider.rawJsonResponse.isNotEmpty
                    ? provider.rawJsonResponse
                    : 'No API payload loaded yet.',
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: Color(0xFFA8E6CF),
                  height: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCatalogList(CatalogProvider provider) {
    if (provider.isLoading && provider.items.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primaryButton),
      );
    }

    final items = provider.filteredItems;
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.storefront_outlined, size: 54, color: AppColors.pastelLilac),
            const SizedBox(height: 12),
            const Text(
              'No catalog items match your search.',
              style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => provider.loadCatalog(),
              child: const Text('Reload API Data', style: TextStyle(color: AppColors.primaryButton)),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: items.length,
      itemBuilder: (ctx, idx) {
        final item = items[idx];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.cardContainer,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: item.isActive
                  ? AppColors.primaryButton.withValues(alpha: 0.3)
                  : AppColors.pastelLilac,
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryButton.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Item thumbnail or icon
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.cardPastel,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: item.image.isNotEmpty
                          ? Image.network(
                              item.image,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) => const Icon(
                                Icons.inventory_2_rounded,
                                color: AppColors.primaryButton,
                              ),
                            )
                          : const Icon(
                              Icons.inventory_2_rounded,
                              color: AppColors.primaryButton,
                            ),
                    ),
                    const SizedBox(width: 14),

                    // Title & Category
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textDark,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.cardPastel,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              item.category,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.primaryButton,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Active Status Switch Indicator
                    GestureDetector(
                      onTap: () => provider.toggleItemActive(item.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: item.isActive ? AppColors.successPastel : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: item.isActive ? AppColors.success : Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: item.isActive ? AppColors.success : Colors.grey.shade400,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              item.isActive ? 'ACTIVE' : 'INACTIVE',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: item.isActive ? AppColors.success : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    height: 1.35,
                  ),
                ),
                if (item.price > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    'PHP ${item.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryButton,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
