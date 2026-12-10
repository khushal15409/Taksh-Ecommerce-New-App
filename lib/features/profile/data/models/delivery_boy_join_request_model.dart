import 'package:taksh_e_commerce/core/utils/typedef.dart';
import 'package:taksh_e_commerce/features/profile/domain/entities/delivery_boy_join_request.dart';

/// Model class for delivery boy join request
class DeliveryBoyJoinRequestModel extends DeliveryBoyJoinRequest {
  const DeliveryBoyJoinRequestModel({
    required super.name,
    required super.mobile,
    super.email,
    super.address,
    super.city,
    super.pincode,
    super.vehicleType,
    super.description,
  });

  /// Convert from entity to model
  factory DeliveryBoyJoinRequestModel.fromEntity(
    DeliveryBoyJoinRequest entity,
  ) {
    return DeliveryBoyJoinRequestModel(
      name: entity.name,
      mobile: entity.mobile,
      email: entity.email,
      address: entity.address,
      city: entity.city,
      pincode: entity.pincode,
      vehicleType: entity.vehicleType,
      description: entity.description,
    );
  }

  /// Convert to form data map for API request
  DataMap toFormData() {
    final data = <String, dynamic>{
      'name': name,
      'mobile': mobile,
    };

    // Add optional fields only if they are not null and not empty
    void addIfPresent(String key, String? value) {
      if (value != null && value.isNotEmpty) data[key] = value;
    }

    addIfPresent('email', email);
    addIfPresent('address', address);
    addIfPresent('city', city);
    addIfPresent('pincode', pincode);
    addIfPresent('vehicle_type', vehicleType);
    addIfPresent('description', description);

    return data;
  }
}
