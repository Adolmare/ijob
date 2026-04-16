import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../core/di/injection_container.dart';
import '../../domain/entities/job.dart';
import '../../domain/entities/category.dart';
import '../bloc/post_job/post_job_bloc.dart';
import '../bloc/post_job/post_job_event.dart';
import '../bloc/post_job/post_job_state.dart';

class PostJobPage extends StatefulWidget {
  final double latitude;
  final double longitude;

  const PostJobPage({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<PostJobPage> createState() => _PostJobPageState();
}

class _PostJobPageState extends State<PostJobPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  Category? _selectedCategory;

  @override
  void initState() {
    super.initState();
    // Inicia solicitando las categorías
    context.read<PostJobBloc>().add(const PostJobEvent.loadCategories());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      if (_selectedCategory == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Por favor selecciona una categoría.')),
        );
        return;
      }

      final job = Job(
        id: const Uuid().v4(), // Localmente generamos ID o usamos empty y back-end lo sobreescribe
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        category: _selectedCategory!.name,
        photos: [], // Por simplicidad, implementado vacío por ahora
        offeredPrice: double.tryParse(_priceController.text) ?? 0.0,
        latitude: widget.latitude,
        longitude: widget.longitude,
      );

      context.read<PostJobBloc>().add(PostJobEvent.submitJob(job));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Publicar Trabajo'),
      ),
      body: BlocConsumer<PostJobBloc, PostJobState>(
        listener: (context, state) {
          state.maybeWhen(
            success: (job) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('¡Trabajo publicado exitosamente!')),
              );
              Navigator.of(context).pop(true);
            },
            error: (message, _) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: $message')),
              );
            },
            orElse: () {},
          );
        },
        builder: (context, state) {
          final isSubmitting = state.maybeWhen(
            submitting: (_) => true,
            orElse: () => false,
          );

          final categories = state.maybeWhen(
            categoriesLoaded: (cat) => cat,
            submitting: (cat) => cat,
            error: (_, cat) => cat,
            initial: (cat) => cat,
            orElse: () => <Category>[],
          );
          
          final isLoadingCats = state.maybeWhen(
            loadingCategories: () => true,
            orElse: () => false,
          );

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(labelText: 'Título del trabajo'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Descripción detallada'),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 16),
                    if (isLoadingCats)
                      const Center(child: CircularProgressIndicator())
                    else
                      DropdownButtonFormField<Category>(
                        decoration: const InputDecoration(labelText: 'Categoría'),
                        value: _selectedCategory,
                        items: categories.map((cat) {
                          return DropdownMenuItem<Category>(
                            value: cat,
                            child: Text(cat.name),
                          );
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedCategory = val;
                          });
                        },
                        validator: (value) => value == null ? 'Requerido' : null,
                      ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Precio ofrecido',
                        prefixText: '\$ ',
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Requerido';
                        if (double.tryParse(value) == null) {
                          return 'Ingresa un monto válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),
                    FilledButton(
                      onPressed: isSubmitting ? null : _submit,
                      child: isSubmitting
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Crear Oferta'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
