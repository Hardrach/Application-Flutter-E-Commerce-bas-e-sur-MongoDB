import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../../../providers/product_provider.dart';
import '../../../services/api_service.dart';
import 'package:provider/provider.dart';
import '../../../widgets/common/magic_card.dart';
import '../../../l10n/generated/app_localizations.dart';

class ProductManagementScreen extends StatefulWidget {
  final bool showLowStock;

  const ProductManagementScreen({super.key, this.showLowStock = false});

  @override
  _ProductManagementScreenState createState() =>
      _ProductManagementScreenState();
}

class _ProductManagementScreenState extends State<ProductManagementScreen> {
  String _searchQuery = '';
  String _sortBy = 'Name (A-Z)';
  bool _showLowStock = false;
  // ignore: unused_field
  RangeValues _priceRange = const RangeValues(0, 1000);

  @override
  void initState() {
    super.initState();
    _showLowStock = widget.showLowStock;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshProducts();
    });
  }

  Future<void> _refreshProducts() async {
    await Provider.of<ProductProvider>(
      context,
      listen: false,
    ).fetchAndSetProducts();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        image: isDark ? null : const DecorationImage(
           image: AssetImage('assets/images/bg_pattern.png'), // Placeholder or just use color
           fit: BoxFit.cover,
           opacity: 0.05,
        ),
      ),
      child: Scaffold(
        backgroundColor: isDark ? Theme.of(context).scaffoldBackgroundColor : Colors.transparent, // Allow gradient to show or use theme
        appBar: AppBar(
          title: Text(AppLocalizations.of(context)!.productManagement),
          backgroundColor: Colors.transparent, 
          elevation: 0,
          foregroundColor: Theme.of(context).textTheme.titleLarge?.color,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.of(context).pushReplacementNamed('/admin');
            },
          ),
        ),
        body: Consumer<ProductProvider>(
          builder: (context, productProvider, child) {
            if (productProvider.isLoading) {
               return const Center(child: CircularProgressIndicator());
            }

          // --- FILTERING & SORTING LOGIC ---
          var filteredProducts = productProvider.products.where((p) {
            if (_searchQuery.isNotEmpty && 
                !p.title.toLowerCase().contains(_searchQuery.toLowerCase())) {
              return false;
            }
            if (_showLowStock) {
               if (p.title == 'Unknown' || p.title == 'Unknown Product') return false;
               if ((p.totalQuantity ?? 0) == 0) return false;
               if ((p.totalQuantity ?? 0) >= 5) return false;
            }
            return true;
          }).toList();

          filteredProducts.sort((a, b) {
            switch (_sortBy) {
              case 'Name (A-Z)':
                return a.title.compareTo(b.title);
              case 'Name (Z-A)':
                return b.title.compareTo(a.title);
              case 'Price (Low-High)':
                return a.price.compareTo(b.price);
              case 'Price (High-Low)':
                return b.price.compareTo(a.price);
              default:
                return 0;
            }
          });
          // -------------------------------

          return Column(
            children: [
              // --- SEARCH & FILTER BAR ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(context)!.searchProducts,
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: isDark ? Colors.grey[800] : Colors.grey[100],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Filter Button
                    PopupMenuButton<String>(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      color: Theme.of(context).cardColor,
                      icon: Container(
                        padding: const EdgeInsets.all(10),
                         decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary, // Adaptive color
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.tune, color: Theme.of(context).colorScheme.onPrimary),
                      ),
                      onSelected: (value) {
                        setState(() {
                          if (value == 'Toggle Low Stock') {
                            _showLowStock = !_showLowStock;
                          } else {
                            _sortBy = value;
                          }
                        });
                      },
                      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                         PopupMenuItem<String>(
                          enabled: false,
                          child: Text(AppLocalizations.of(context)!.sortBy, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        _buildSortItem('Name (A-Z)', AppLocalizations.of(context)!.nameAZ, Icons.sort_by_alpha),
                        _buildSortItem('Name (Z-A)', AppLocalizations.of(context)!.nameZA, Icons.sort_by_alpha),
                        _buildSortItem('Price (Low-High)', AppLocalizations.of(context)!.priceLowHigh, Icons.arrow_upward),
                        _buildSortItem('Price (High-Low)', AppLocalizations.of(context)!.priceHighLow, Icons.arrow_downward),
                        const PopupMenuDivider(),
                        CheckedPopupMenuItem<String>(
                          value: 'Toggle Low Stock',
                          checked: _showLowStock,
                          child: Text(AppLocalizations.of(context)!.showLowStockOnly),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              if (filteredProducts.isEmpty)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 60, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text(
                          '${AppLocalizations.of(context)!.noProductsFoundMatching} "$_searchQuery".',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshProducts,
                    child: ListView.builder(
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];
                        
                        Color statusColor = Colors.green;
                        if ((product.totalQuantity ?? 0) == 0) {
                          statusColor = Colors.grey;
                        } else if ((product.totalQuantity ?? 0) < 5) {
                          statusColor = Colors.red;
                        } else if ((product.totalQuantity ?? 0) < 10) {
                          statusColor = Colors.orange;
                        }

                        return MagicCard(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          padding: EdgeInsets.zero,
                          child: Container(
                            decoration: BoxDecoration(
                               color: Theme.of(context).cardColor,
                               border: Border(
                                 left: BorderSide(color: statusColor, width: 4),
                               ),
                            ),
                            child: ExpansionTile(
                              shape: const Border(),
                              collapsedShape: const Border(),
                              leading: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: statusColor.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.inventory_2_outlined, color: statusColor, size: 20),
                              ),
                              title: Text(
                                product.title,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              subtitle: Row(
                                children: [
                                  Text(
                                    '€${product.price.toStringAsFixed(2)}',
                                    style: TextStyle(
                                      color: Theme.of(context).primaryColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if ((product.totalQuantity ?? 0) < 5)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: Colors.red.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(AppLocalizations.of(context)!.lowStock, style: const TextStyle(color: Colors.red, fontSize: 10)),
                                    ),
                                ],
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _buildFieldRow('ID:', product.id),
                                      _buildFieldRow('${AppLocalizations.of(context)!.description}:', product.description),
                                      _buildFieldRow('${AppLocalizations.of(context)!.country}:', product.country ?? 'Unknown'),
                                      _buildFieldRow(
                                        '${AppLocalizations.of(context)!.totalSales}:',
                                        product.totalSales?.toString() ?? '0',
                                      ),
                                      _buildFieldRow(
                                        '${AppLocalizations.of(context)!.stockQuantity}:',
                                        product.totalQuantity?.toString() ?? '0',
                                      ),
                                      _buildFieldRow(
                                        'Revenue:',
                                        '€${(product.totalRevenue ?? 0).toStringAsFixed(2)}',
                                      ),
                                      const SizedBox(height: 16),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          TextButton.icon(
                                            icon: const Icon(Icons.edit, size: 18),
                                            label: Text(AppLocalizations.of(context)!.edit),
                                            onPressed: () {
                                              _showProductDialog(
                                                context,
                                                product,
                                                productProvider,
                                              );
                                            },
                                            style: TextButton.styleFrom(
                                              foregroundColor: Colors.orange,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          TextButton.icon(
                                            icon: const Icon(Icons.delete, size: 18),
                                            label: Text(AppLocalizations.of(context)!.delete),
                                            onPressed: () {
                                              _confirmDelete(
                                                context,
                                                product,
                                                productProvider,
                                              );
                                            },
                                             style: TextButton.styleFrom(
                                              foregroundColor: Colors.red,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showProductDialog(context, null, Provider.of<ProductProvider>(context, listen: false));
        },
        backgroundColor: Theme.of(context).primaryColor,
        child: Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimary),
      ),
      ), 
    ); 
  }

  PopupMenuItem<String> _buildSortItem(String value, String label, IconData icon) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, 
            color: _sortBy == value ? Colors.blue : Colors.grey, size: 20),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }

  Widget _buildFieldRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showProductDialog(
    BuildContext context,
    Product? product,
    ProductProvider provider,
  ) {
    final formKey = GlobalKey<FormState>();
    final isEditing = product != null;
    
    final titleController = TextEditingController(text: product?.title ?? '');
    final descriptionController = TextEditingController(
      text: product?.description ?? '',
    );
    final priceController = TextEditingController(
      text: product?.price.toString() ?? '',
    );
    final quantityController = TextEditingController(
      text: (product?.totalQuantity ?? 0).toString(),
    );
    final countryController = TextEditingController(
      text: product?.country ?? '',
    );

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Theme.of(context).cardColor,
          title: Row(
            children: [
              Icon(isEditing ? Icons.edit : Icons.add_circle, color: Theme.of(context).primaryColor),
              const SizedBox(width: 12),
              Text(
                isEditing ? AppLocalizations.of(context)!.editProduct : AppLocalizations.of(context)!.addProduct,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8),
                    _buildDialogInputField(
                      context,
                      controller: titleController,
                      label: AppLocalizations.of(context)!.title,
                      icon: Icons.title,
                      validator: (value) {
                         if (value == null || value.isEmpty) {
                          return AppLocalizations.of(context)!.fieldRequired(AppLocalizations.of(context)!.title);
                        }
                        return null;
                      },
                    ),
                    _buildDialogInputField(
                      context,
                      controller: descriptionController,
                      label: AppLocalizations.of(context)!.description,
                      icon: Icons.description,
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppLocalizations.of(context)!.fieldRequired(AppLocalizations.of(context)!.description);
                        }
                        return null;
                      },
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDialogInputField(
                            context,
                            controller: priceController,
                            label: AppLocalizations.of(context)!.price,
                            icon: Icons.euro,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            validator: (value) {
                               if (value == null || value.isEmpty) {
                                return AppLocalizations.of(context)!.fieldRequired(AppLocalizations.of(context)!.price);
                              }
                              if (double.tryParse(value) == null) {
                                return 'Invalid price';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildDialogInputField(
                            context,
                            controller: quantityController,
                            label: AppLocalizations.of(context)!.stockQuantity,
                            icon: Icons.inventory_2,
                            keyboardType: TextInputType.number,
                            validator: (value) {
                               if (value == null || value.isEmpty) {
                                return AppLocalizations.of(context)!.fieldRequired(AppLocalizations.of(context)!.stockQuantity);
                              }
                              if (int.tryParse(value) == null) {
                                return 'Invalid number';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    _buildDialogInputField(
                      context,
                      controller: countryController,
                      label: AppLocalizations.of(context)!.country,
                      icon: Icons.public,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  final productData = {
                    'name': titleController.text,
                    'title': titleController.text,
                    'description': descriptionController.text,
                    'price': double.parse(priceController.text),
                    'quantity': int.parse(quantityController.text),
                    'totalQuantity': int.parse(quantityController.text),
                    'country': countryController.text.isNotEmpty ? countryController.text : 'Unknown',
                  };

                  try {
                    if (isEditing) {
                      await ApiService.updateProduct(
                        productId: product!.id,
                        productData: productData,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${AppLocalizations.of(context)!.success}: ${AppLocalizations.of(context)!.updated}'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    } else {
                      await ApiService.createProduct(
                        productData: productData,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Product created successfully'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      }
                    }

                    if (context.mounted) Navigator.of(context).pop();
                    await _refreshProducts();

                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${AppLocalizations.of(context)!.errorPrefix}: ' + e.toString(),
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).primaryColor,
                foregroundColor: Theme.of(context).colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(isEditing ? AppLocalizations.of(context)!.save : AppLocalizations.of(context)!.create),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDialogInputField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Theme.of(context).hintColor),
          filled: true,
          fillColor: isDark ? Colors.grey[800]!.withValues(alpha: 0.5) : Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        validator: validator,
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    Product product,
    ProductProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(AppLocalizations.of(context)!.confirmDelete),
          content: Text('${AppLocalizations.of(context)!.deleteConfirmation} "${product.title}"?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            TextButton(
              onPressed: () async {
                try {
                  await ApiService.deleteProduct(productId: product.id);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Product deleted successfully'),
                        backgroundColor: Colors.green,
                      ),
                    );

                    Navigator.of(context).pop(); 
                    await _refreshProducts();
                  }
                  
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${AppLocalizations.of(context)!.errorPrefix}: ' + e.toString()),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: Text(AppLocalizations.of(context)!.delete, style: const TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

  }
}
