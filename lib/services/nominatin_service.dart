import 'dart:convert';
import 'package:aula4_geocoder_api/models/geocode_result.dart';
import 'package:http/http.dart' as http;

class NominatinService {
  // singleton - Padrão de design que garante uma única instância desta classe.

  static final NominatinService _instance = NominatinService._internal();

  NominatinService._internal();

  factory NominatinService() {
    return _instance;
  }

  Future<GeocodeResult?> search(String? query) async {
    if (query == null || query.isEmpty) {
      return null;
    }

    final params = {
      'q': query,
      'format': 'jsonv2',
      'namedetails': '0',
      'addressdetails': '1',
      'limit': '1',
    };

    final response = await http.get(
      Uri.https('nominatim.openstreetmap.org', '/search', params)
    );

    if(response.statusCode == 200){
      final List<dynamic> data = json.decode(response.body);

      if(data.isNotEmpty){
        return GeocodeResult.fromJson(data[0]);
      }
      return null;
    }
    return null;
  }
}