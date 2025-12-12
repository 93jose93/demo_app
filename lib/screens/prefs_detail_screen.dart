import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../cubits/preference_cubit.dart';
import '../models/saved_user_model.dart';

class PrefsDetailScreen extends StatefulWidget {
  final String id;

  const PrefsDetailScreen({super.key, required this.id});

  @override
  State<PrefsDetailScreen> createState() => _PrefsDetailScreenState();
}

class _PrefsDetailScreenState extends State<PrefsDetailScreen> {
  late TextEditingController _nameController;
  late FocusNode _nameFocusNode;
  bool _isEditing = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final savedUser = context.read<PreferenceCubit>().getUserById(widget.id);
    _nameController = TextEditingController(text: savedUser?.customName ?? '');
    _nameFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PreferenceCubit, PreferenceState>(
      listener: (context, state) {
        if (state is PreferenceSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(child: Text(state.message)),
                ],
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
          if (state.message.contains('actualizado')) {
            setState(() {
              _isEditing = false;
              _isSaving = false;
            });
          } else if (state.message.contains('eliminado')) {
            context.go('/prefs');
          }
        } else if (state is PreferenceError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.error, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(child: Text(state.message)),
                ],
              ),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
          setState(() {
            _isSaving = false;
          });
        }
      },
      child: BlocBuilder<PreferenceCubit, PreferenceState>(
        builder: (context, state) {
          final savedUser = context.read<PreferenceCubit>().getUserById(widget.id);

          if (savedUser == null) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('Usuario no encontrado'),
                backgroundColor: Theme.of(context).colorScheme.inversePrimary,
              ),
              body: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64),
                    const SizedBox(height: 16),
                    const Text('Usuario no encontrado'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => context.go('/prefs'),
                      child: const Text('Volver'),
                    ),
                  ],
                ),
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: Text(_isEditing ? 'Editar Usuario' : savedUser.customName),
              backgroundColor: Theme.of(context).colorScheme.inversePrimary,
              actions: _isEditing
                  ? [
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          setState(() {
                            _isEditing = false;
                            _nameController.text = savedUser.customName;
                            _nameFocusNode.unfocus();
                          });
                        },
                      ),
                    ]
                  : [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: TextButton.icon(
                          icon: const Icon(Icons.edit),
                          label: const Text('Editar'),
                          onPressed: () {
                            // Establecer el texto antes de cambiar el estado
                            _nameController.text = savedUser.customName;
                            // Seleccionar todo el texto para facilitar la edición
                            _nameController.selection = TextSelection(
                              baseOffset: 0,
                              extentOffset: _nameController.text.length,
                            );
                            setState(() {
                              _isEditing = true;
                            });
                            // Esperar a que el widget se construya y luego enfocar
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              Future.delayed(const Duration(milliseconds: 100), () {
                                if (mounted && _isEditing) {
                                  _nameFocusNode.requestFocus();
                                }
                              });
                            });
                          },
                        ),
                      ),
                    ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                      child: Text(
                        (_isEditing && _nameController.text.isNotEmpty
                                ? _nameController.text
                                : savedUser.customName)[0]
                            .toUpperCase(),
                        style: TextStyle(
                          fontSize: 48,
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_isEditing) ...[
                    Text(
                      'Nombre personalizado',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      key: const ValueKey('edit_name_field'),
                      controller: _nameController,
                      focusNode: _nameFocusNode,
                      autofocus: true,
                      enabled: true,
                      readOnly: false,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.done,
                      enableInteractiveSelection: true,
                      decoration: InputDecoration(
                        hintText: 'Ingresa el nuevo nombre',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.person),
                      ),
                      onChanged: (value) {
                        setState(() {});
                      },
                      onTap: () {
                        // Asegurar que el teclado aparezca al tocar el campo
                        _nameFocusNode.requestFocus();
                      },
                      onSubmitted: (_) {
                        if (_nameController.text.trim().isNotEmpty && !_isSaving) {
                          _saveChanges(context, savedUser);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isSaving
                            ? null
                            : () => _saveChanges(context, savedUser),
                        icon: _isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.save),
                        label: Text(_isSaving ? 'Guardando...' : 'Guardar cambios'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ] else
                    _DetailCard(
                      title: 'Nombre personalizado',
                      value: savedUser.customName,
                      icon: Icons.person,
                    ),
                  const SizedBox(height: 16),
                  _DetailCard(
                    title: 'Nombre original',
                    value: savedUser.user.name,
                    icon: Icons.badge,
                  ),
                  const SizedBox(height: 16),
                  _DetailCard(
                    title: 'Usuario',
                    value: savedUser.user.username,
                    icon: Icons.alternate_email,
                  ),
                  const SizedBox(height: 16),
                  _DetailCard(
                    title: 'Email',
                    value: savedUser.user.email,
                    icon: Icons.email,
                  ),
                  const SizedBox(height: 16),
                  _DetailCard(
                    title: 'Teléfono',
                    value: savedUser.user.phone,
                    icon: Icons.phone,
                  ),
                  const SizedBox(height: 16),
                  _DetailCard(
                    title: 'Sitio web',
                    value: savedUser.user.website,
                    icon: Icons.language,
                  ),
                  const SizedBox(height: 16),
                  _DetailCard(
                    title: 'Dirección',
                    value:
                        '${savedUser.user.address.street}, ${savedUser.user.address.suite}\n${savedUser.user.address.city}, ${savedUser.user.address.zipcode}',
                    icon: Icons.location_on,
                  ),
                  const SizedBox(height: 16),
                  _DetailCard(
                    title: 'Empresa',
                    value: savedUser.user.company.name,
                    icon: Icons.business,
                  ),
                  const SizedBox(height: 16),
                  _DetailCard(
                    title: 'Eslogan',
                    value: savedUser.user.company.catchPhrase,
                    icon: Icons.tag,
                  ),
                  const SizedBox(height: 32),
                  if (!_isEditing) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _showDeleteDialog(context, savedUser),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Eliminar'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(context).colorScheme.error,
                          foregroundColor: Theme.of(context).colorScheme.onError,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => context.go('/prefs'),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Volver'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _saveChanges(BuildContext context, SavedUser savedUser) async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El nombre no puede estar vacío'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    await context.read<PreferenceCubit>().updateUser(
          savedUser.id,
          _nameController.text.trim(),
        );
  }

  void _showDeleteDialog(BuildContext context, SavedUser savedUser) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar usuario'),
        content: Text('¿Estás seguro de eliminar a ${savedUser.customName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              context.read<PreferenceCubit>().deleteUser(savedUser.id);
              Navigator.of(dialogContext).pop();
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _DetailCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
