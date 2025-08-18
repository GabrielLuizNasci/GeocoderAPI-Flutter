// https://raw.githubusercontent.com/kelvins/municipios-brasileiros/refs/heads/main/json/estados.json

class EstadoResult {
  final int codigoUf;
  final String uf;
  final String nome;
  final double latitude;
  final double longitude;

  EstadoResult({
    required this.codigoUf,
    required this.uf,
    required this.nome,
    required this.latitude,
    required this.longitude,
  });

  factory EstadoResult.fromJson(Map<String, dynamic> json) {
    return EstadoResult(
      codigoUf: json['codigo_uf'],
      uf: json['uf'],
      nome: json['nome'],
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  @override
  String toString() {
    return '$codigoUf - $nome - $latitude - $longitude';
  }
}