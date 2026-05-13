import 'package:projetfinalflutter/models/product.dart';

class CartItem {
  final String id;
  final Product product;
  final int quantity;

  CartItem({required this.id, required this.product, required this.quantity});

  double get totalPrice {
    return product.price * quantity;
  }
}
