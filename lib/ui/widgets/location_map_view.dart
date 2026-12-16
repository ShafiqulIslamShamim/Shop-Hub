import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

/// Small read-only map used on order details to show the delivery pin.
class LocationMapView extends StatelessWidget {
  const LocationMapView({
    super.key,
    required this.latitude,
    required this.longitude,
    this.height = 240,
    this.markerColor = Colors.red,
    this.interactive = true,
  });

  final double latitude;
  final double longitude;
  final double height;
  final Color markerColor;

  /// Set false for thumbnails so they don't swallow taps from the parent.
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final point = LatLng(latitude, longitude);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: point,
            initialZoom: 16,
            interactionOptions: InteractionOptions(
              flags: interactive
                  ? InteractiveFlag.all & ~InteractiveFlag.rotate
                  : InteractiveFlag.none,
            ),
          ),
          children: <Widget>[
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              maxZoom: 19,
            ),
            SimpleAttributionLayer.singleLink(
              text: '© OpenStreetMap contributors',
            ),
            MarkerLayer(
              markers: <Marker>[
                Marker(
                  point: point,
                  width: 44,
                  height: 44,
                  child: Icon(Icons.location_pin, color: markerColor, size: 44),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
