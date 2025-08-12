// https://nominatim.openstreetmap.org/search?q=Assis,%20SP&format=jsonv2&namedetails=0&addressdetails=1&limit=10

class GeocodeResult{
  final int placeId;
  final double importance;
  final String latitude;
  final String longitude;
  final String name;
  final String displayName;
  final Map<String, dynamic> address;

  GeocodeResult({
    required this.placeId,
    required this.importance,
    required this.latitude,
    required this.longitude,
    required this.name,
    required this.displayName,
    required this.address,
  });

  factory GeocodeResult.fromJson(Map<String, dynamic> json) {
    return GeocodeResult(
      placeId: json['place_id'],
      importance: json['importance'],
      latitude: json['lat'],
      longitude: json['lon'],
      name: json['name'],
      displayName: json['display_name'],
      address: json['address'],
    );
  }

  List<MapEntry<String, dynamic>> getAttributes() {
    return [
      MapEntry('Place Id', placeId),
      MapEntry('Importance', importance),
      MapEntry('Latitude', latitude),
      MapEntry('Longitude', longitude),
      MapEntry('Name', name),
      MapEntry('Display Name', displayName),
      MapEntry('Address', address),
    ];
  }

  @override
  String toString() {
    return '$placeId - $name - $latitude - $longitude';
  }
}