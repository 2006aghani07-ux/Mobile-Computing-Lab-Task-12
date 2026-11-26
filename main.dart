import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'cart_model.dart';

// ---------- Entry point: provider sits ABOVE MaterialApp ----------
void main() => runApp(
      ChangeNotifierProvider(
        create: (_) => CartModel(),
        child: const MyApp(),
      ),
    );

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'QuickShop',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: kPurple,
          scaffoldBackgroundColor: kBg,
        ),
        home: const ProductsScreen(),
      );
}

// ---------- Theme colours / helpers ----------
const kPurple = Color(0xFF6C3CE9);
const kBlue = Color(0xFF3F7BFF);
const kBg = Color(0xFFF5F3FF);

const kGradient = LinearGradient(
  colors: [kPurple, kBlue],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

Color _alpha(Color c, double o) =>
    Color.fromRGBO(c.red, c.green, c.blue, o);

List<BoxShadow> _softShadow(Color c) => [
      BoxShadow(
        color: _alpha(c, 0.18),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ];

PreferredSizeWidget _gradientAppBar(String title, {List<Widget>? actions}) =>
    AppBar(
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
      centerTitle: true,
      foregroundColor: Colors.white,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: Container(decoration: const BoxDecoration(gradient: kGradient)),
      actions: actions,
    );

// ---------- Product data ----------
const products = [
  Product('Book', 30),
  Product('Headphones', 80),
  Product('Pen', 5),
  Product('Bag', 45),
];

// Look of each product (same order as `products`)
const _styles = [
  (Icons.menu_book_rounded, Color(0xFFEC4899)),
  (Icons.headphones_rounded, Color(0xFFF59E0B)),
  (Icons.edit_rounded, Color(0xFF14B8A6)),
  (Icons.shopping_bag_rounded, Color(0xFF8B5CF6)),
];

(IconData, Color) _styleFor(Product p) {
  final i = products.indexWhere((x) => x.name == p.name);
  return _styles[i < 0 ? 0 : i];
}

Widget _iconTile(IconData icon, Color color) => Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: Colors.white),
    );

Widget _priceChip(double price, Color color) => Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: _alpha(color, 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text('\$${price.toStringAsFixed(2)}',
          style: TextStyle(color: color, fontWeight: FontWeight.bold)),
    );

// =====================================================================
//                         SCREEN 1: PRODUCTS
// =====================================================================
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch -> rebuilds this widget whenever the cart changes
    final count = context.watch<CartModel>().count;

    return Scaffold(
      appBar: _gradientAppBar(
        'Shop',
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CartScreen()),
            ),
            icon: const Icon(Icons.shopping_cart_rounded, color: Colors.white),
            label: Text('Cart ($count)',
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [kPurple, Color(0xFFF9588C)],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: _softShadow(kPurple),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Today's picks",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold)),
                      SizedBox(height: 6),
                      Text('Tap Add to put items in your cart.\nOver \$100 gets a discount!',
                          style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
                CircleAvatar(
                  backgroundColor: _alpha(Colors.white, 0.25),
                  child: Text('${products.length}',
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (final p in products) _ProductCard(product: p),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final (icon, color) = _styleFor(product);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: _softShadow(color),
      ),
      child: Row(
        children: [
          _iconTile(icon, color),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name,
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.bold)),
                _priceChip(product.price, color),
              ],
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            // read -> just perform an action, no rebuild needed here
            onPressed: () {
              context.read<CartModel>().add(product);
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text('${product.name} added'),
                    duration: const Duration(milliseconds: 900),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
//                          SCREEN 2: CART
// =====================================================================
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartModel>();

    return Scaffold(
      appBar: _gradientAppBar('Cart'),
      body: Column(
        children: [
          Expanded(
            child: cart.items.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shopping_cart_outlined,
                            size: 72, color: _alpha(kPurple, 0.4)),
                        const SizedBox(height: 8),
                        const Text('Your cart is empty',
                            style: TextStyle(fontSize: 16)),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final p in cart.items)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: _softShadow(_styleFor(p).$2),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            leading: _iconTile(_styleFor(p).$1, _styleFor(p).$2),
                            title: Text(p.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            subtitle: Text('\$${p.price.toStringAsFixed(2)}'),
                            // Task 3: remove button
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline_rounded,
                                  color: Color(0xFFF9588C)),
                              onPressed: () {
                                context.read<CartModel>().remove(p);
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    const SnackBar(
                                      content: Text('Removed'),
                                      duration: Duration(milliseconds: 900),
                                      behavior: SnackBarBehavior.floating,
                                    ),
                                  );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          // Summary panel (all numbers come from the model)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: _softShadow(kPurple),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _row('Subtotal', '\$${cart.subtotal.toStringAsFixed(2)}'),
                  if (cart.discountRate > 0)
                    _row(
                      'Discount (${(cart.discountRate * 100).toInt()}% off)',
                      '-\$${cart.discountAmount.toStringAsFixed(2)}',
                      color: const Color(0xFF14B8A6),
                    ),
                  const Divider(height: 24),
                  Text(
                    'Total: \$${cart.total.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: color)),
            Text(value, style: TextStyle(color: color)),
          ],
        ),
      );
}
