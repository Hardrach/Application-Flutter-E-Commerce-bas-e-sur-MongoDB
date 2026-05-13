import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';

class TopProductsListWidget extends StatelessWidget {
  final List<Map<String, dynamic>> data;

  const TopProductsListWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const SizedBox.shrink();
    }

    final topProducts = data.take(5).toList();
    
    double maxRevenue = 0;
    for (var item in topProducts) {
      double rev = (item['totalRevenue'] as num?)?.toDouble() ?? 0;
      if (rev > maxRevenue) maxRevenue = rev;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.topPerformingProducts,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: topProducts.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final product = topProducts[index];
                final name = product['name'] ?? AppLocalizations.of(context)!.unknownProduct;
                final revenue = (product['totalRevenue'] as num?)?.toDouble() ?? 0;
                
                final percent = maxRevenue > 0 ? revenue / maxRevenue : 0.0;

                return Row(
                  children: [
                    // Rank
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: index < 3 ? Colors.amber[100 * (3-index)] : (isDark ? Colors.grey[800] : Colors.grey[200]),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: index < 3 ? Colors.amber[900] : (isDark ? Colors.grey[300] : Colors.grey[600]),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  name,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '€${revenue.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          // Progress Bar
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: percent,
                              backgroundColor: isDark ? Colors.grey[700] : Colors.grey[100],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.indigo.withValues(alpha: 0.7 + (0.3 * percent)),
                              ),
                              minHeight: 6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
