import 'package:flutter/material.dart';
import '../../screens/admin/product_management_screen.dart';
import '../../l10n/generated/app_localizations.dart';

class LowStockWidget extends StatelessWidget {
  final List<dynamic> products;

  const LowStockWidget({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    final lowStockProducts = products.where((p) {
      String name = '';
      int qty = 0;
      
      if (p is Map) {
         name = p['name'] ?? p['Description'] ?? 'Unknown';
         qty = (p['quantity'] ?? p['Quantity'] ?? 0) as int;
      } else {
         try {
           final product = p as dynamic;
           name = product.title ?? 'Unknown'; 
           qty = product.totalQuantity ?? 0;
         } catch(e) {
           name = 'Unknown';
           qty = 0;
         }
      }
      
      if (name == 'Unknown' || name == 'Unknown Product') return false;
      if (qty == 0) return false;
      
      return qty < 5;
    }).toList();

    if (lowStockProducts.isEmpty) {
      return const SizedBox.shrink();
    }

    final criticalProducts = lowStockProducts.take(3).toList();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 4,
      color: isDark ? Colors.red.withValues(alpha: 0.1) : const Color(0xFFFFEAEA),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const ProductManagementScreen(showLowStock: true),
            ),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    '${AppLocalizations.of(context)!.lowStock} (${lowStockProducts.length})',
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.redAccent),
                ],
              ),
              const SizedBox(height: 16),
              if (criticalProducts.isEmpty)
                // Fallback message, consider key if common
                 const Text('No critical stock', style: TextStyle(color: Colors.redAccent))
              else
                ...criticalProducts.map((p) {
                  String name = '';
                  int qty = 0;
                  if (p is Map) {
                    name = p['name'] ?? p['Description'] ?? 'Product';
                    qty = (p['quantity'] ?? p['Quantity'] ?? 0) as int;
                  } else {
                     try {
                       final product = p as dynamic;
                       name = product.title ?? AppLocalizations.of(context)!.unknownProduct;
                       qty = product.totalQuantity ?? 0;
                     } catch(e) {
                       name = AppLocalizations.of(context)!.unknownProduct;
                     }
                  }
                  
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: TextStyle(color: isDark ? Colors.red[200] : Colors.brown, fontWeight: FontWeight.w500),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$qty ${AppLocalizations.of(context)!.stock}', // reused "Stock" or "Left"
                            style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
