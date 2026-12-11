import 'dart:io' show Platform;

import 'package:package_info_plus/package_info_plus.dart';
import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/di/injector.dart';
import 'package:taksh_e_commerce/core/error/exceptions.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';

/// The user's rating & review of the Taksh app.
class AppReview {
  final int rating;
  final String? review;
  final String? createdAt;

  const AppReview({required this.rating, this.review, this.createdAt});

  factory AppReview.fromJson(Map<String, dynamic> json) => AppReview(
        rating: ((json['rating'] as num?)?.toInt() ?? 5).clamp(1, 5).toInt(),
        review: (json['review'] as String?)?.trim().isEmpty ?? true
            ? null
            : (json['review'] as String).trim(),
        createdAt: json['created_at']?.toString(),
      );
}

/// Thrown by [AppReviewApi.submit] when the user has already reviewed.
class AppReviewAlreadySubmitted implements Exception {
  const AppReviewAlreadySubmitted();
}

/// `GET/POST /api/app-review` — one review per user.
class AppReviewApi {
  final ApiClient _client;

  AppReviewApi([ApiClient? client]) : _client = client ?? getIt<ApiClient>();

  /// The current user's review, or null if they have not reviewed yet.
  Future<AppReview?> mine() async {
    final res = await _client.get(ApiConstants.appReview);
    final body = res.data;
    final data = body is Map ? body['data'] : null;
    final review = data is Map ? data['review'] : null;
    if (review is Map) {
      return AppReview.fromJson(review.cast<String, dynamic>());
    }
    return null;
  }

  /// Submits the review. Throws [AppReviewAlreadySubmitted] on 409.
  Future<AppReview> submit({required int rating, String? review}) async {
    String? version;
    try {
      version = (await PackageInfo.fromPlatform()).version;
    } catch (_) {
      version = null;
    }

    final payload = <String, dynamic>{
      'rating': rating,
      if (review != null && review.trim().isNotEmpty) 'review': review.trim(),
      'platform': Platform.isIOS ? 'ios' : 'android',
      if (version != null && version.isNotEmpty) 'app_version': version,
    };

    try {
      final res = await _client.post(ApiConstants.appReview, data: payload);
      final body = res.data;
      final data = body is Map ? body['data'] : null;
      final saved = data is Map ? data['review'] : null;
      if (saved is Map) {
        return AppReview.fromJson(saved.cast<String, dynamic>());
      }
      return AppReview(rating: rating, review: review?.trim());
    } on AppException catch (e) {
      if (e.statusCode == 409) throw const AppReviewAlreadySubmitted();
      rethrow;
    }
  }
}
