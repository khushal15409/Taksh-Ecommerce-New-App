import 'package:taksh_e_commerce/core/constants/api_constants.dart';
import 'package:taksh_e_commerce/core/network/api_client.dart';
import 'package:taksh_e_commerce/features/profile/data/models/vendor_join_request_model.dart';
import 'package:taksh_e_commerce/features/profile/data/models/vendor_join_response_model.dart';

/// Remote data source for vendor operations
abstract class VendorRemoteDataSource {
  /// Submit a vendor join lead to the server
  Future<VendorJoinResponseModel> submitJoinRequest(
    VendorJoinRequestModel request,
  );
}

/// Implementation of [VendorRemoteDataSource]
class VendorRemoteDataSourceImpl implements VendorRemoteDataSource {
  final ApiClient apiClient;

  VendorRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<VendorJoinResponseModel> submitJoinRequest(
    VendorJoinRequestModel request,
  ) async {
    final response = await apiClient.post(
      ApiConstants.vendorJoinRequest,
      data: request.toFormData(),
    );

    final body = response.data as Map<String, dynamic>;
    final data = (body['data'] as Map?)?.cast<String, dynamic>() ?? const {};
    return VendorJoinResponseModel.fromJson(
      data,
      message: body['message']?.toString(),
    );
  }
}
