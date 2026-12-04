import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import '../models/province.dart';
import '../models/city.dart';
import '../models/cost.dart';

class RajaOngkirService {
  String get _apiKey => dotenv.env['RAJAONGKIR_API_KEY'] ?? '';
  String get _baseUrl =>
      dotenv.env['RAJAONGKIR_BASE_URL'] ?? 'https://rajaongkir.komerce.id/api/v1';

  Map<String, String> get _headers => {
        'key': _apiKey,
        'Accept': 'application/json',
      };

  Future<List<Province>> getProvinces() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/destination/province'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final data = decoded['data'];

        final List<dynamic> results = data is List
            ? data
            : (data is Map && data.containsKey('data') ? data['data'] : []);

        return results
            .map((item) => Province.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
            'Failed to load provinces: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error getProvinces: $e');
    }
  }

  Future<List<City>> getCities(String provinceId) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/destination/city/$provinceId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final data = decoded['data'];

        final List<dynamic> results = data is List
            ? data
            : (data is Map && data.containsKey('data') ? data['data'] : []);

        return results
            .map((item) => City.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
            'Failed to load cities: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error getCities: $e');
    }
  }

  // Pencarian destinasi langsung via API (alternatif dropdown bertingkat)
  Future<List<Map<String, dynamic>>> searchDestination(String keyword) async {
    if (keyword.trim().length < 3) return [];
    try {
      final encodedKeyword = Uri.encodeComponent(keyword.trim());
      final response = await http.get(
        Uri.parse(
            '$_baseUrl/destination/domestic-destination?search=$encodedKeyword&limit=20'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final data = decoded['data'];
        if (data is List) {
          return List<Map<String, dynamic>>.from(data);
        }
        return [];
      } else {
        throw Exception('Failed to search destination: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error searchDestination: $e');
    }
  }

  Future<List<ShippingCost>> checkCost({
    required String origin,
    required String destination,
    required int weight,
    String courier = 'jne:pos:tiki:jnt:sicepat',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/calculate/domestic-cost'),
        headers: {
          ..._headers,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'origin': origin,
          'destination': destination,
          'weight': weight.toString(),
          'courier': courier,
          'price': 'lowest',
        },
      );

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final List<dynamic> dataList =
            decoded['data'] is List ? decoded['data'] : [];

        final List<ShippingCost> results = [];
        for (final item in dataList) {
          final map = item as Map<String, dynamic>;
          if (map.containsKey('costs') && map['costs'] is List) {
            final courierCode = map['code']?.toString() ?? '';
            final courierName = map['name']?.toString() ?? '';
            final costsList = map['costs'] as List<dynamic>;
            for (final costItem in costsList) {
              final costMap = costItem as Map<String, dynamic>;
              results.add(ShippingCost(
                courierCode: courierCode,
                courierName: courierName,
                service: costMap['service']?.toString() ?? '',
                description: costMap['description']?.toString() ?? '',
                cost: _parseInt(costMap['cost']),
                etd: costMap['etd']?.toString() ?? '',
              ));
            }
          } else {
            results.add(ShippingCost(
              courierCode: map['code']?.toString() ?? '',
              courierName: map['name']?.toString() ?? '',
              service: map['service']?.toString() ?? '',
              description: map['description']?.toString() ?? '',
              cost: _parseInt(map['cost']),
              etd: map['etd']?.toString() ?? '',
            ));
          }
        }
        return results;
      } else {
        throw Exception(
            'Failed to check cost: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      throw Exception('Error checkCost: $e');
    }
  }

  int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }
}
