import 'dart:convert';
import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/widgets/page_parts.dart';

/// Модель пункта приёма с координатами и принимаемыми материалами.
class CollectionPoint {
  const CollectionPoint(this.name, this.position, this.materials);
  final String name;
  final LatLng position;
  final String materials;
}

/// Ищет пункты сортировки на карте или рядом с текущим местоположением.
class MapPage extends StatefulWidget {
  const MapPage({super.key});
  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final controller = MapController();
  final search = TextEditingController();
  LatLng center = const LatLng(43.2389, 76.8897);
  List<CollectionPoint> points = [];
  String filter = 'All', status = 'Search a city or use your location.';
  bool busy = false;
  @override
  void dispose() {
    controller.dispose();
    search.dispose();
    super.dispose();
  }

  /// Загружает точки карты и, при необходимости, определяет местоположение.
  Future<void> load({bool locate = false}) async {
    if (busy) return;
    setState(() {
      busy = true;
      status = 'Loading collection points…';
    });
    try {
      LatLng target;
      if (locate) {
        if (!await Geolocator.isLocationServiceEnabled()) {
          throw Exception('Location services are off.');
        }
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          throw Exception(
            'Location permission was denied. Search for a city instead.',
          );
        }
        final position = await Geolocator.getCurrentPosition();
        target = LatLng(position.latitude, position.longitude);
      } else {
        if (search.text.trim().isEmpty) {
          throw Exception('Enter a city or address.');
        }
        final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
          'q': search.text.trim(),
          'format': 'json',
          'limit': '1',
        });
        final response = await http
            .get(uri, headers: {'User-Agent': 'WastelessMobile/1.0'})
            .timeout(const Duration(seconds: 25));
        if (response.statusCode != 200) {
          throw Exception('Place search is unavailable.');
        }
        final results = jsonDecode(response.body) as List;
        if (results.isEmpty) throw Exception('Place not found.');
        target = LatLng(
          double.parse(results.first['lat'] as String),
          double.parse(results.first['lon'] as String),
        );
      }
      final query =
          '[out:json][timeout:25];nwr["amenity"="recycling"](around:5000,${target.latitude},${target.longitude});out center tags;';
      final response = await http
          .post(
            Uri.parse('https://overpass-api.de/api/interpreter'),
            body: {'data': query},
          )
          .timeout(const Duration(seconds: 40));
      if (response.statusCode != 200) {
        throw Exception('Collection data is temporarily unavailable.');
      }
      final elements =
          (jsonDecode(response.body) as Map<String, dynamic>)['elements']
              as List;
      final found = <CollectionPoint>[];
      for (final e in elements) {
        final coords = e['center'] ?? e;
        if (coords['lat'] == null || coords['lon'] == null) continue;
        final tags = (e['tags'] ?? {}) as Map<String, dynamic>;
        final types = tags.entries
            .where((t) => t.key.startsWith('recycling:') && t.value == 'yes')
            .map((t) => t.key.substring(10).replaceAll('_', ' '))
            .toList();
        found.add(
          CollectionPoint(
            tags['name'] as String? ?? 'Recycling point',
            LatLng(
              (coords['lat'] as num).toDouble(),
              (coords['lon'] as num).toDouble(),
            ),
            types.isEmpty ? 'Materials not listed' : types.join(', '),
          ),
        );
      }
      if (!mounted) return;
      setState(() {
        center = target;
        points = found;
        status = '${found.length} mapped points within 5 km';
      });
      controller.move(target, 13);
    } catch (e) {
      if (mounted) {
        setState(
          () => status = e is Exception
              ? e.toString().replaceFirst('Exception: ', '')
              : 'Could not load map data.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void details(CollectionPoint point) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(point.name, style: Theme.of(context).textTheme.titleLarge),
              Text(point.materials),
              const Text(
                'Confirm accepted materials with the collection operator.',
              ),
              FilledButton.icon(
                onPressed: () async {
                  final uri = Uri.parse(
                    'https://www.openstreetmap.org/directions?to=${point.position.latitude}%2C${point.position.longitude}',
                  );
                  if (!await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      ) &&
                      context.mounted) {
                    showMessage(context, 'Could not open directions.');
                  }
                },
                icon: const Icon(Icons.directions),
                label: const Text('Directions'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visible = points
        .where(
          (p) =>
              filter == 'All' ||
              p.materials.toLowerCase().contains(filter.toLowerCase()),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Recycling map')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: search,
            onSubmitted: (_) => load(),
            decoration: InputDecoration(
              hintText: 'City or address',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: busy ? null : () => load(),
                icon: const Icon(Icons.arrow_forward),
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: busy ? null : () => load(locate: true),
            icon: const Icon(Icons.my_location),
            label: const Text('Use my location'),
          ),
          Wrap(
            spacing: 6,
            children: [
              for (final f in [
                'All',
                'Plastic',
                'Paper',
                'Glass',
                'Batteries',
                'Electronics',
              ])
                ChoiceChip(
                  label: Text(f),
                  selected: filter == f,
                  onSelected: (_) => setState(() => filter = f),
                ),
            ],
          ),
          if (busy) const LinearProgressIndicator(),
          const SizedBox(height: 12),
          SizedBox(
            height: 300,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: FlutterMap(
                mapController: controller,
                options: MapOptions(initialCenter: center, initialZoom: 13),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.wasteless',
                  ),
                  MarkerLayer(
                    markers: [
                      for (final p in visible)
                        Marker(
                          point: p.position,
                          width: 42,
                          height: 42,
                          child: IconButton.filled(
                            onPressed: () => details(p),
                            icon: const Icon(Icons.recycling),
                          ),
                        ),
                    ],
                  ),
                  ExpandableAttributionLayer(
                    expandedBuilder: (context) =>
                        const Text('© OpenStreetMap contributors'),
                  ),
                ],
              ),
            ),
          ),
          Text(status),
          const Text(
            'Map data © OpenStreetMap contributors',
            style: TextStyle(fontSize: 12),
          ),
          for (final p in visible)
            FeatureTile(
              icon: Icons.recycling,
              title: p.name,
              subtitle: p.materials,
              onTap: () => details(p),
            ),
        ],
      ),
    );
  }
}
