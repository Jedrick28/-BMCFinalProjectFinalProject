import 'package:flutter/material.dart';
import 'package:ecommerce_app/providers/cart_provider.dart'; // 1. ADD THIS
import 'package:provider/provider.dart'; // 2. ADD THIS
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ecommerce_app/widgets/rating_widget.dart';

// 1. Changed to StatefulWidget to support quantity state
class ProductDetailScreen extends StatefulWidget {
  // 2. We will pass in the product's data (the map)
  final Map<String, dynamic> productData;
  // 3. We'll also pass the unique product ID (critical for 'Add to Cart' later)
  final String productId;

  // 4. The constructor takes both parameters
  const ProductDetailScreen({
    super.key,
    required this.productData,
    required this.productId,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

// 5. State class for ProductDetailScreen
class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // 6. State variable for quantity (starts at 1)
  int _quantity = 1;

  // 7. Function to increment quantity
  void _incrementQuantity() {
    final int stock = (widget.productData['stock'] ?? 0) as int;
    setState(() {
      // Don't allow quantity to exceed available stock
      if (_quantity < stock) {
        _quantity++;
      }
    });
  }

  // 8. Function to decrement quantity
  void _decrementQuantity() {
    // We don't want to go below 1
    if (_quantity > 1) {
      setState(() {
        _quantity--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Extract data from the map for easier use (now using widget.productData)
    final String name = widget.productData['name'];
    final String description = widget.productData['description'];
    final String imageUrl = widget.productData['imageUrl'];
    final double price = (widget.productData['price'] is num)
        ? (widget.productData['price'] as num).toDouble()
        : double.tryParse(widget.productData['price']?.toString() ?? '0') ?? 0.0;
    final int stock = (widget.productData['stock'] ?? 0) as int;

    // 2. Get the CartProvider (we don't need to rebuild here)
    final cart = Provider.of<CartProvider>(context, listen: false);
    
    // 3. Check if product is out of stock
    final bool isOutOfStock = stock == 0;

    // 3. The main screen widget
    return Scaffold(
      appBar: AppBar(
        // 3. Show the product name in the top bar
        title: Text(name),
      ),
      // 4. This allows scrolling if the description is very long
      body: SingleChildScrollView(
        child: Column(
          // 5. Make children fill the width
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 6. The large product image
            Image.network(
              imageUrl,
              height: 300, // Give it a fixed height
              fit: BoxFit.cover, // Make it fill the space
              // 7. Add the same loading/error builders as the card
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return const SizedBox(
                  height: 300,
                  child: Center(child: CircularProgressIndicator()),
                );
              },
              errorBuilder: (context, error, stackTrace) {
                return const SizedBox(
                  height: 300,
                  child: Center(child: Icon(Icons.broken_image, size: 100)),
                );
              },
            ),
            // 8. A Padding widget to contain all the text
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 9. Product Name (large font)
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // 10. Price (large font, different color)
                  Text(
                    '₱${price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Stock information - Very low opacity for fastest navigation
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isOutOfStock 
                          ? Colors.red.withOpacity(0.05) 
                          : Colors.green.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isOutOfStock ? Colors.red.withOpacity(0.3) : Colors.green.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isOutOfStock ? Icons.cancel : Icons.inventory_2,
                          color: isOutOfStock ? Colors.red[700] : Colors.green[700],
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isOutOfStock ? 'Out of Stock' : 'In Stock',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isOutOfStock ? Colors.red[700] : Colors.green[700],
                                ),
                              ),
                              if (!isOutOfStock)
                                Text(
                                  '$stock items available',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[700],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // 11. A horizontal dividing line
                  const Divider(thickness: 1),
                  const SizedBox(height: 16),
                  // 12. The full description
                  Text(
                    'About this item',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5, // Adds line spacing for readability
                    ),
                  ),
                  const SizedBox(height: 20),
                  // 13. Quantity selector section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // DECREMENT BUTTON
                      IconButton.filledTonal(
                        icon: const Icon(Icons.remove),
                        onPressed: _decrementQuantity,
                      ),
                      // QUANTITY DISPLAY
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Text(
                          '$_quantity', // Display our state variable
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      ),
                      // INCREMENT BUTTON
                      IconButton.filled(
                        icon: const Icon(Icons.add),
                        onPressed: isOutOfStock ? null : _incrementQuantity,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // 14. The "Add to Cart" button (updated to use quantity)
                  ElevatedButton.icon(
                    onPressed: isOutOfStock
                        ? null
                        : () {
                            // Check if quantity exceeds stock
                            if (_quantity > stock) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Only $stock items available in stock.'),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                              return;
                            }
                            // Pass the selected quantity
                            cart.addItem(
                              widget.productId,
                              name,
                              price,
                              _quantity, // Pass the selected quantity
                            );
                            // Update the SnackBar message
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Added $_quantity x $name to cart!'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                    icon: Icon(isOutOfStock ? Icons.block : Icons.shopping_cart_outlined),
                    label: Text(isOutOfStock ? 'Out of Stock' : 'Add to Cart'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      textStyle: const TextStyle(fontSize: 18),
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Divider(thickness: 1),
                  const SizedBox(height: 16),
                  // 15. Ratings and Reviews Section
                  _RatingsAndReviewsSection(productId: widget.productId),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Ratings and Reviews Section Widget
class _RatingsAndReviewsSection extends StatefulWidget {
  final String productId;

  const _RatingsAndReviewsSection({required this.productId});

  @override
  State<_RatingsAndReviewsSection> createState() => _RatingsAndReviewsSectionState();
}

class _RatingsAndReviewsSectionState extends State<_RatingsAndReviewsSection> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _commentController = TextEditingController();
  double _selectedRating = 0;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to leave a review')),
      );
      return;
    }

    if (_selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rating')),
      );
      return;
    }

    if (_commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please write a comment')),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Add review to Firestore
      await _firestore
          .collection('products')
          .doc(widget.productId)
          .collection('reviews')
          .add({
        'userId': user.uid,
        'userEmail': user.email,
        'rating': _selectedRating,
        'comment': _commentController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Update product's average rating
      final reviewsSnapshot = await _firestore
          .collection('products')
          .doc(widget.productId)
          .collection('reviews')
          .get();

      double totalRating = 0;
      for (var doc in reviewsSnapshot.docs) {
        totalRating += (doc.data()['rating'] as num).toDouble();
      }
      final double averageRating = totalRating / reviewsSnapshot.docs.length;

      await _firestore.collection('products').doc(widget.productId).update({
        'averageRating': averageRating,
        'reviewCount': reviewsSnapshot.docs.length,
      });

      // Clear form
      _commentController.clear();
      _selectedRating = 0;

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review submitted successfully!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit review: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title
        Text(
          'Ratings & Reviews',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),

        // Average Rating Display
        StreamBuilder<DocumentSnapshot>(
          stream: _firestore.collection('products').doc(widget.productId).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const SizedBox.shrink();
            }

            final productData = snapshot.data!.data() as Map<String, dynamic>?;
            final double averageRating = (productData?['averageRating'] ?? 0.0) as double;
            final int reviewCount = (productData?['reviewCount'] ?? 0) as int;

            return Row(
              children: [
                RatingWidget(
                  rating: averageRating,
                  starSize: 28,
                  showNumber: true,
                ),
                const SizedBox(width: 12),
                Text(
                  '($reviewCount ${reviewCount == 1 ? 'review' : 'reviews'})',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 24),

        // Add Review Form
        if (_auth.currentUser != null) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Write a Review',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Your Rating:'),
                  const SizedBox(height: 8),
                  RatingInputWidget(
                    initialRating: _selectedRating,
                    onRatingChanged: (rating) {
                      setState(() {
                        _selectedRating = rating;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _commentController,
                    decoration: const InputDecoration(
                      labelText: 'Your Comment',
                      hintText: 'Share your experience with this product...',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitReview,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Submit Review'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],

        // Reviews List
        StreamBuilder<QuerySnapshot>(
          stream: _firestore
              .collection('products')
              .doc(widget.productId)
              .collection('reviews')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'No reviews yet. Be the first to review!',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              );
            }

            final reviews = snapshot.data!.docs;

            return Column(
              children: reviews.map((reviewDoc) {
                final reviewData = reviewDoc.data() as Map<String, dynamic>;
                final double rating = (reviewData['rating'] ?? 0.0) as double;
                final String comment = reviewData['comment'] ?? '';
                final String userEmail = reviewData['userEmail'] ?? 'Anonymous';
                final Timestamp? timestamp = reviewData['createdAt'] as Timestamp?;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    userEmail,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  if (timestamp != null)
                                    Text(
                                      '${timestamp.toDate().day}/${timestamp.toDate().month}/${timestamp.toDate().year}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            RatingWidget(
                              rating: rating,
                              starSize: 18,
                              showNumber: false,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          comment,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
