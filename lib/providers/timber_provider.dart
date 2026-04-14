import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../core/services/timber_service.dart';
import '../models/timber_model.dart';

class TimberProvider with ChangeNotifier {
  final TimberService _timberService = TimberService();

  bool _isLoading = false;
  String? _error;
  List<TimberModel> _listings = [];
  List<TimberModel> _myListings = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<TimberModel> get listings => _listings;
  List<TimberModel> get myListings => _myListings;

  Future<void> fetchListings() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _listings = await _timberService.getListings();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchMyListings() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      _myListings = await _timberService.getMyListings();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createListing({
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
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _timberService.createListing(
        title: title,
        description: description,
        woodType: woodType,
        length: length,
        width: width,
        thickness: thickness,
        quantity: quantity,
        unit: unit,
        pricePerUnit: pricePerUnit,
        location: location,
        images: images,
        isNegotiable: isNegotiable,
      );

      if (response.success) {
        // Refresh listings after creation
        await fetchListings();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.error ?? 'Failed to create listing';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'An unexpected error occurred: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateListing({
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
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final response = await _timberService.updateListing(
        id: id,
        title: title,
        description: description,
        woodType: woodType,
        length: length,
        width: width,
        thickness: thickness,
        quantity: quantity,
        unit: unit,
        pricePerUnit: pricePerUnit,
        location: location,
        images: images,
        isNegotiable: isNegotiable,
      );

      if (response.success) {
        // Refresh listings after update
        await fetchMyListings();
        await fetchListings();
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.error ?? 'Failed to update listing';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'An unexpected error occurred: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
