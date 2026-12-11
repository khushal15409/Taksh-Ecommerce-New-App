import 'package:equatable/equatable.dart';

/// Request entity for a vendor join lead.
///
/// Only contact and business basics — no documents. The Taksh team calls the
/// applicant and completes the registration on the vendor panel.
class VendorJoinRequest extends Equatable {
  final String name;
  final String mobile;
  final String? email;
  final String businessName;
  final String? businessCategory;
  final String city;
  final String? address;
  final String? pincode;
  final String? description;

  const VendorJoinRequest({
    required this.name,
    required this.mobile,
    this.email,
    required this.businessName,
    this.businessCategory,
    required this.city,
    this.address,
    this.pincode,
    this.description,
  });

  @override
  List<Object?> get props => [
        name,
        mobile,
        email,
        businessName,
        businessCategory,
        city,
        address,
        pincode,
        description,
      ];
}
