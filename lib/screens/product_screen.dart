import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/product_model.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key});

  static final List<Product> products = [
    Product(
      id: 1,
      name: 'Headphone',
      price: 1200,
      category: 'Electronics',
      image: 'assets/images/headphone.png.jpeg',
      icon: Icons.headphones,
    ),
    Product(
      id: 2,
      name: 'Smart Watch',
      price: 1800,
      category: 'Electronics',
      image: 'assets/images/smart_watch.png.jpeg',
      icon: Icons.watch,
    ),
    Product(
      id: 3,
      name: 'Shoes',
      price: 1500,
      category: 'Fashion',
      image: 'assets/images/shoes.png.jpeg',
      icon: Icons.shopping_bag,
    ),
    Product(
      id: 4,
      name: 'Backpack',
      price: 900,
      category: 'Fashion',
      image: 'assets/images/backpack.png.jpeg',
      icon: Icons.backpack,
    ),
    Product(
      id: 5,
      name: 'Keyboard',
      price: 1000,
      category: 'Electronics',
      image: 'assets/images/keyboard.png.jpeg',
      icon: Icons.keyboard,
    ),
    Product(
      id: 6,
      name: 'T-Shirt',
      price: 700,
      category: 'Fashion',
      image: 'assets/images/tshirt.png.jpeg',
      icon: Icons.checkroom,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    final filteredProducts = products.where((product) {
      final searchMatch = product.name
          .toLowerCase()
          .contains(cart.searchQuery.toLowerCase());

      final categoryMatch =
          cart.selectedCategory == 'All' ||
              product.category == cart.selectedCategory;

      return searchMatch && categoryMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Shopping Store',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CartScreen(),
                    ),
                  );
                },
              ),
              if (cart.totalItems > 0)
                Positioned(
                  right: 5,
                  top: 5,
                  child: CircleAvatar(
                    radius: 9,
                    backgroundColor: Colors.red,
                    child: Text(
                      '${cart.totalItems}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: TextField(
              onChanged: (value) {
                context.read<CartProvider>()
                    .updateSearch(value);
              },
              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Electronics', 'Fashion']
                  .map((category) {
                final selected =
                    cart.selectedCategory == category;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                  ),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    onSelected: (_) {
                      context.read<CartProvider>()
                          .updateCategory(category);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          Expanded(
            child: filteredProducts.isEmpty
                ? const Center(
              child: Text('No products found'),
            )
                : GridView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: filteredProducts.length,
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final product = filteredProducts[index];

                return Card(
                  color: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceEvenly,
                      children: [
                        Container(
                          height: 85,
                          width: 85,
                          decoration: BoxDecoration(
                            color: Colors.teal.shade50,
                            borderRadius:
                            BorderRadius.circular(15),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.asset(
                              product.image,
                              fit: BoxFit.contain,
                              width: 85,
                              height: 85,
                            ),
                          ),
                        ),

                        Text(
                          product.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        Text(
                          '৳${product.price.toStringAsFixed(0)}',
                          style: const TextStyle(
                            color: Colors.teal,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              context.read<CartProvider>()
                                  .addToCart(product);

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '${product.name} added to cart',
                                  ),
                                  duration: const Duration(
                                    milliseconds: 800,
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Add to Cart'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}