import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product_model.dart';

class DetailScreen extends StatefulWidget {
  final Product product;
  const DetailScreen({super.key, required this.product});
  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool isFav = false;
  bool inCart = false;

  @override
  void initState() {
    super.initState();
    _loadFavorite();
    _loadCart();
  }

  Future<void> _loadFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList('favorites') ?? [];
    setState(() => isFav = favs.contains(widget.product.id.toString()));
  }

  Future<void> _loadCart() async {
    final prefs = await SharedPreferences.getInstance();
    final carts = prefs.getStringList('cart') ?? [];
    setState(() => inCart = carts.contains(widget.product.id.toString()));
  }

  Future<void> _toggleFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    final favs = prefs.getStringList('favorites') ?? [];
    final id = widget.product.id.toString();

    if (isFav) {
      favs.remove(id);
    } else {
      favs.add(id);
    }

    await prefs.setStringList('favorites', favs);
    setState(() => isFav = !isFav);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(isFav ? "Added to favorites" : "Removed from favorites"),
      ),
    );
  }

  Future<void> _toggleCart() async {
    final prefs = await SharedPreferences.getInstance();
    final carts = prefs.getStringList('cart') ?? [];
    final id = widget.product.id.toString();

    if (inCart) {
      carts.remove(id);
    } else {
      carts.add(id);
    }

    await prefs.setStringList('cart', carts);
    setState(() => inCart = !inCart);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(inCart ? "Added to cart" : "Removed from cart"),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(p.title),
        actions: [
          IconButton(
            onPressed: _toggleCart,
            icon: Icon(
              inCart ? Icons.shopping_cart : Icons.add_shopping_cart,
              color: inCart ? Colors.greenAccent : null,
              size: 26,
            ),
          ),
          IconButton(
            onPressed: _toggleFavorite,
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.redAccent : null,
              size: 28,
            ),
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- COVER IMAGE ---
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(22),
                    bottomRight: Radius.circular(22),
                  ),
                  child: p.image.isNotEmpty
                      ? Image.network(
                          p.image,
                          width: double.infinity,
                          height: 320,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          height: 320,
                          width: double.infinity,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image_not_supported, size: 70),
                        ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // --- CONTENT CARD ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      Text(
                        p.title,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 10),

                      // Price and rating
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '\$${p.price.toStringAsFixed(2)}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                          ),
                          Chip(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            label: Text(
                              'Rating: ${p.rating.rate.toStringAsFixed(1)} (${p.rating.count})',
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 20),

                      // --- Description ---
                      const Text(
                        "Description",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        p.description.isNotEmpty ? p.description : "-",
                        style: const TextStyle(fontSize: 15, height: 1.4),
                      ),

                      const SizedBox(height: 20),

                      // --- Category ---
                      if (p.category.isNotEmpty) ...[
                        const Text(
                          "Category",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 6),
                        Chip(
                          label: Text(p.category),
                          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        ),
                      ],
                        const SizedBox(height: 12),
                        // Add/Remove Cart button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _toggleCart,
                            icon: Icon(inCart ? Icons.remove_shopping_cart : Icons.add_shopping_cart),
                            label: Text(inCart ? 'Remove from Cart' : 'Add to Cart'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
