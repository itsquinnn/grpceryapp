import 'package:flutter/material.dart';

class ProductDetailReviewsSection extends StatelessWidget {
  final List<Map<String, dynamic>> reviews;
  final bool isLoadingReviews;
  final int selectedRating;
  final String? currentUserId;
  final TextEditingController reviewController;
  final VoidCallback onSeeAll;
  final ValueChanged<int> onSelectRating;
  final VoidCallback onSubmitReview;
  final void Function(Map<String, dynamic> review, int index) onEditReview;
  final void Function(String reviewId, int index) onDeleteReview;

  const ProductDetailReviewsSection({
    super.key,
    required this.reviews,
    required this.isLoadingReviews,
    required this.selectedRating,
    required this.currentUserId,
    required this.reviewController,
    required this.onSeeAll,
    required this.onSelectRating,
    required this.onSubmitReview,
    required this.onEditReview,
    required this.onDeleteReview,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Reviews (${reviews.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              GestureDetector(
                onTap: onSeeAll,
                child: const Row(
                  children: [
                    Text(
                      'See All',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF42A769),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: Color(0xFF42A769), size: 20),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isLoadingReviews)
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Center(child: CircularProgressIndicator(color: Color(0xFF42A769))),
            )
          else if (reviews.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'No reviews yet. Be the first to review!',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            ...reviews.take(3).toList().asMap().entries.map((entry) {
              final index = entry.key;
              final review = entry.value;
              final user = review['users'] ?? {};
              final name = user['name'] ?? 'User';
              final image = user['avatar_url'] != null && user['avatar_url'].toString().isNotEmpty
                  ? user['avatar_url']
                  : 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=100&q=80';
              final rating = review['rating'] ?? 5;
              final comment = review['experience'] ?? review['comment'] ?? '';
              final time = review['created_at'] != null
                  ? review['created_at'].toString().substring(0, 10)
                  : 'Just now';

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildReviewItem(
                  review: review,
                  index: index,
                  name: name,
                  image: image,
                  rating: rating,
                  time: time,
                  comment: comment,
                ),
              );
            }),
          const SizedBox(height: 8),
          _buildWriteReviewSection(),
        ],
      ),
    );
  }

  Widget _buildReviewItem({
    required Map<String, dynamic> review,
    required int index,
    required String name,
    required String image,
    required int rating,
    required String time,
    required String comment,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEEEEEE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(backgroundImage: NetworkImage(image), radius: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: List.generate(5, (starIdx) {
                        return Icon(
                          starIdx < rating ? Icons.star : Icons.star_border,
                          color: Colors.orange,
                          size: 14,
                        );
                      }),
                    ),
                  ],
                ),
              ),
              Text(time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              if (currentUserId != null && review['user_id'] == currentUserId)
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.more_vert, color: Colors.grey, size: 20),
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEditReview(review, index);
                    } else if (value == 'delete') {
                      onDeleteReview(review['id'], index);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            comment,
            style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildWriteReviewSection() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.withValues(alpha: 0.1))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Write a Review',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Row(
            children: List.generate(5, (index) {
              return GestureDetector(
                onTap: () => onSelectRating(index + 1),
                child: Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Icon(
                    index < selectedRating ? Icons.star : Icons.star_border,
                    color: Colors.orange,
                    size: 24,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: reviewController,
                  maxLines: 3,
                  minLines: 1,
                  decoration: InputDecoration(
                    hintText: 'Share your experience...',
                    hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
                    filled: true,
                    fillColor: const Color(0xFFF5F5F5),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              InkWell(
                onTap: onSubmitReview,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: const BoxDecoration(
                    color: Color(0xFF42A769),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.send, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
