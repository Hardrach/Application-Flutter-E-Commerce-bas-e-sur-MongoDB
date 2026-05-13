import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/wishlist_provider.dart';
import '../providers/product_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/common/magic_card.dart';
import '../l10n/generated/app_localizations.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wishlistProvider = Provider.of<WishlistProvider>(context);
    final productProvider = Provider.of<ProductProvider>(context);
    
    // Filter products that are in the wishlist
    final wishlistProducts = productProvider.products
        .where((prod) => wishlistProvider.isFavorite(prod.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.myWishlist),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: Theme.of(context).textTheme.titleLarge?.color,
        elevation: 0,
      ),
      body: wishlistProducts.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(Icons.favorite_border, size: 64, color: Colors.grey[300]),
                   const SizedBox(height: 16),
                   Text(
                     AppLocalizations.of(context)!.wishlistEmpty,
                     style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                   ),
                   const SizedBox(height: 8),
                   ElevatedButton(
                     onPressed: () {
                       Navigator.of(context).pushReplacementNamed('/');
                     },
                     style: ElevatedButton.styleFrom(
                       backgroundColor: Theme.of(context).primaryColor,
                       foregroundColor: Colors.white,
                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                     ),
                     child: Text(AppLocalizations.of(context)!.startShopping),
                   ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.7,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: wishlistProducts.length,
              itemBuilder: (ctx, i) => ProductCard(
                product: wishlistProducts[i],
                onTap: () {
                   Navigator.of(context).pushNamed(
                    '/product-detail', // Ensure this route is defined or use push
                    arguments: wishlistProducts[i].id,
                  );
                },
              ),
            ),
    );
  }
}
