import 'dart:async';
import 'package:aula4_geocoder_api/models/estado_result.dart';
import 'package:aula4_geocoder_api/models/geocode_result.dart';
import 'package:aula4_geocoder_api/services/estado_service.dart';
import 'package:aula4_geocoder_api/services/nominatin_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
      ),
      home: HomePage()
    );
  }
}

class HomePage extends StatefulWidget{
  final NominatinService nominatinService = NominatinService();

  HomePage({
    super.key
  });

  @override
  State<HomePage> createState() => _HomePageState();

}

class _HomePageState extends State<HomePage> {
  Timer? _debounce;
  GeocodeResult? geocodeResult;
  List<EstadoResult> _estados = [];
  final EstadoService _estadoService = EstadoService();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadEstados();

    _searchController.addListener(() {
      if(_searchController.text.isEmpty) {
        setState(() {
          geocodeResult = null;
        });
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _loadEstados() async {
    try {
      final estados = await _estadoService.fetchAll();
      if (mounted) {
        setState(() {
          _estados = estados;
        });
      }
    } catch (e) {
      debugPrint('Erro ao carregar estados: $e');
    }
  }

  void _onSearchChanged(String? query) {
    if(_debounce?.isActive ?? false){
      _debounce?.cancel();
    }

    _debounce = Timer(
      const Duration(seconds: 4), 
      () async {
        geocodeResult = await widget.nominatinService.search(query);

        print(geocodeResult);

        if(geocodeResult == null){
          _searchController.clear();
        }

        setState(() {});
      }
    );
  }

  @override
  Widget build(BuildContext context) {
      return Scaffold(
        appBar: AppBar(
          title: Text('App Geocoder API'),
        ),
        body: Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  prefixIcon: const Icon(Icons.search_outlined),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _searchController.clear();
                      });
                  }, 
                  icon: const Icon(Icons.clear_outlined),
                  ),
                ),
                textInputAction: TextInputAction.search,
                controller: _searchController,
                onChanged: _onSearchChanged,
              ),
              geocodeResult == null
              ? const Expanded(child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16.0),
                  Text(
                    "Aguardando pesquisa...",
                    style: TextStyle(fontSize: 18.0),
                  )
                ]
              ))
              : Expanded(child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 2.0),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => MapPage(
                              geocodeResult: geocodeResult!,
                              estados: _estados,
                            ),
                          ),
                        );
                      }, 
                      child: Text('Visualizar Mapa')
                    ),
                  ),
                  Expanded(child: ListView(
                    children: geocodeResult!.getAttributes().map((entry) {
                      return Padding(
                        padding: EdgeInsets.symmetric(
                        vertical: 12.0, horizontal: 32,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              entry.key,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 12.0),
                            Expanded(child: Text(
                              entry.value.toString(),
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ))
              ]
            ))
          ],
        )
      )
    );
  }
}

class MapPage extends StatefulWidget{
  final GeocodeResult geocodeResult;
  final List<EstadoResult> estados;

  const MapPage({
    super.key, 
    required this.geocodeResult, 
    required this.estados
  });

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  double currentZoom = 5.0;
  MapController mapController = MapController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mapa Flutter'),
      ),
      body: FlutterMap(
        mapController: mapController,
        options: MapOptions(
          initialCenter: getLatLong(),
          initialZoom: currentZoom,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://basemaps.cartocdn.com/rastertiles/light_all/{z}/{x}/{y}.png',
            userAgentPackageName: 'br.edu.fema',
          ),
          MarkerLayer(markers: _buildMarkers())
      ]),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 12.0,
        children: [
          FloatingActionButton(
            heroTag: 'zooomIn',
            onPressed: () => zoomIn(),
            child: Icon(Icons.zoom_in_outlined),
          ),
          FloatingActionButton(
            heroTag: 'zooomOut',
            onPressed: () => zoomOut(),
            backgroundColor: Colors.grey,
            child: Icon(Icons.zoom_out_outlined),
          ),
          FloatingActionButton(
            heroTag: 'zooomRestore',
            onPressed: () => zoomRestore(),
            backgroundColor: Colors.orange,
            child: Icon(Icons.restore_outlined),
          ),
        ],
      ),
    );  
  }
  
  List<Marker> _buildMarkers() {
    // Marcador para a busca original
    final searchMarker = Marker(
        point: getLatLong(),
        child: Tooltip(
          message: widget.geocodeResult.displayName,
          child: GestureDetector(
            onTap: () {
              showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                        title: Text("Detalhes da Busca"),
                        content: Text(widget.geocodeResult.displayName),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text('Fechar'))
                        ],
                      ));
            },
            child: Icon(
              Icons.location_pin,
              size: 48,
              color: Colors.red,
            ),
          ),
        ));

    // Marcadores para os estados
    final stateMarkers = widget.estados.map((estado) {
      return Marker(
        point: LatLng(estado.latitude, estado.longitude),
        child: Tooltip(
          message: estado.nome,
          child: GestureDetector(
            onTap: () {
              showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                        title: Text("Detalhes do Estado"),
                        content: Text("Nome: ${estado.nome}\nUF: ${estado.uf}"),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text('Fechar'))
                        ],
                      ));
            },
            child: Icon(
              Icons.location_pin,
              size: 36,
              color: _generateColorForState(estado),
            ),
          ),
        ),
      );
    }).toList();

    return [searchMarker, ...stateMarkers];
  }

  Color _generateColorForState(EstadoResult estado) {
    // Gera uma cor única e consistente para cada estado usando o hashCode do nome.
    // A operação `| 0xFF000000` garante que a cor seja totalmente opaca.
    return Color(estado.nome.hashCode | 0xFF000000);
  }

  LatLng getLatLong() {
    return LatLng(
      double.parse(widget.geocodeResult.latitude),
      double.parse(widget.geocodeResult.longitude),
    );
  }

  void zoomIn(){
    currentZoom += 1.0;
    update();
  }

  void zoomOut(){
    currentZoom -= 1.0;
    update();
  }

  void zoomRestore(){
    currentZoom = 5.0;
    update();
  }

  void update() {
    mapController.move(getLatLong(), currentZoom);
  }

}
