import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart'; // Pour utiliser AssetImage
import '../models/product.dart';
import '../providers/wishlist_provider.dart';
import 'package:provider/provider.dart';
import 'common/magic_card.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return MagicCard(
      onTap: onTap,
      padding: EdgeInsets.zero,
      borderRadius: 16.0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Animation Hero pour l'image du produit
          Hero(
            tag: 'product_image_${product.id}',
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16.0),
                topRight: Radius.circular(16.0),
              ),
              child: Stack(
                children: [
                  SizedBox(
                    height: 120, // Hauteur réduite pour éviter le débordement
                    width: double.infinity,
                    child: _buildProductImage(),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Consumer<WishlistProvider>(
                      builder: (ctx, wishlist, _) {
                        final isFav = wishlist.isFavorite(product.id);
                        return GestureDetector(
                          onTap: () => wishlist.toggleFavorite(product.id),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.9),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 4,
                                )
                              ],
                            ),
                            child: Icon(
                              isFav ? Icons.favorite : Icons.favorite_border,
                              color: isFav ? Colors.red : Colors.grey[400],
                              size: 18,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Section d'information utilisant Expanded pour prendre l'espace restant
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween, // distribuer l'espace
                children: [
                  // Titre du produit
                  Expanded(
                    child: Text(
                      product.title,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            height: 1.2,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // Ligne de notation
                  Row(
                    children: [
                      Icon(Icons.star, size: 12, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(
                        product.rating.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '(${product.reviewCount})',
                        style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Ligne prix et quantité
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Prix
                      Text(
                        '€${product.price.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                      ),
                      // Quantité
                      if ((product.totalQuantity ?? 0) < 5)
                         Container(
                           padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                           decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                           child: const Text('Low Stock', style: TextStyle(fontSize: 8, color: Colors.red, fontWeight: FontWeight.bold)),
                         )
                      else 
                         Text(
                            'Qty: ${product.totalQuantity ?? "N/A"}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.grey[600], fontSize: 9),
                         ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductImage() {
    if (product.hasLocalImage) {
      // Utiliser l'image locale basée sur le nom du produit
      return Image.asset(
        product.localImagePath,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          // Image de secours si l'image n'existe pas
          return Container(
            color: Colors.grey[200],
            child: const Icon(
              Icons.image_not_supported_outlined,
              size: 30,
              color: Colors.grey,
            ),
          );
        },
      );
    } else {
      // Placeholder élégant pour les produits sans images locales
      return Container(
        color: Colors.grey[100],
        child: Icon(Icons.image_outlined, size: 30, color: Colors.grey[400]),
      );
    }
  }
}
