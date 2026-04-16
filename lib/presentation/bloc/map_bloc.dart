import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_nearby_jobs.dart';
import 'map_event.dart';
import 'map_state.dart';

import '../../core/services/location_service.dart';

class MapBloc extends Bloc<MapEvent, MapState> {
  final GetNearbyJobs getNearbyJobs;
  final LocationService locationService;

  MapBloc({
    required this.getNearbyJobs,
    required this.locationService,
  }) : super(const MapState.initial()) {
    on<MapEvent>((event, emit) async {
      await event.map(
        loadNearbyJobs: (e) async => await _onLoadNearbyJobs(e, emit),
      );
    });
  }

  Future<void> _onLoadNearbyJobs(event, Emitter<MapState> emit) async {
    emit(const MapState.loading());
    
    double lat = event.latitude ?? 0.0;
    double lng = event.longitude ?? 0.0;

    // Si no se proveyeron, solicitamos location
    if (event.latitude == null || event.longitude == null) {
      final positionOrFailure = await locationService.getCurrentPosition();
      
      if (positionOrFailure.isLeft()) {
        final fail = positionOrFailure.getLeft().toNullable()!;
        emit(MapState.error(fail.message));
        return; // Salir si no hay ubicación
      }

      final position = positionOrFailure.getRight().toNullable()!;
      lat = position.latitude;
      lng = position.longitude;
    }

    final failureOrJobs = await getNearbyJobs(
      latitude: lat,
      longitude: lng,
      radiusInKm: event.radius,
    );
    
    failureOrJobs.fold(
      (failure) => emit(MapState.error(failure.message)),
      (jobs) => emit(MapState.loaded(jobs)),
    );
  }
}
