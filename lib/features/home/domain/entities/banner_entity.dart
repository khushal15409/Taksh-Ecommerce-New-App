import 'package:equatable/equatable.dart';

/// Banner entity representing promotional banners on home screen
class BannerEntity extends Equatable {
  final int id;
  final String title;
  final String imageUrl;
  final String position;

  /// standard | quick | service
  final String type;
  final String redirectType;
  final int? redirectId;

  /// For `home_middle` banners: name of the dashboard section the banner is
  /// shown below (null = default place).
  final String? afterSectionName;

  /// image | gif | video. For a video, [imageUrl] is its cover picture.
  final String mediaType;

  /// The video file of a video banner (null otherwise).
  final String? videoUrl;

  const BannerEntity({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.position,
    this.type = 'standard',
    required this.redirectType,
    this.redirectId,
    this.afterSectionName,
    this.mediaType = 'image',
    this.videoUrl,
  });

  /// A video banner that has a video to play.
  bool get isVideo => mediaType == 'video' && (videoUrl?.isNotEmpty ?? false);

  @override
  List<Object?> get props => [id, title, imageUrl, position, type, redirectType, redirectId, afterSectionName, mediaType, videoUrl];
}
