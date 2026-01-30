import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;

class MapPickerDialog extends StatefulWidget {
  final latlong.LatLng? initialDeparture;
  final latlong.LatLng? initialDestination;
  const MapPickerDialog({
    super.key,
    this.initialDeparture,
    this.initialDestination,
  });

  @override
  State<MapPickerDialog> createState() => _MapPickerDialogState();
}

class _MapPickerDialogState extends State<MapPickerDialog> {
  latlong.LatLng? _departure;
  latlong.LatLng? _destination;
  bool _selectingDeparture = true;
  double? _distanceKm;

  @override
  void initState() {
    super.initState();
    _departure = widget.initialDeparture;
    _destination = widget.initialDestination;
  }

  void _onMapTap(latlong.LatLng position) {
    setState(() {
      if (_selectingDeparture) {
        _departure = position;
        _selectingDeparture = false;
      } else {
        _destination = position;
        _selectingDeparture = true;
      }
      if (_departure != null && _destination != null) {
        _distanceKm = _calculateDistance(_departure!, _destination!);
      }
    });
  }

  double _calculateDistance(latlong.LatLng dep, latlong.LatLng dest) {
    final d = latlong.Distance();
    return d.as(latlong.LengthUnit.Kilometer, dep, dest);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text(
        'Sélectionner départ et destination',
        style: TextStyle(color: Colors.white),
      ),
      content: SizedBox(
        width: 350,
        height: 400,
        child: Column(
          children: [
            Expanded(
              child: FlutterMap(
                options: MapOptions(
                  center: _departure ?? latlong.LatLng(36.75, 3.06),
                  zoom: 7,
                  onTap: (tapPosition, point) => _onMapTap(point),
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                    subdomains: const ['a', 'b', 'c'],
                  ),
                  MarkerLayer(
                    markers: [
                      if (_departure != null)
                        Marker(
                          point: _departure!,
                          width: 40,
                          height: 40,
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.green,
                            size: 40,
                          ),
                        ),
                      if (_destination != null)
                        Marker(
                          point: _destination!,
                          width: 40,
                          height: 40,
                          child: const Icon(
                            Icons.flag,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                    ],
                  ),
                  if (_departure != null && _destination != null)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: [_departure!, _destination!],
                          color: Colors.blue,
                          strokeWidth: 4.0,
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (_departure == null || _destination == null)
              Text(
                _selectingDeparture
                    ? 'Touchez la carte pour choisir le point de départ.'
                    : 'Touchez la carte pour choisir la destination.',
                style: const TextStyle(color: Colors.white70),
              ),
            if (_departure != null && _destination != null)
              Column(
                children: [
                  Text(
                    'Distance: ${_distanceKm!.toStringAsFixed(2)} km',
                    style: const TextStyle(color: Colors.white),
                  ),
                  Text(
                    'Prix estimé: ${(_distanceKm! * 2).toStringAsFixed(0)} DA Par personne',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          child: const Text('Annuler', style: TextStyle(color: Colors.white70)),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed:
              _departure != null && _destination != null
                  ? () => Navigator.pop(context, {
                    'distance': _distanceKm,
                    'prix': (_distanceKm! * 2).toStringAsFixed(0),
                  })
                  : null,
          child: const Text('Valider', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
