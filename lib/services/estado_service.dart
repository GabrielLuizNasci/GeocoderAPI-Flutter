import 'dart:convert';
import 'package:aula4_geocoder_api/models/estado_result.dart';
import 'package:http/http.dart' as http;

class EstadoService {
  // singleton - Padrão de design que garante uma única instância desta classe.

  static final EstadoService _instance = EstadoService._internal();

  EstadoService._internal();

  factory EstadoService() {
    return _instance;
  }

  final _url = 'raw.githubusercontent.com';
  final _path = '/kelvins/municipios-brasileiros/main/json/estados.json';

  Future<List<EstadoResult>> fetchAll() async {
    final response = await http.get(
      Uri.https(_url, _path),
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = json.decode(response.body);

      if (data.isNotEmpty) {
        return data.map((json) => EstadoResult.fromJson(json)).toList();
      }
      return [];
    }
    throw Exception('Falha ao carregar os estados');
  }
}