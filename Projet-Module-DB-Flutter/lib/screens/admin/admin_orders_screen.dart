import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/order.dart';
import '../../widgets/common/magic_card.dart';
import '../../l10n/generated/app_localizations.dart';

import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

class AdminOrderListScreen extends StatefulWidget {
  const AdminOrderListScreen({super.key});

  @override
  State<AdminOrderListScreen> createState() => _AdminOrderListScreenState();
}

class _AdminOrderListScreenState extends State<AdminOrderListScreen> {
  List<Order> _orders = [];
  List<Order> _filteredOrders = [];
  bool _isLoading = true;
  String? _error;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final ordersData = await ApiService.getAllOrders();
      final List<Order> loadedOrders =
          (ordersData as List).map((json) => Order.fromJson(json)).toList();

      setState(() {
        _orders = loadedOrders;
        _filteredOrders = loadedOrders; // Initialize filtered list
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _updateStatus(String orderId, String newStatus) async {
    try {
      await ApiService.updateOrderStatus(orderId, newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalizations.of(context)!.updateStatus}: $newStatus')),
        );
      }
      _fetchOrders(); // Refresh list
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)!.errorPrefix}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _filterOrders(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredOrders = _orders;
      } else {
        _filteredOrders = _orders.where((order) {
          final q = query.toLowerCase();
          return order.orderId.toLowerCase().contains(q) ||
                 order.name.toLowerCase().contains(q) ||
                 order.productName.toLowerCase().contains(q) ||
                 order.status.toLowerCase().contains(q);
        }).toList();
      }
    });
  }

  Future<void> _exportCsv() async {
    try {
      final StringBuffer csvBuffer = StringBuffer();
      // Header
      csvBuffer.writeln('Order ID,Date,Status,Product,Quantity,Total Price,Customer,Address,City,Country,Phone');
      
      // Rows
      for (final order in _orders) {
        csvBuffer.writeln(
          '${order.orderId},${order.createdAt},${order.status},"${order.productName}",${order.quantity},${order.totalPrice},"${order.name}","${order.address}","${order.city}","${order.country}","${order.phone}"'
        );
      }

      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/orders_export.csv');
      await file.writeAsString(csvBuffer.toString());

      await Share.shareXFiles([XFile(file.path)], text: 'Orders Export CSV');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error exporting CSV: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.manageOrders),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Theme.of(context).textTheme.titleLarge?.color,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: AppLocalizations.of(context)!.exportCsv,
            onPressed: _orders.isEmpty ? null : _exportCsv,
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pushReplacementNamed('/admin');
          },
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.searchOrders,
                hintText: AppLocalizations.of(context)!.orderIdHint,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: isDark ? Colors.grey[800] : Colors.grey[50],
              ),
              onChanged: _filterOrders,
            ),
          ),
          
          // Order List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(child: Text('${AppLocalizations.of(context)!.errorPrefix}: $_error'))
                    : _filteredOrders.isEmpty
                        ? Center(child: Text(AppLocalizations.of(context)!.noOrdersFound))
                        : RefreshIndicator(
                            onRefresh: _fetchOrders,
                            child: ListView.builder(
                              itemCount: _filteredOrders.length,
                              itemBuilder: (context, index) {
                                final order = _filteredOrders[index];
                                final statusColor = _getStatusColor(order.status);
                                
                                return MagicCard(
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
                                      title: Row(
                                        children: [
                                          Text(
                                            '#${order.orderId.substring(0, 8)}',
                                            style: const TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: statusColor.withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              _getStatusText(context, order.status).toUpperCase(),
                                              style: TextStyle(
                                                color: statusColor,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 10,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      subtitle: Text(
                                        '€${order.totalPrice.toStringAsFixed(2)} - ${order.createdAt.toString().split(' ')[0]}',
                                        style: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color?.withValues(alpha: 0.7)),
                                      ),
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(16.0),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              // Use localized labels
                                              _buildDetailRow(context, Icons.shopping_bag, AppLocalizations.of(context)!.products, order.productName),
                                              _buildDetailRow(context, Icons.confirmation_number, AppLocalizations.of(context)!.stockQuantity, '${order.quantity}'),
                                              const SizedBox(height: 12),
                                              Text(AppLocalizations.of(context)!.customerDetails, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor)),
                                              const SizedBox(height: 4),
                                              _buildDetailRow(context, Icons.person, AppLocalizations.of(context)!.name, order.name),
                                              _buildDetailRow(context, Icons.location_on, AppLocalizations.of(context)!.address, order.address),
                                              _buildDetailRow(context, Icons.location_city, AppLocalizations.of(context)!.country, '${order.city}, ${order.country}'),
                                              _buildDetailRow(context, Icons.phone, 'Phone', order.phone), // Keep Phone as is or localize if key exists (not added yet, using 'Phone')
                                              const Divider(),
                                              Text(AppLocalizations.of(context)!.actions, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).hintColor)),
                                              const SizedBox(height: 8),
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text('${AppLocalizations.of(context)!.updateStatus}:'),
                                                  DropdownButton<String>(
                                                    value: ['pending', 'completed', 'shipped', 'cancelled'].contains(order.status) ? order.status : 'pending',
                                                    dropdownColor: Theme.of(context).cardColor,
                                                    items: ['pending', 'completed', 'shipped', 'cancelled']
                                                        .map((s) => DropdownMenuItem(
                                                              value: s,
                                                              child: Text(
                                                                _getStatusText(context, s).toUpperCase(),
                                                                style: TextStyle(
                                                                  color: _getStatusColor(s)
                                                                ),
                                                              ),
                                                            ))
                                                        .toList(),
                                                    onChanged: (val) {
                                                      if (val != null) _updateStatus(order.orderId, val);
                                                    },
                                                  ),
                                                ],
                                              )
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
      ),
    );
  }

  Widget _buildDetailRow(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Theme.of(context).iconTheme.color?.withValues(alpha: 0.6)),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'shipped':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(BuildContext context, String status) {
     switch (status.toLowerCase()) {
      case 'pending':
        return AppLocalizations.of(context)!.statusPending;
      case 'completed':
        return AppLocalizations.of(context)!.statusCompleted;
      case 'shipped':
        return AppLocalizations.of(context)!.statusShipped;
      case 'cancelled':
        return AppLocalizations.of(context)!.statusCancelled;
      default:
        return status;
    }
  }
}
