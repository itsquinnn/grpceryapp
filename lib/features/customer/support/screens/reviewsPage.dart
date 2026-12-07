import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:app/core/config/appConfig.dart';
import 'package:app/core/di/injection.dart';
import 'package:app/core/network/httpClient.dart' as http;
import 'package:app/core/widgets/app_confirm_dialog.dart';
import 'package:app/features/customer/support/providers/supportProviders.dart';
import 'package:app/features/customer/support/widgets/reviewCard.dart';

class ReviewsPage extends ConsumerWidget {
  const ReviewsPage({super.key});

  Future<void> _deleteReview(
    BuildContext context,
    WidgetRef ref,
    String reviewId,
  ) async {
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
      if (response.statusCode == 200) {
        ref.invalidate(myReviewsFutureProvider);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Review deleted successfully'),
              backgroundColor: Color(0xFF42A769),
            ),
          );
        }
      } else {
        throw Exception('Failed to delete review: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error deleting review: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting review: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _editReview(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> review,
  ) async {
    final updated = await showEditReviewDialog(
      context,
      initialComment: (review['comment'] ?? '').toString(),
      initialRating: (review['rating'] as int?) ?? 5,
    );
    if (updated == null) return;

    try {
      final response = await http.patch(
        Uri.parse('${AppConfig.apiUrl}/reviews'),
        headers: ref.read(authRepositoryProvider).authHeaders,
        body: jsonEncode({
          'review_id': review['id'],
          'comment': updated.comment,
          'rating': updated.rating,
        }),
      );

      if (response.statusCode == 200) {
        ref.invalidate(myReviewsFutureProvider);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Review updated'),
              backgroundColor: Color(0xFF42A769),
            ),
          );
        }
      } else {
        throw Exception('Failed to update review: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error updating review: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating review: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviewsAsync = ref.watch(myReviewsFutureProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAFAFA),
        appBar: AppBar(
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF2D2D2D),
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'My Reviews',
            style: TextStyle(
              color: Color(0xFF1E2022),
              fontWeight: FontWeight.w900,
              fontSize: 20,
              letterSpacing: -0.5,
            ),
          ),
          centerTitle: true,
        ),
        body: reviewsAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: Color(0xFF42A769)),
          ),
          error: (err, _) => Center(child: Text('Error loading reviews: $err')),
          data: (reviews) {
            if (reviews.isEmpty) {
              return const Center(
                child: Text(
                  'You have not reviewed any products yet.',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              itemCount: reviews.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                final review = reviews[index];
                return ReviewCard(
                  review: review,
                  onEdit: () => _editReview(context, ref, review),
                  onDelete: () =>
                      _deleteReview(context, ref, review['id'].toString()),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
