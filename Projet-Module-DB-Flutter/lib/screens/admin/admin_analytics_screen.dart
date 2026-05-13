import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/stats_provider.dart';
import '../../widgets/admin/line_chart_widget.dart';
import '../../widgets/admin/top_products_list_widget.dart';
import '../../widgets/admin/pie_chart_widget.dart';
import '../../widgets/navigation_drawer.dart' as CustomDrawer;
import '../../l10n/generated/app_localizations.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StatsProvider>(context, listen: false).fetchSalesByDay();
      Provider.of<StatsProvider>(context, listen: false).fetchSalesByProduct();
      Provider.of<StatsProvider>(context, listen: false).fetchSalesByCountry();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.analytics, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.titleLarge?.color)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: Theme.of(context).iconTheme.color,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pushReplacementNamed('/admin');
          },
        ),
      ),
      drawer: const CustomDrawer.NavigationDrawer(),
      body: Consumer<StatsProvider>(
        builder: (context, statsProvider, child) {
          // Prepare data
          List<Map<String, dynamic>> salesByDay = _prepareData(statsProvider.salesByDay);
          List<Map<String, dynamic>> salesByProduct = _prepareData(statsProvider.salesByProduct);
          List<Map<String, dynamic>> salesByCountry = _prepareData(statsProvider.salesByCountry);

          return RefreshIndicator(
            onRefresh: () async {
              await statsProvider.fetchSalesByDay();
              await statsProvider.fetchSalesByProduct();
              await statsProvider.fetchSalesByCountry();
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 350, child: LineChartWidget(data: salesByDay)),
                  
                  const SizedBox(height: 24),
                  
                  TopProductsListWidget(data: salesByProduct),
                  
                  const SizedBox(height: 24),
                  
                  Text(AppLocalizations.of(context)!.salesByCountry, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Container(
                    height: 350,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                         BoxShadow(
                           color: isDark ? Colors.black.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.05),
                           blurRadius: 10,
                           offset: const Offset(0, 4)
                         )
                      ]
                    ),
                    child: PieChartWidget(data: salesByCountry),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Helper to ensure non-null values and valid structure
  List<Map<String, dynamic>> _prepareData(List<dynamic> rawData) {
    if (rawData.isEmpty) return [];
    return rawData.map((item) {
      if (item is! Map<String, dynamic>) {
         // Try to cast if it's a map but not strictly typed
         try {
           return Map<String, dynamic>.from(item as Map);
         } catch(e) {
           return <String, dynamic>{};
         }
      }
      return item;
    }).toList();
  }
}
