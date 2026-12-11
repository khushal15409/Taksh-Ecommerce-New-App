import 'package:json_annotation/json_annotation.dart';
import 'package:taksh_e_commerce/core/utils/typedef.dart';
import 'package:taksh_e_commerce/features/home/domain/entities/banner_entity.dart';

part 'banner_model.g.dart';

/// Model for Banner data from API
@JsonSerializable(fieldRename: FieldRename.snake)
class BannerModel extends BannerEntity {
  const BannerModel({
    required super.id,
    required super.title,
    required super.imageUrl,
    required super.position,
    super.type,
    required super.redirectType,
    super.redirectId,
    super.afterSectionName,
    super.mediaType,
    super.videoUrl,
  });

  // Older API responses have no `type`; default it so parsing never fails.
  // media_type / video_url are read here (not by the generated code), and are
  // optional: older servers send neither, which means a picture.
  factory BannerModel.fromJson(DataMap json) {
    final base = _$BannerModelFromJson({...json, 'type': json['type'] ?? 'standard'});
    final media = json['media_type']?.toString().trim().toLowerCase();
    final video = json['video_url']?.toString().trim();
    return BannerModel(
      id: base.id,
      title: base.title,
      imageUrl: base.imageUrl,
      position: base.position,
      type: base.type,
      redirectType: base.redirectType,
      redirectId: base.redirectId,
      afterSectionName: base.afterSectionName,
      mediaType: (media == 'gif' || media == 'video') ? media! : 'image',
      videoUrl: (video == null || video.isEmpty || video == 'null') ? null : video,
    );
  }

  DataMap toJson() => {
        ..._$BannerModelToJson(this),
        'media_type': mediaType,
        'video_url': videoUrl,
      };

  /// Create from entity (for testing/mapping purposes)
  factory BannerModel.fromEntity(BannerEntity entity) {
    return BannerModel(
      id: entity.id,
      title: entity.title,
      imageUrl: entity.imageUrl,
      position: entity.position,
      type: entity.type,
      redirectType: entity.redirectType,
      redirectId: entity.redirectId,
      afterSectionName: entity.afterSectionName,
      mediaType: entity.mediaType,
      videoUrl: entity.videoUrl,
    );
  }
}
