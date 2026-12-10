import 'package:equatable/equatable.dart';

/// Request entity for delivery boy join request (a lead: the Taksh team
/// contacts the applicant and registers them in the panel).
class DeliveryBoyJoinRequest extends Equatable {
  final String name;
  final String mobile;
  final String? email;
  final String? address;
  final String? city;
  final String? pincode;

  /// One of: motorcycle, scooter, bicycle, none.
  final String? vehicleType;
  final String? description;

  const DeliveryBoyJoinRequest({
    required this.name,
    required this.mobile,
    this.email,
    this.address,
    this.city,
    this.pincode,
    this.vehicleType,
    this.description,
  });

  @override
  List<Object?> get props => [
        name,
        mobile,
        email,
        address,
        city,
        pincode,
        vehicleType,
        description,
      ];
}
