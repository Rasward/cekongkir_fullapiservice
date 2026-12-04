import 'dart:async';
import 'package:flutter/material.dart';
import '../models/province.dart';
import '../models/city.dart';
import '../models/cost.dart';
import '../services/service_rajaongkir.dart';

class OngkirProvider with ChangeNotifier {
  final RajaOngkirService _service = RajaOngkirService();
  Timer? _debounceTimer;

  // ================================
  // DATA LISTS
  // ================================
  List<Province> _provinces = [];
  List<City> _originCities = [];
  List<City> _destinationCities = [];
  List<ShippingCost> _costs = [];

  // ================================
  // SELECTED VALUES
  // ================================
  Province? _selectedOriginProvince;
  City? _selectedOriginCity;
  Province? _selectedDestProvince;
  City? _selectedDestCity;
  int _weight = 1000;
  double _weightKg = 1.0;

  // Paket pengiriman terpilih
  ShippingCost? _selectedCost;
  String? _errorMessage;

  // ================================
  // LOADING STATES
  // ================================
  bool _isLoadingProvinces = false;
  bool _isLoadingOriginCities = false;
  bool _isLoadingDestCities = false;
  bool _isLoadingCosts = false;

  // ================================
  // GETTERS
  // ================================
  List<Province> get provinces => _provinces;
  List<City> get originCities => _originCities;
  List<City> get destinationCities => _destinationCities;
  List<ShippingCost> get costs => _costs;

  Province? get selectedOriginProvince => _selectedOriginProvince;
  City? get selectedOriginCity => _selectedOriginCity;
  Province? get selectedDestProvince => _selectedDestProvince;
  City? get selectedDestCity => _selectedDestCity;
  int get weight => _weight;
  double get weightKg => _weightKg;

  ShippingCost? get selectedCost => _selectedCost;
  String? get errorMessage => _errorMessage;

  bool get isLoadingProvinces => _isLoadingProvinces;
  bool get isLoadingOriginCities => _isLoadingOriginCities;
  bool get isLoadingDestCities => _isLoadingDestCities;
  bool get isLoadingCosts => _isLoadingCosts;

  // Ongkos kirim keseluruhan murni dari respons API
  int get totalCost => _selectedCost?.cost ?? 0;

  // ================================
  // FETCH PROVINCES
  // ================================
  Future<void> fetchProvinces() async {
    _isLoadingProvinces = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _provinces = await _service.getProvinces();
    } catch (e) {
      _errorMessage = 'Gagal memuat provinsi: $e';
      _provinces = [];
    } finally {
      _isLoadingProvinces = false;
      notifyListeners();
    }
  }

  // ================================
  // FETCH ORIGIN CITIES
  // ================================
  Future<void> fetchOriginCities(String provinceId) async {
    _isLoadingOriginCities = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _originCities = await _service.getCities(provinceId);
    } catch (e) {
      _errorMessage = 'Gagal memuat kota asal: $e';
      _originCities = [];
    } finally {
      _isLoadingOriginCities = false;
      notifyListeners();
    }
  }

  // ================================
  // FETCH DESTINATION CITIES
  // ================================
  Future<void> fetchDestinationCities(String provinceId) async {
    _isLoadingDestCities = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _destinationCities = await _service.getCities(provinceId);
    } catch (e) {
      _errorMessage = 'Gagal memuat kota tujuan: $e';
      _destinationCities = [];
    } finally {
      _isLoadingDestCities = false;
      notifyListeners();
    }
  }

  // ================================
  // CHECK SHIPPING COST
  // ================================
  Future<String?> checkShippingCost() async {
    if (_selectedOriginCity == null ||
        _selectedDestCity == null ||
        _weight <= 0) {
      return 'Mohon lengkapi kota asal, kota tujuan, dan berat paket.';
    }

    _isLoadingCosts = true;
    _costs = [];
    _selectedCost = null;
    _errorMessage = null;
    notifyListeners();

    try {
      _costs = await _service.checkCost(
        origin: _selectedOriginCity!.id,
        destination: _selectedDestCity!.id,
        weight: _weight,
      );

      if (_costs.isNotEmpty) {
        _selectedCost = _costs.first;
      }
      return null;
    } catch (e) {
      _errorMessage = 'Gagal menghitung ongkir: $e';
      return _errorMessage;
    } finally {
      _isLoadingCosts = false;
      notifyListeners();
    }
  }

  // Pemicu otomatis (reactive) saat origin, destination, atau weight valid
  void _autoTriggerCheckCost() {
    if (_selectedOriginCity != null &&
        _selectedDestCity != null &&
        _weight > 0) {
      checkShippingCost();
    }
  }

  // ================================
  // SETTERS / UPDATERS
  // ================================
  void setOriginProvince(Province? province) {
    _selectedOriginProvince = province;
    _selectedOriginCity = null;
    _originCities = [];
    _costs = [];
    _selectedCost = null;
    notifyListeners();

    if (province != null) {
      fetchOriginCities(province.provinceId);
    }
  }

  void setOriginCity(City? city) {
    _selectedOriginCity = city;
    notifyListeners();
    _autoTriggerCheckCost();
  }

  void setDestProvince(Province? province) {
    _selectedDestProvince = province;
    _selectedDestCity = null;
    _destinationCities = [];
    _costs = [];
    _selectedCost = null;
    notifyListeners();

    if (province != null) {
      fetchDestinationCities(province.provinceId);
    }
  }

  void setDestCity(City? city) {
    _selectedDestCity = city;
    notifyListeners();
    _autoTriggerCheckCost();
  }

  void setWeightKg(double weightKg) {
    _weightKg = weightKg <= 0 ? 0.1 : weightKg;
    _weight = (_weightKg * 1000).round();
    if (_weight < 1) _weight = 1;
    notifyListeners();

    // Debounce 500ms agar tidak spam API saat user mengetik angka berat
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _autoTriggerCheckCost();
    });
  }

  void setWeight(int weight) {
    _weight = weight <= 0 ? 1 : weight;
    _weightKg = _weight / 1000.0;
    notifyListeners();

    // Debounce 500ms agar tidak spam API saat user mengetik angka berat
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _autoTriggerCheckCost();
    });
  }

  void setSelectedCost(ShippingCost? cost) {
    _selectedCost = cost;
    notifyListeners();
  }

  // ================================
  // RESET SEMUA FORM
  // ================================
  void reset() {
    _debounceTimer?.cancel();
    _selectedOriginProvince = null;
    _selectedOriginCity = null;
    _selectedDestProvince = null;
    _selectedDestCity = null;
    _selectedCost = null;

    _weight = 1000;
    _weightKg = 1.0;
    _originCities = [];
    _destinationCities = [];
    _costs = [];
    _errorMessage = null;

    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
