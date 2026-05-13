import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/stats_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/admin/kpi_card.dart';
import '../../widgets/admin/recent_orders_widget.dart';
import '../../widgets/admin/low_stock_widget.dart';
import '../../widgets/navigation_drawer.dart' as CustomDrawer;
import '../../l10n/generated/app_localizations.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final stats = Provider.of<StatsProvider>(context, listen: false);
      final products = Provider.of<ProductProvider>(context, listen: false);
      
      stats.fetchStats();
      stats.fetchSalesByDay(); // For detailed view pre-fetch
      stats.fetchSalesByProduct();
      stats.fetchSalesByCountry();
      stats.fetchRecentOrders(); // New!
      
      products.fetchAndSetProducts(); // For Low Stock Alert
    });
  }

  String _formatCurrency(double amount) {
    String formatted = amount.toStringAsFixed(2);
    List<String> parts = formatted.split('.');
    String integerPart = parts[0];
    String decimalPart = parts[1];
    RegExp reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    String Function(Match) mathFunc = (Match match) => '${match.group(1)},';
    String formattedInteger = integerPart.replaceAllMapped(reg, mathFunc);
    return '$formattedInteger.$decimalPart';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.dashboard, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: Theme.of(context).iconTheme.color),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const CustomDrawer.NavigationDrawer(),
      body: Consumer2<StatsProvider, ProductProvider>(
        builder: (context, stats, products, child) {
          return RefreshIndicator(
            onRefresh: () async {
              await stats.fetchStats();
              await stats.fetchRecentOrders();
              await products.fetchAndSetProducts();
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   // 1. Low Stock Alert (Conditional)
                   LowStockWidget(products: products.products),
                   const SizedBox(height: 20),

                   // 2. KPI Section
                   Text(AppLocalizations.of(context)!.overview, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                   const SizedBox(height: 16),
                   
                   GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.4,
                    children: [
                      KPICard(
                        title: AppLocalizations.of(context)!.totalRevenue,
                        value: '€${_formatCurrency(stats.totalRevenue)}',
                        icon: Icons.attach_money,
                        color: Colors.teal,
                      ),
                      KPICard(
                        title: AppLocalizations.of(context)!.totalSales,
                        value: stats.totalSales.toString(),
                        icon: Icons.shopping_bag_outlined,
                        color: Colors.indigo,
                      ),
                      KPICard(
                        title: AppLocalizations.of(context)!.avgOrderValue,
                        value: '€${_formatCurrency(stats.averageOrderValue)}',
                        icon: Icons.trending_up,
                        color: Colors.orange,
                      ),
                      KPICard(
                        title: AppLocalizations.of(context)!.totalProducts,
                        value: products.products.length.toString(), // Use actual product count
                        icon: Icons.inventory_2_outlined,
                        color: Colors.blueGrey,
                      ),
                    ],
                   ),
                   const SizedBox(height: 24),

                   // 3. Recent Orders Feed
                   RecentOrdersWidget(orders: stats.recentOrders),
                   const SizedBox(height: 24),

                   // 4. Quick Actions
                   SizedBox(
                     width: double.infinity,
                     height: 50,
                     child: ElevatedButton(
                       onPressed: () => Navigator.of(context).pushReplacementNamed('/admin/analytics'),
                       style: ElevatedButton.styleFrom(
                         backgroundColor: Theme.of(context).colorScheme.primary,
                         foregroundColor: Theme.of(context).colorScheme.onPrimary,
                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                         elevation: 0,
                       ),
                       child: Text(AppLocalizations.of(context)!.viewDetailedAnalytics, style: const TextStyle(fontSize: 16)),
                     ),
                   ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
