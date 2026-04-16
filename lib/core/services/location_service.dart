import 'package:geolocator/geolocator.dart';
import '../../core/error/failures.dart';
import 'package:fpdart/fpdart.dart';

class LocationService {
  Future<Either<Failure, Position>> getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    try {
      // Test if location services are enabled.
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return Left(ServerFailure('Los servicios de ubicación están deshabilitados.'));
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return Left(ServerFailure('Permiso de ubicación denegado.'));
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return Left(ServerFailure(
            'Los permisos de ubicación están denegados permanentemente.'));
      }

      // When we reach here, permissions are granted and we can
      // continue accessing the position of the device.
      final position = await Geolocator.getCurrentPosition();
      return Right(position);
    } catch (e) {
      return Left(ServerFailure('Error obteniendo la ubicación: $e'));
    }
  }
}
