import 'package:taksh_e_commerce/core/utils/typedef.dart';
import 'package:taksh_e_commerce/features/profile/domain/entities/vendor_join_response.dart';

/// Model class for vendor join lead response
class VendorJoinResponseModel extends VendorJoinResponse {
  const VendorJoinResponseModel({
    required super.id,
    required super.status,
    super.createdAt,
    required super.message,
  });

  /// Create from the API's `data` object plus the top-level `message`.
  factory VendorJoinResponseModel.fromJson(DataMap json, {String? message}) {
    return VendorJoinResponseModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'open',
      createdAt: json['created_at']?.toString(),
      message: message ?? '',
    );
  }

  /// Convert to JSON
  DataMap toJson() {
    return {
      'id': id,
      'status': status,
      'created_at': createdAt,
      'message': message,
    };
  }
}
