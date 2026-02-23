import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/cart_provider.dart';

class ProductDetailsPage extends StatelessWidget {
  final String name;
  final String description;
  final String imageUrl;
  final dynamic price;

  const ProductDetailsPage({
    super.key,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          name,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF6A452C),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return const Stack(
                children: [
                  // IconButton(
                  //   icon: Icon(Icons.shopping_cart),
                  //   onPressed: () {
                  //     Navigator.push(
                  //       context,
                  //       MaterialPageRoute(builder: (context) => CartPage()),
                  //     );
                  //   },
                  // ),
                  // if (cart.itemCount > 0)
                  //   Positioned(
                  //     right: 6,
                  //     top: 6,
                  //     child: Container(
                  //       padding: EdgeInsets.all(2),
                  //       decoration: BoxDecoration(
                  //         color: Colors.red,
                  //         borderRadius: BorderRadius.circular(10),
                  //       ),
                  //       constraints: BoxConstraints(
                  //         minWidth: 16,
                  //         minHeight: 16,
                  //       ),
                  //       child: Text(
                  //         '${cart.itemCount}',
                  //         style: TextStyle(
                  //           color: Colors.white,
                  //           fontSize: 12,
                  //           fontWeight: FontWeight.bold,
                  //         ),
                  //         textAlign: TextAlign.center,
                  //       ),
                  //     ),
                  //   ),
                ],
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.amber[100]!, Colors.amber[50]!],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    imageUrl,
                    height: 300,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 300,
                        color: Colors.grey[200],
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 300,
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(Icons.image_not_supported,
                            size: 50, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Product Name
              Text(
                name,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber[800],
                ),
              ),
              const SizedBox(height: 16),

              // Price
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber[800]!),
                ),
                child: Text(
                  '₹${price is double ? price.toStringAsFixed(2) : price}',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber[800],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Description
              Text(
                'Description',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber[800],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[800],
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              // Action Buttons
              Consumer<CartProvider>(
                builder: (context, cart, child) {
                  // final productId = '${name.replaceAll(' ', '_')}_${price.toString()}';
                  // final isInCart = cart.isInCart(productId);
                  
                  return Column(
                    children: [
                      // Add to Cart Button
                      // Container(
                      //   width: double.infinity,
                      //   height: 60,
                      //   child: ElevatedButton(
                      //     onPressed: () {
                      //       cart.addItem(
                      //         id: productId,
                      //         name: name,
                      //         description: description,
                      //         imageUrl: imageUrl,
                      //         price: price is double ? price : double.parse(price.toString()),
                      //       );
                            
                      //       ScaffoldMessenger.of(context).showSnackBar(
                      //         SnackBar(
                      //           content: Text('$name added to cart!'),
                      //           backgroundColor: Colors.green,
                      //           duration: Duration(seconds: 2),
                      //           action: SnackBarAction(
                      //             label: 'View Cart',
                      //             textColor: Colors.white,
                      //             onPressed: () {
                      //               Navigator.push(
                      //                 context,
                      //                 MaterialPageRoute(builder: (context) => CartPage()),
                      //               );
                      //             },
                      //           ),
                      //         ),
                      //       );
                      //     },
                      //     style: ElevatedButton.styleFrom(
                      //       backgroundColor: isInCart ? Colors.green : Colors.amber[600],
                      //       foregroundColor: Colors.white,
                      //       elevation: 3,
                      //       shape: RoundedRectangleBorder(
                      //         borderRadius: BorderRadius.circular(16),
                      //       ),
                      //     ),
                      //     child: Row(
                      //       mainAxisAlignment: MainAxisAlignment.center,
                      //       children: [
                      //         Icon(
                      //           isInCart ? Icons.check_circle : Icons.add_shopping_cart,
                      //           size: 24,
                      //         ),
                      //         const SizedBox(width: 12),
                      //         Text(
                      //           isInCart ? 'Added to Cart' : 'Add to Cart',
                      //           style: const TextStyle(
                      //             fontSize: 18,
                      //             fontWeight: FontWeight.bold,
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // ),
                      // const SizedBox(height: 12),
                      
                      // // Buy Now Button
                      // Container(
                      //   width: double.infinity,
                      //   height: 60,
                      //   child: ElevatedButton(
                      //     onPressed: () {
                      //        // Navigate to Product payment page
                      //        Navigator.push(
                      //          context,
                      //          MaterialPageRoute(
                      //            builder: (context) => ProductPayment(
                      //              amount: price is double ? price : double.parse(price.toString()),
                      //              productName: name,
                      //              productDescription: description,
                      //              productImageUrl: imageUrl,
                      //            ),
                      //          ),
                      //        );
                      //      },
                      //     style: ElevatedButton.styleFrom(
                      //       backgroundColor: Colors.amber[800],
                      //       foregroundColor: Colors.white,
                      //       elevation: 5,
                      //       shape: RoundedRectangleBorder(
                      //         borderRadius: BorderRadius.circular(16),
                      //       ),
                      //     ),
                      //     child: Row(
                      //       mainAxisAlignment: MainAxisAlignment.center,
                      //       children: [
                      //         Icon(
                      //           Icons.flash_on,
                      //           size: 24,
                      //         ),
                      //         const SizedBox(width: 12),
                      //         Text(
                      //           'Buy Now - ₹${price is double ? price.toStringAsFixed(2) : price}',
                      //           style: const TextStyle(
                      //             fontSize: 18,
                      //             fontWeight: FontWeight.bold,
                      //           ),
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              
              // Additional payment info
              // Container(
              //   padding: const EdgeInsets.all(16),
              //   decoration: BoxDecoration(
              //     color: Colors.amber[50],
              //     borderRadius: BorderRadius.circular(12),
              //     border: Border.all(color: Colors.amber[200]!),
              //   ),
              //   child: Row(
              //     children: [
              //       Icon(
              //         Icons.security,
              //         color: Colors.amber[800],
              //         size: 20,
              //       ),
              //       const SizedBox(width: 8),
              //       Expanded(
              //         child: Text(
              //           'Secure payment powered by PhonePe',
              //           style: TextStyle(
              //             color: Colors.amber[800],
              //             fontSize: 14,
              //             fontWeight: FontWeight.w500,
              //           ),
              //         ),
              //       ),
              //     ],
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
