import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/features/auth/screens/authPage.dart';
import 'package:app/features/customer/cart/providers/cartState.dart';
import 'package:app/features/customer/cart/screens/cartPage.dart';
import 'package:app/features/customer/home/providers/homeProviders.dart';
import 'package:app/features/customer/home/screens/productReviewsPage.dart';
import 'package:app/features/customer/home/widgets/productDetailBottomBar.dart';
import 'package:app/features/customer/home/widgets/productDetailGallery.dart';
import 'package:app/features/customer/home/widgets/productDetailInfoSection.dart';
import 'package:app/features/customer/home/widgets/productDetailRelatedSection.dart';
import 'package:app/features/customer/home/widgets/productDetailReviewsSection.dart';
import 'package:app/features/customer/home/widgets/shareProductBottomSheet.dart';

class ProductDetailPage extends ConsumerStatefulWidget {
  final dynamic id;
  final String image;
  final String title;
  final String price;
  final String unit;
  final String originalPrice;
  final String? description;
  final dynamic rating;

  const ProductDetailPage({
    super.key,
    this.id,
    required this.image,
    required this.title,
    required this.price,
    required this.unit,
    required this.originalPrice,
    this.description,
    this.rating,
  });

  @override
  ConsumerState<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends ConsumerState<ProductDetailPage> {
  final TextEditingController _reviewController = TextEditingController();

  String get _providerKey => '${widget.id ?? ''}_${widget.title}';

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      _checkFavorite();
      _fetchReviews();
      _fetchRelatedProducts();
    });
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _fetchRelatedProducts() async {
    try {
      final simRes = await http.get(Uri.parse('${AppConfig.apiUrl}/products?limit=5&offset=5'));
      final likeRes = await http.get(Uri.parse('${AppConfig.apiUrl}/products?limit=5'));

      if (simRes.statusCode == 200 && likeRes.statusCode == 200 && mounted) {
        final simList = List<dynamic>.from(jsonDecode(simRes.body)['data']['products'] ?? []);
        final likeList = List<dynamic>.from(jsonDecode(likeRes.body)['data']['products'] ?? []);
        simList.removeWhere((p) => p['id'] == widget.id);
        likeList.removeWhere((p) => p['id'] == widget.id);
        ref.read(productDetailProvider(_providerKey).notifier).update(
              (s) => s.copyWith(similarProducts: simList, youMayAlsoLike: likeList),
            );
      }
    } catch (e) {
      debugPrint('Error fetching related products: $e');
    }
  }

  Future<void> _fetchReviews() async {
    if (widget.id == null) return;
    ref.read(productDetailProvider(_providerKey).notifier).update(
          (s) => s.copyWith(isLoadingReviews: true),
        );
    try {
      final response = await http.get(Uri.parse('${AppConfig.apiUrl}/reviews?product_id=${widget.id}'));
      if (response.statusCode == 200 && mounted) {
        ref.read(productDetailProvider(_providerKey).notifier).update(
              (s) => s.copyWith(reviews: List<Map<String, dynamic>>.from(jsonDecode(response.body))),
            );
      }
    } catch (e) {
      debugPrint('Error fetching reviews: $e');
    } finally {
      if (mounted) {
        ref.read(productDetailProvider(_providerKey).notifier).update(
              (s) => s.copyWith(isLoadingReviews: false),
            );
      }
    }
  }

  Future<void> _checkFavorite() async {
    if (!ref.read(authRepositoryProvider).isLoggedIn || widget.id == null) return;
    try {
      final response = await http.get(
        Uri.parse('${AppConfig.apiUrl}/favorites'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          final favorites = data['data']['favorites'] as List;
          final exists = favorites.any((f) => f['product_id'] == widget.id);
          if (mounted && exists) {
            ref.read(productDetailProvider(_providerKey).notifier).update(
                  (s) => s.copyWith(isFavorite: true),
                );
          }
        }
      }
    } catch (_) {
      debugPrint('Could not fetch favorites. Please try again.');
    }
  }

  Future<void> _toggleFavorite(bool currentIsFavorite) async {
    if (!ref.read(authRepositoryProvider).isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to use this feature'), backgroundColor: Colors.red),
      );
      Navigator.push(context, MaterialPageRoute(builder: (context) => const AuthPage()));
      return;
    }

    if (widget.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot favourite this item'), backgroundColor: Colors.red),
      );
      return;
    }

    final nextFav = !currentIsFavorite;
    ref.read(productDetailProvider(_providerKey).notifier).update((s) => s.copyWith(isFavorite: nextFav));

    try {
      if (!nextFav) {
        final response = await http.delete(
          Uri.parse('${AppConfig.apiUrl}/favorites?product_id=${widget.id}'),
          headers: ref.read(authRepositoryProvider).authHeaders,
        );
        if (response.statusCode == 200 && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Removed from Favorites'),
              backgroundColor: Colors.grey,
              duration: Duration(seconds: 1),
            ),
          );
        } else if (response.statusCode != 200) {
          throw Exception('Failed to remove: ${response.body}');
        }
      } else {
        final response = await http.post(
          Uri.parse('${AppConfig.apiUrl}/favorites'),
          headers: ref.read(authRepositoryProvider).authHeaders,
          body: jsonEncode({'product_id': widget.id}),
        );
        if (response.statusCode == 201 && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Added to Favorites!'),
              backgroundColor: Color(0xFF42A769),
              duration: Duration(seconds: 1),
            ),
          );
        } else if (response.statusCode != 201) {
          throw Exception('Failed to add: ${response.body}');
        }
      }
    } catch (_) {
      if (mounted) {
        ref.read(productDetailProvider(_providerKey).notifier).update(
              (s) => s.copyWith(isFavorite: !nextFav),
            );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not update favorites. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteReview(String reviewId, int index) async {
    final confirm = await showAppConfirmDialog(
      context,
      title: 'Delete Review',
      message: 'Are you sure you want to delete this review?',
      confirmLabel: 'Delete',
    );
    if (!confirm) return;
    try {
      final response = await http.delete(
        Uri.parse('${AppConfig.apiUrl}/reviews?review_id=$reviewId'),
        headers: ref.read(authRepositoryProvider).authHeaders,
      );
      if (response.statusCode == 200 && mounted) {
        ref.read(productDetailProvider(_providerKey).notifier).update((s) {
          final updated = List<Map<String, dynamic>>.from(s.reviews);
          updated.removeAt(index);
          return s.copyWith(reviews: updated);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review deleted'), backgroundColor: Colors.green),
        );
      } else {
        throw Exception('Failed to delete review: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error deleting review: $e');
    }
  }

  Future<void> _editReviewDialog(Map<String, dynamic> review, int index) async {
    final editController = TextEditingController(text: review['comment'] ?? '');
    int editRating = review['rating'] ?? 5;
    await showDialog(
      context: context,
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Review'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (starIndex) {
                      return IconButton(
                        icon: Icon(
                          Icons.star_rounded,
                          color: starIndex < editRating ? Colors.orange : Colors.grey.shade300,
                          size: 32,
                        ),
                        onPressed: () => setDialogState(() => editRating = starIndex + 1),
                      );
                    }),
                  ),
                  TextField(
                    controller: editController,
                    maxLines: 3,
                    decoration: const InputDecoration(hintText: 'Share your experience...'),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(dialogCtx), child: const Text('Cancel')),
                TextButton(
                  onPressed: () async {
                    if (editController.text.trim().isEmpty) return;
                    Navigator.pop(dialogCtx);
                    try {
                      final response = await http.patch(
                        Uri.parse('${AppConfig.apiUrl}/reviews'),
                        headers: ref.read(authRepositoryProvider).authHeaders,
                        body: jsonEncode({
                          'review_id': review['id'],
                          'comment': editController.text.trim(),
                          'rating': editRating,
                        }),
                      );
                      if (response.statusCode == 200 && mounted) {
                        ref.read(productDetailProvider(_providerKey).notifier).update((s) {
                          final updated = List<Map<String, dynamic>>.from(s.reviews);
                          updated[index] = {
                            ...updated[index],
                            'comment': editController.text.trim(),
                            'rating': editRating,
                          };
                          return s.copyWith(reviews: updated);
                        });
                      } else {
                        throw Exception('Failed to update review: ${response.body}');
                      }
                    } catch (e) {
                      debugPrint('Error updating review: $e');
                    }
                  },
                  child: const Text('Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _submitReview() async {
    if (_reviewController.text.trim().isEmpty) return;
    if (!ref.read(authRepositoryProvider).isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to review'), backgroundColor: Colors.red),
      );
      Navigator.push(context, MaterialPageRoute(builder: (context) => const AuthPage()));
      return;
    }

    final experience = _reviewController.text.trim();
    final rating = ref.read(productDetailProvider(_providerKey)).selectedRating;
    FocusScope.of(context).unfocus();

    try {
      final response = await http.post(
        Uri.parse('${AppConfig.apiUrl}/reviews'),
        headers: ref.read(authRepositoryProvider).authHeaders,
        body: jsonEncode({
          'product_id': widget.id,
          'comment': experience,
          'rating': rating,
        }),
      );

      if (response.statusCode == 201 && mounted) {
        final data = jsonDecode(response.body);
        final newRev = data['data'];
        final user = ref.read(authRepositoryProvider).currentUser;

        ref.read(productDetailProvider(_providerKey).notifier).update((s) {
          final updated = List<Map<String, dynamic>>.from(s.reviews);
          updated.insert(0, {
            'id': newRev['id'],
            'user_id': user!['id'],
            'comment': experience,
            'rating': rating,
            'users': {
              'name': user['name'] ?? 'You',
              'avatar_url': user['avatar_url'] ??
                  'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=100&q=80',
            },
            'created_at': DateTime.now().toIso8601String(),
          });
          return s.copyWith(reviews: updated, selectedRating: 5);
        });
        _reviewController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Review submitted successfully!'),
            backgroundColor: Color(0xFF42A769),
          ),
        );
      }
    } catch (_) {
      debugPrint('Could not submit review. Please try again.');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not submit review. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _openRelatedProduct(dynamic product, String price, String originalPrice) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailPage(
          id: product['id'],
          image: product['image_url'] ?? '',
          title: product['title'] ?? '',
          price: price,
          unit: product['unit'] ?? '',
          originalPrice: originalPrice,
          description: product['description'],
          rating: product['avg_rating'],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final detailState = ref.watch(productDetailProvider(_providerKey));
    final currentUserId = ref.read(authRepositoryProvider).currentUser?['id']?.toString();

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              ProductDetailSliverAppBar(
                image: widget.image,
                isFavorite: detailState.isFavorite,
                onBack: () => Navigator.pop(context),
                onShare: () => ShareProductBottomSheet.show(
                  context,
                  title: widget.title,
                  image: widget.image,
                  price: widget.price,
                ),
                onToggleFavorite: () => _toggleFavorite(detailState.isFavorite),
              ),
              SliverToBoxAdapter(
                child: Container(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 70, top: 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProductDetailInfoSection(
                          title: widget.title,
                          price: widget.price,
                          unit: widget.unit,
                          originalPrice: widget.originalPrice,
                          description: widget.description,
                          rating: widget.rating,
                          quantity: detailState.quantity,
                          onDecrement: () {
                            if (detailState.quantity > 1) {
                              ref.read(productDetailProvider(_providerKey).notifier).update(
                                    (s) => s.copyWith(quantity: s.quantity - 1),
                                  );
                            }
                          },
                          onIncrement: () {
                            ref.read(productDetailProvider(_providerKey).notifier).update(
                                  (s) => s.copyWith(quantity: s.quantity + 1),
                                );
                          },
                        ),
                        const Divider(color: Color(0xFFEEEEEE), thickness: 1, height: 32),
                        ProductDetailReviewsSection(
                          reviews: detailState.reviews,
                          isLoadingReviews: detailState.isLoadingReviews,
                          selectedRating: detailState.selectedRating,
                          currentUserId: currentUserId,
                          reviewController: _reviewController,
                          onSeeAll: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ProductReviewsPage(
                                  productName: widget.title,
                                  productId: widget.id,
                                ),
                              ),
                            );
                          },
                          onSelectRating: (rating) {
                            ref.read(productDetailProvider(_providerKey).notifier).update(
                                  (s) => s.copyWith(selectedRating: rating),
                                );
                          },
                          onSubmitReview: _submitReview,
                          onEditReview: _editReviewDialog,
                          onDeleteReview: _deleteReview,
                        ),
                        const SizedBox(height: 32),
                        ProductDetailRelatedSection(
                          sectionTitle: 'Similar to ${widget.title}',
                          items: detailState.similarProducts,
                          parentTitle: widget.title,
                          parentImage: widget.image,
                          parentPrice: widget.price,
                          onOpenProduct: _openRelatedProduct,
                        ),
                        const SizedBox(height: 32),
                        ProductDetailRelatedSection(
                          sectionTitle: 'You may also like',
                          items: detailState.youMayAlsoLike,
                          parentTitle: widget.title,
                          parentImage: widget.image,
                          parentPrice: widget.price,
                          onOpenProduct: _openRelatedProduct,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ProductDetailBottomBar(
              price: widget.price,
              onAddToCart: () {
                ref.read(cartStateProvider).addToCart(context, widget.id, quantity: detailState.quantity);
              },
              onBuyNow: () {
                ref.read(cartStateProvider).addToCart(context, widget.id, quantity: detailState.quantity);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CartPage()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
