import 'package:taksh_e_commerce/core/utils/typedef.dart';
import 'package:taksh_e_commerce/features/profile/domain/entities/vendor_join_request.dart';

/// Model class for vendor join lead request
class VendorJoinRequestModel extends VendorJoinRequest {
  const VendorJoinRequestModel({
    required super.name,
    required super.mobile,
    super.email,
    required super.businessName,
    super.businessCategory,
    required super.city,
    super.address,
    super.pincode,
    super.description,
  });

  /// Convert from entity to model
  factory VendorJoinRequestModel.fromEntity(VendorJoinRequest entity) {
    return VendorJoinRequestModel(
      name: entity.name,
      mobile: entity.mobile,
      email: entity.email,
      businessName: entity.businessName,
      businessCategory: entity.businessCategory,
      city: entity.city,
      address: entity.address,
      pincode: entity.pincode,
      description: entity.description,
    );
  }

  /// Convert to form data map for API request
  DataMap toFormData() {
    final data = <String, dynamic>{
      'name': name,
      'mobile': mobile,
      'business_name': businessName,
      'city': city,
    };

    void addIfPresent(String key, String? value) {
      if (value != null && value.isNotEmpty) data[key] = value;
    }

    addIfPresent('email', email);
    addIfPresent('business_category', businessCategory);
    addIfPresent('address', address);
    addIfPresent('pincode', pincode);
    addIfPresent('description', description);

    return data;
  }
}
