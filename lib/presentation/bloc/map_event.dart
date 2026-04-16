import 'package:freezed_annotation/freezed_annotation.dart';

part 'map_event.freezed.dart';

@freezed
class MapEvent with _$MapEvent {
  const factory MapEvent.loadNearbyJobs({
    double? latitude,
    double? longitude,
    @Default(10.0) double radius,
  }) = _LoadNearbyJobs;
}
