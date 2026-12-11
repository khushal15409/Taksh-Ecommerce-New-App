import 'package:equatable/equatable.dart';

/// Response entity for a vendor join lead
class VendorJoinResponse extends Equatable {
  final int id;
  final String status;
  final String? createdAt;

  /// Server message (already localized by the API).
  final String message;

  const VendorJoinResponse({
    required this.id,
    required this.status,
    this.createdAt,
    required this.message,
  });

  @override
  List<Object?> get props => [id, status, createdAt, message];
}
