import 'package:location/location.dart';
import 'package:geocoding/geocoding.dart' as geo;

class LocationService {
  final Location _location = Location();

  Future<String> getCurrentLocationString() async {
    bool serviceEnabled;
    PermissionStatus permissionGranted;
    LocationData locationData;

    serviceEnabled = await _location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await _location.requestService();
      if (!serviceEnabled) {
        return 'Jakarta, Indonesia'; // fallback
      }
    }

    permissionGranted = await _location.hasPermission();
    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await _location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return 'Jakarta, Indonesia'; // fallback
      }
    }

    locationData = await _location.getLocation();
    
    try {
      if (locationData.latitude != null && locationData.longitude != null) {
        List<geo.Placemark> placemarks = await geo.placemarkFromCoordinates(
            locationData.latitude!, locationData.longitude!);
        if (placemarks.isNotEmpty) {
          final place = placemarks.first;
          final locality = place.locality ?? place.subAdministrativeArea ?? place.administrativeArea;
          if (locality != null && locality.isNotEmpty) {
            return '$locality, ${place.country ?? "Indonesia"}';
          }
        }
      }
    } catch (e) {
      // If geocoding fails, format the coordinates
      if (locationData.latitude != null && locationData.longitude != null) {
        return '${locationData.latitude!.toStringAsFixed(2)}, ${locationData.longitude!.toStringAsFixed(2)}';
      }
    }

    return 'Lokasi Aktif';
  }
}
