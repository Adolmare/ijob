import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart' hide MapEvent;
import 'package:latlong2/latlong2.dart';

import '../bloc/map_bloc.dart';
import '../bloc/map_event.dart';
import '../bloc/map_state.dart';
import '../bloc/post_job/post_job_bloc.dart';
import 'post_job_page.dart';
import '../../domain/entities/job.dart';
import '../../core/di/injection_container.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  bool _isContractorMode = false;

  void _showJobDetailsModal(BuildContext context, Job job) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                job.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                '\$${job.offeredPrice.toStringAsFixed(2)}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 12),
              Text(job.description),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Trabajo "${job.title}" aceptado.')),
                    );
                  },
                  child: const Text('Aceptar Trabajo'),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    // Pide la localización e inicia la carga de jobs al arrancar
    context.read<MapBloc>().add(const MapEvent.loadNearbyJobs(radius: 10.0));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trabajos Cercanos'),
      ),
      drawer: Drawer(
        child: Column(
          children: [
            const UserAccountsDrawerHeader(
              accountName: Text('Usuario Demo'),
              accountEmail: Text('usuario@demo.com'),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Colors.blue, size: 32),
              ),
            ),
            SwitchListTile(
              title: const Text('Modo Contratante'),
              subtitle: const Text('Publicar trabajos'),
              value: _isContractorMode,
              onChanged: (val) {
                setState(() {
                  _isContractorMode = val;
                });
                Navigator.pop(context); // Cerrar cajón
              },
            ),
          ],
        ),
      ),
      body: BlocConsumer<MapBloc, MapState>(
        listener: (context, state) {
          state.maybeWhen(
            error: (message) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(message)),
              );
            },
            orElse: () {},
          );
        },
        builder: (context, state) {
          return state.when(
            initial: () => const Center(child: CircularProgressIndicator()),
            loading: () => const Center(child: CircularProgressIndicator()),
            loaded: (jobs) {
              return FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: LatLng(4.6097, -74.0817), // Default Bogotá
                  initialZoom: 13.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                    userAgentPackageName: 'com.example.ijob',
                  ),
                  MarkerLayer(
                    markers: jobs.map((job) {
                      return Marker(
                        point: LatLng(job.latitude, job.longitude),
                        width: 40,
                        height: 40,
                        child: GestureDetector(
                          onTap: () => _showJobDetailsModal(context, job),
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 40.0,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            },
            error: (message) => Center(child: Text('Error: $message')),
          );
        },
      ),
      floatingActionButton: _isContractorMode
          ? FloatingActionButton.extended(
              onPressed: () async {
                final center = _mapController.camera.center;
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (ctx) => BlocProvider<PostJobBloc>(
                      create: (_) => sl<PostJobBloc>(),
                      child: PostJobPage(
                        latitude: center.latitude,
                        longitude: center.longitude,
                      ),
                    ),
                  ),
                );
                
                if (result == true) {
                  // Reload jobs since a new one was created
                  // ignore: use_build_context_synchronously
                  context.read<MapBloc>().add(const MapEvent.loadNearbyJobs(radius: 10.0));
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Publicar Trabajo'),
            )
          : FloatingActionButton(
              onPressed: () {
                context.read<MapBloc>().add(const MapEvent.loadNearbyJobs(radius: 10.0));
              },
              child: const Icon(Icons.my_location),
            ),
    );
  }
}
