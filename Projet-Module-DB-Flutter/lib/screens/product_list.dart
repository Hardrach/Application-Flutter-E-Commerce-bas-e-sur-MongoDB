import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/animated_badge.dart';
import '../widgets/navigation_drawer.dart' as CustomDrawer;
import 'product_detail.dart';
import '../widgets/skeletons/product_card_skeleton.dart';
import '../l10n/generated/app_localizations.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Charger les produits depuis l'API
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final productProvider = Provider.of<ProductProvider>(
        context,
        listen: false,
      );
      
      productProvider.fetchAndSetProducts();

      // Check if animation should run
      if (!productProvider.hasShownEntryAnimation) {
        _animationController.forward();
        productProvider.markEntryAnimationShown();
      } else {
        _animationController.value = 1.0; // Skip animation
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.products),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        actions: [
          Consumer<AuthProvider>(
            builder: (context, authProvider, child) {
              if (authProvider.isAuthenticated) {
                if (authProvider.isAdmin) {
                  return IconButton(
                    icon: const Icon(Icons.admin_panel_settings),
                    onPressed: () {
                      Navigator.of(context).pushNamed('/admin');
                    },
                  );
                } else {
                  // Regular user - no admin access
                  return Container();
                }
              } else {
                // Not authenticated - redirect to login
                return IconButton(
                  icon: const Icon(Icons.login),
                  onPressed: () {
                    Navigator.of(context).pushNamed('/login');
                  },
                );
              }
            },
          ),
          Consumer<CartProvider>(
            builder: (context, cart, child) => AnimatedBadge(
              value: cart.itemCount,
              child: IconButton(
                icon: Icon(
                  Icons.shopping_cart,
                  color: Theme.of(context).primaryColor,
                ),
                onPressed: () {
                  Navigator.of(context).pushNamed('/cart');
                },
              ),
            ),
          ),
        ],
      ),
      drawer: const CustomDrawer.NavigationDrawer(),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
             // Search Bar & Filter Button
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                   Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context)!.searchProducts,
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        filled: true,
                        fillColor: Theme.of(context).brightness == Brightness.dark 
                              ? Colors.white.withValues(alpha: 0.1) 
                              : Colors.grey[100],
                        labelStyle: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark 
                              ? Colors.white70 
                              : Colors.grey[600]
                        ),
                        hintStyle: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark 
                              ? Colors.white38 
                              : Colors.grey[400]
                        ),
                      ),
                      style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark 
                              ? Colors.white 
                              : Colors.black
                      ),
                      onChanged: (value) {
                        Provider.of<ProductProvider>(context, listen: false)
                            .setSearchQuery(value);
                      },
                    ),
                   ),
                   const SizedBox(width: 8),
                   IconButton(
                     onPressed: () => _showFilterDialog(context),
                     icon: const Icon(Icons.filter_list),
                     style: IconButton.styleFrom(
                       backgroundColor: Colors.indigo,
                       foregroundColor: Colors.white,
                       padding: const EdgeInsets.all(12),
                       shape: RoundedRectangleBorder(
                         borderRadius: BorderRadius.circular(10),
                       )
                     ),
                   ),
                ],
              ),
            ),
            
            // Product Grid
            Expanded(
              child: Consumer<ProductProvider>(
                builder: (context, productProvider, child) {
                  if (productProvider.products.isEmpty && productProvider.isLoading) {
                    return const ProductSkeletonGrid();
                  }

                  if (productProvider.error != null && productProvider.products.isEmpty) {
                     return Center(
                       child: Column(
                         mainAxisAlignment: MainAxisAlignment.center,
                         children: [
                           Icon(Icons.error_outline, size: 60, color: Colors.red[300]),
                           const SizedBox(height: 16),
                           Text(
                             'Oops! Something went wrong.',
                             style: Theme.of(context).textTheme.titleLarge,
                           ),
                           const SizedBox(height: 8),
                           Text(
                             'Check your connection and try again.',
                             style: TextStyle(color: Colors.grey[600]),
                           ),
                           const SizedBox(height: 24),
                           ElevatedButton.icon(
                             onPressed: () => productProvider.fetchAndSetProducts(),
                             icon: const Icon(Icons.refresh),
                             label: const Text('Retry'),
                           ),
                         ],
                       ),
                     );
                  }

                  final orderedProducts = productProvider.paginatedProducts;

                  if (orderedProducts.isEmpty) {
                     return Center(
                       child: Text(AppLocalizations.of(context)!.noProductsFound),
                     );
                  }

                  return RefreshIndicator(
                    onRefresh: () => productProvider.fetchAndSetProducts(),
                    child: GridView.builder(
                      padding: const EdgeInsets.all(12.0),
                      itemCount: orderedProducts.length,
                      itemBuilder: (ctx, i) {
                        final product = orderedProducts[i];

                        // Animation de type "slide" pour chaque carte
                        var slideAnimation =
                            Tween<Offset>(
                              begin: Offset(0, 0.1 * (i + 1)),
                              end: Offset.zero,
                            ).animate(
                              CurvedAnimation(
                                parent: _animationController,
                                curve: Interval(0.1 * i, 1.0, curve: Curves.easeOut),
                              ),
                            );

                        return SlideTransition(
                          position: slideAnimation,
                          child: ProductCard(
                            product: product,
                            onTap: () {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  pageBuilder:
                                      (context, animation, secondaryAnimation) =>
                                          ProductDetailScreen(product: product),
                                  transitionsBuilder:
                                      (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                        child,
                                      ) {
                                        const begin = Offset(1.0, 0.0);
                                        const end = Offset.zero;
                                        const curve = Curves.easeInOut;

                                        var tween = Tween(
                                          begin: begin,
                                          end: end,
                                        ).chain(CurveTween(curve: curve));

                                        return SlideTransition(
                                          position: animation.drive(tween),
                                          child: child,
                                        );
                                      },
                                  transitionDuration: const Duration(
                                    milliseconds: 300,
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.7,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                    ),
                  );
                },
              ),
            ),

            // Pagination Controls
            Consumer<ProductProvider>(
              builder: (context, productProvider, child) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                  color: Theme.of(context).scaffoldBackgroundColor,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios),
                        onPressed: productProvider.currentPage > 1
                            ? () {
                                productProvider.previousPage();
                                _animationController.forward(from: 0.0); // Replay animation
                              }
                            : null,
                      ),
                      Text(
                        'Page ${productProvider.currentPage} of ${productProvider.totalPages > 0 ? productProvider.totalPages : 1}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios),
                        onPressed: productProvider.currentPage < productProvider.totalPages
                            ? () {
                                productProvider.nextPage();
                                _animationController.forward(from: 0.0); // Replay animation
                              }
                            : null,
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

  void _showFilterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Consumer<ProductProvider>(
          builder: (context, provider, _) {
            // Initial values from provider
            // We use a StatefulBuilder to manage the LOCAL state of the dialog 
            // completely independent of the provider until "Apply" is clicked.
            double localMin = provider.minPrice;
            double localMax = provider.maxPrice == double.infinity ? provider.highestPrice : provider.maxPrice;
            String? localCountry = provider.selectedCountry;
            String localSort = provider.sortOption;

            return StatefulBuilder(
              builder: (ctx, setState) {
                return AlertDialog(
                  title: Text(AppLocalizations.of(context)!.filterAndSort),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${AppLocalizations.of(context)!.sortBy}:', style: const TextStyle(fontWeight: FontWeight.bold)),
                        DropdownButton<String>(
                          isExpanded: true,
                          value: localSort,
                          items: [
                            DropdownMenuItem(value: 'default', child: Text(AppLocalizations.of(context)!.sortDefault)),
                            DropdownMenuItem(value: 'priceAsc', child: Text(AppLocalizations.of(context)!.priceLowHigh)),
                            DropdownMenuItem(value: 'priceDesc', child: Text(AppLocalizations.of(context)!.priceHighLow)),
                            DropdownMenuItem(value: 'nameAsc', child: Text(AppLocalizations.of(context)!.nameAZ)),
                          ],
                          onChanged: (val) {
                             if (val != null) {
                               setState(() => localSort = val);
                             }
                          },
                        ),
                        const SizedBox(height: 16),
                        
                        Text('${AppLocalizations.of(context)!.country}:', style: const TextStyle(fontWeight: FontWeight.bold)),
                        DropdownButton<String>(
                          isExpanded: true,
                          value: localCountry,
                          hint: Text(AppLocalizations.of(context)!.allCountries),
                          items: [
                            DropdownMenuItem(value: null, child: Text(AppLocalizations.of(context)!.allCountries)),
                            ...provider.uniqueCountries.map((c) => DropdownMenuItem(value: c, child: Text(c))),
                          ],
                          onChanged: (val) {
                             setState(() => localCountry = val);
                          },
                        ),
                        const SizedBox(height: 16),

                        Text('${AppLocalizations.of(context)!.priceRange}:', style: const TextStyle(fontWeight: FontWeight.bold)),
                        RangeSlider(
                           values: RangeValues(localMin, localMax > provider.highestPrice ? provider.highestPrice : localMax),
                           min: 0,
                           max: provider.highestPrice,
                           divisions: 20,
                           labels: RangeLabels(
                             localMin.toStringAsFixed(0), 
                             localMax.toStringAsFixed(0)
                           ),
                           onChanged: (values) {
                             setState(() {
                               localMin = values.start;
                               localMax = values.end;
                             });
                           },
                        ),
                        Text('\$${localMin.toStringAsFixed(2)} - \$${localMax.toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        provider.clearFilters();
                        Navigator.of(ctx).pop();
                      },
                      child: Text(AppLocalizations.of(context)!.reset),
                    ),
                    FilledButton(
                      onPressed: () {
                        provider.applyFilters(
                          min: localMin,
                          max: localMax,
                          country: localCountry,
                          sort: localSort,
                        );
                        Navigator.of(ctx).pop();
                      },
                      child: Text(AppLocalizations.of(context)!.apply),
                    ),
                  ],
                );
              }
            );
          },
        );
      },
    );
  }
}
