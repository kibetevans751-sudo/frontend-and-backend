import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import '../constants/api_endpoints.dart';
import 'api_service.dart';
import '../../models/timber_model.dart';

class TimberService {
  final ApiService _apiService = ApiService();

  // Get timber listings
  Future<List<TimberModel>> getListings() async {
    final response = await _apiService.get(ApiEndpoints.timberList);
    
    if (response.success && response.data != null) {
      // Backend pagination usually wraps data in a 'results' array.
      // If it doesn't, it might directly return a list.
      var data = response.data;
      List<dynamic> listingsData = [];
      
      if (data is Map && data.containsKey('results')) {
        listingsData = data['results'];
      } else if (data is List) {
        listingsData = data;
      }
      
      return listingsData.map((json) => TimberModel.fromJson(json)).toList();
    }
    
    throw Exception(response.error ?? 'Failed to load listings');
  }

  // Get current user's listings
  Future<List<TimberModel>> getMyListings() async {
    final response = await _apiService.get(ApiEndpoints.myListings);
    
    if (response.success && response.data != null) {
      var data = response.data;
      List<dynamic> listingsData = [];
      
      if (data is Map && data.containsKey('results')) {
        listingsData = data['results'];
      } else if (data is List) {
        listingsData = data;
      }
      
      return listingsData.map((json) => TimberModel.fromJson(json)).toList();
    }
    
    throw Exception(response.error ?? 'Failed to load your listings');
  }

  // Create new timber listing
  Future<ApiResponse> createListing({
    required String title,
    required String description,
    required String woodType,
    required double length,
    required double width,
    required double thickness,
    required int quantity,
    required String unit,
    required double pricePerUnit,
    required String location,
    List<XFile>? images,
    String? categoryId,
    String? qualityGrade,
    String? moistureContent,
    String? treatment,
    String? county,
    double? latitude,
    double? longitude,
    bool isNegotiable = true,
  }) async {
    final Map<String, String> fields = {
      'title': title,
      'description': description,
      'wood_type': woodType,
      'length': length.toString(),
      'width': width.toString(),
      'thickness': thickness.toString(),
      'quantity': quantity.toString(),
      'unit': unit,
      'price_per_unit': pricePerUnit.toString(),
      'location': location,
      'is_negotiable': isNegotiable.toString(),
    };

    if (categoryId != null && categoryId.isNotEmpty) fields['category'] = categoryId;
    if (qualityGrade != null && qualityGrade.isNotEmpty) fields['quality_grade'] = qualityGrade;
    if (moistureContent != null && moistureContent.isNotEmpty) fields['moisture_content'] = moistureContent;
    if (treatment != null && treatment.isNotEmpty) fields['treatment'] = treatment;
    if (county != null && county.isNotEmpty) fields['county'] = county;
    if (latitude != null) fields['latitude'] = latitude.toString();
    if (longitude != null) fields['longitude'] = longitude.toString();

    List<http.MultipartFile> multipartFiles = [];
    if (images != null && images.isNotEmpty) {
      for (var image in images) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          final file = http.MultipartFile.fromBytes(
            'uploaded_images',
            bytes,
            filename: image.name,
          );
          multipartFiles.add(file);
        } else {
          final file = await http.MultipartFile.fromPath(
            'uploaded_images',
            image.path,
          );
          multipartFiles.add(file);
        }
      }
    }

    return await _apiService.postMultipart(
      ApiEndpoints.timberCreate,
      fields: fields,
      files: multipartFiles,
    );
  }

  // Update existing timber listing
  Future<ApiResponse> updateListing({
    required String id,
    required String title,
    required String description,
    required String woodType,
    required double length,
    required double width,
    required double thickness,
    required int quantity,
    required String unit,
    required double pricePerUnit,
    required String location,
    List<XFile>? images,
    bool isNegotiable = true,
  }) async {
    final Map<String, String> fields = {
      'title': title,
      'description': description,
      'wood_type': woodType,
      'length': length.toString(),
      'width': width.toString(),
      'thickness': thickness.toString(),
      'quantity': quantity.toString(),
      'unit': unit,
      'price_per_unit': pricePerUnit.toString(),
      'location': location,
      'is_negotiable': isNegotiable.toString(),
    };

    List<http.MultipartFile> multipartFiles = [];
    if (images != null && images.isNotEmpty) {
      for (var image in images) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          final file = http.MultipartFile.fromBytes(
            'uploaded_images',
            bytes,
            filename: image.name,
          );
          multipartFiles.add(file);
        } else {
          final file = await http.MultipartFile.fromPath(
            'uploaded_images',
            image.path,
          );
          multipartFiles.add(file);
        }
      }
    }

    final endpoint = '${ApiEndpoints.timberUpdate}$id/update/';

    return await _apiService.patchMultipart(
      endpoint,
      fields: fields,
      files: multipartFiles.isNotEmpty ? multipartFiles : null,
    );
  }
}
