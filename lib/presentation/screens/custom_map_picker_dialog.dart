import 'dart:convert';

import 'package:blood_link/presentation/widgets/custom_button_widget.dart';
import 'package:blood_link/themes/colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../core/constants/enums.dart';

class MapPickerDialog extends StatefulWidget {
  final LatLng? initialLocation;

  const MapPickerDialog({super.key, this.initialLocation});

  @override
  State<MapPickerDialog> createState() => _MapPickerDialogState();
}

class _MapPickerDialogState extends State<MapPickerDialog> {
  final MapController _mapController = MapController();

  LatLng? selectedLocation;
  bool isLoading = true;
  String? _address;

  @override
  void initState() {
    super.initState();
    _initializeLocation();
  }

  Future<void> _updateAddress(LatLng location) async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://nominatim.openstreetmap.org/reverse?format=json&lat=${location.latitude}&lon=${location.longitude}&zoom=18&addressdetails=1&accept-language=en',
        ),
        headers: {'User-Agent': 'blood_link'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (!mounted) return;
        setState(() {
          _address = data['display_name'];
        });
      }
    } catch (_) {}
  }

  Future<void> _initializeLocation() async {
    if (widget.initialLocation != null) {
      if (!mounted) return;
      setState(() {
        selectedLocation = widget.initialLocation;
        isLoading = false;
      });
      _updateAddress(widget.initialLocation!);
      return;
    }

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() {
          selectedLocation = LatLng(27.7172, 85.3240); // Kathmandu default
          isLoading = false;
        });
        _updateAddress(LatLng(27.7172, 85.3240));
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          selectedLocation = LatLng(27.7172, 85.3240);
          isLoading = false;
        });
        _updateAddress(LatLng(27.7172, 85.3240));
        return;
      }

      Position position = await Geolocator.getCurrentPosition();

      final location = LatLng(position.latitude, position.longitude);

      if (!mounted) return;
      setState(() {
        selectedLocation = location;
        isLoading = false;
      });

      _updateAddress(location);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        selectedLocation = LatLng(27.7172, 85.3240);
        isLoading = false;
      });
      _updateAddress(LatLng(27.7172, 85.3240));
    }
  }

  Future<void> _goToCurrentLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition();

      final location = LatLng(position.latitude, position.longitude);

      if (!mounted) return;
      setState(() {
        selectedLocation = location;
      });

      _updateAddress(location);
      _mapController.move(location, 16);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading || selectedLocation == null) {
      return Dialog(
        child: Container(
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
          ),
          child: const Center(
            child: Text(
              "Wait a moment the map is loading...",
              style: TextStyle(fontSize: 16),
            ),
          ),
        ),
      );
    }

    return Dialog(
      insetPadding: const EdgeInsets.all(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.75,
          width: MediaQuery.of(context).size.width,
          child: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: selectedLocation!,
                  initialZoom: 16,
                  onTap: (_, point) {
                    setState(() {
                      selectedLocation = point;
                    });
                    _updateAddress(point);
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.blood_link',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: selectedLocation!,
                        width: 60,
                        height: 60,
                        child: Icon(
                          Icons.location_pin,
                          color: MyColors.primaryColor,
                          size: 50,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (_address != null)
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Card(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(
                        _address!,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                right: 10,
                bottom: 90,
                child: FloatingActionButton(
                  backgroundColor: MyColors.secondaryColor,
                  heroTag: "currentLocation",
                  onPressed: _goToCurrentLocation,
                  child: const Icon(
                    Icons.my_location,
                    color: Colors.white,
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: MyColors.secondaryColor.withValues(alpha: 0.5),
                      shape: BoxShape.circle,
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                bottom: 20,
                child: CustomButton(
                  type: ButtonType.text,
                  onPressed: () => Navigator.pop(context, selectedLocation),
                  title: "Confirm Location",
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
