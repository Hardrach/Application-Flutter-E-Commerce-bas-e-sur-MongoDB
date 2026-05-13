import 'package:flutter/material.dart';
import '../../l10n/generated/app_localizations.dart';

class RecentOrdersWidget extends StatelessWidget {
  final List<dynamic> orders;

  const RecentOrdersWidget({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppLocalizations.of(context)!.recentOrdersTitle,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Icon(Icons.access_time, color: Theme.of(context).iconTheme.color?.withValues(alpha: 0.6), size: 20),
              ],
            ),
            const SizedBox(height: 16),
            if (orders.isEmpty)
              Center(child: Text(AppLocalizations.of(context)!.noRecentOrders))
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: orders.length,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final order = orders[index];
                  final status = order['status'] ?? 'pending';
                  Color statusColor = Colors.orange;
                  String statusText = AppLocalizations.of(context)!.statusPending;
                  
                  if (status == 'delivered') {
                    statusColor = Colors.green;
                    statusText = AppLocalizations.of(context)!.statusCompleted;
                  }
                  if (status == 'cancelled') {
                    statusColor = Colors.red;
                    statusText = AppLocalizations.of(context)!.statusCancelled;
                  }
                  if (status == 'shipped') {
                    statusColor = Colors.blue;
                    statusText = AppLocalizations.of(context)!.statusShipped;
                  }

                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: statusColor.withValues(alpha: 0.2),
                      child: Icon(Icons.shopping_bag, color: statusColor, size: 20),
                    ),
                    title: Text(
                      order['product_name'] ?? AppLocalizations.of(context)!.unknownProduct,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      order['order_id'] ?? '',
                      style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color),
                    ),
                    trailing: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '€${(order['total_price'] as num?)?.toStringAsFixed(2) ?? '0.00'}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          statusText.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
