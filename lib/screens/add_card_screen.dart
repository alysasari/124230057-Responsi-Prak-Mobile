import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/product_model.dart';
import 'detail_screen.dart';

class AddcardScreen extends StatefulWidget {
  const AddcardScreen({super.key});
  @override
  State<AddcardScreen> createState() => _AddcardScreenState();
}

class _AddcardScreenState extends State<AddcardScreen> {
  List<int> cartIds = [];
  List<Product> all = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => loading = true);

    final prefs = await SharedPreferences.getInstance();
    cartIds = (prefs.getStringList('cart') ?? [])
      .map((e) => int.tryParse(e) ?? 0)
      .where((e) => e != 0)
      .toList();

    all = await ApiService.fetchMyToko();

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final carts = all.where((a) => cartIds.contains(a.id)).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Add Card')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
              : carts.isEmpty
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shopping_cart_outlined, size: 80, color: theme.colorScheme.primary.withOpacity(0.4)),
                    const SizedBox(height: 16),
                    Text('No items in cart', style: theme.textTheme.titleMedium),
                  ],
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: carts.length,
                  itemBuilder: (ctx, i) {
                    final a = carts[i];
                    return Card(
                      elevation: 5,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: a.image.isNotEmpty
                              ? Image.network(a.image, width: 60, fit: BoxFit.cover)
                              : const SizedBox(width: 60, child: Icon(Icons.image_not_supported)),
                        ),
                        title: Text(
                          a.title,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('Rating: ${a.rating.rate.toString()}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => DetailScreen(product: a)),
                          );
                          await _load();
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
