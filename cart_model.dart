import 'package:flutter/foundation.dart';

class Product {
  final String name;
  final double price;
  const Product(this.name, this.price);
}

/// Holds the cart data AND the business rules (discounts).
/// It knows nothing about widgets.
class CartModel extends ChangeNotifier {
  final List<Product> _items = [];

  List<Product> get items => List.unmodifiable(_items);

  int get count => _items.length;

  double get subtotal => _items.fold(0.0, (s, p) => s + p.price);

  // Discount rules live ONLY here (Task 2):
  //   200 or more -> 20% off
  //   over 100    -> 10% off
  double get discountRate {
    final sum = subtotal;
    if (sum >= 200) return 0.2;
    if (sum > 100) return 0.1;
    return 0.0;
  }

  double get discountAmount => subtotal * discountRate;

  double get total => subtotal - discountAmount;

  void add(Product p) {
    _items.add(p);
    notifyListeners();
  }

  void remove(Product p) {
    _items.remove(p);
    notifyListeners();
  }
}
