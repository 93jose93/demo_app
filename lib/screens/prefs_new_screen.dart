import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../cubits/api_cubit.dart';
import '../cubits/preference_cubit.dart';
import '../models/user_model.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';

class PrefsNewScreen extends StatefulWidget {
  const PrefsNewScreen({super.key});

  @override
  State<PrefsNewScreen> createState() => _PrefsNewScreenState();
}

class _PrefsNewScreenState extends State<PrefsNewScreen> {
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();
  User? _selectedUser;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    context.read<ApiCubit>().fetchUsers();
    // Enfocar el campo de texto después de que la pantalla se construya
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) {
          _nameFocusNode.requestFocus();
        }
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  Future<void> _saveUser() async {
    if (_selectedUser == null || _nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona un usuario y escribe un nombre'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    await context.read<PreferenceCubit>().saveUser(
          _selectedUser!,
          _nameController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PreferenceCubit, PreferenceState>(
      listener: (context, state) {
        if (state is PreferenceSuccess) {
          setState(() => _isLoading = false);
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
          context.go('/prefs');
        } else if (state is PreferenceError) {
          setState(() => _isLoading = false);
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
        }
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text('Nuevo Usuario'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: BlocBuilder<ApiCubit, ApiState>(
        builder: (context, state) {
          if (state is ApiLoading) {
            return const LoadingWidget();
          } else if (state is ApiError) {
            return CustomErrorWidget(
              message: state.message,
              onRetry: () => context.read<ApiCubit>().fetchUsers(),
            );
          } else if (state is ApiSuccess) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Selecciona un usuario de la API',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).dividerColor),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<User>(
                        isExpanded: true,
                        hint: const Text('Selecciona un usuario'),
                        value: _selectedUser,
                        items: state.users.map((user) {
                          return DropdownMenuItem<User>(
                            value: user,
                            child: Text('${user.name} (${user.email})'),
                          );
                        }).toList(),
                        onChanged: (user) {
                          setState(() => _selectedUser = user);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Nombre personalizado',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _nameController,
                    focusNode: _nameFocusNode,
                    autofocus: true,
                    keyboardType: TextInputType.text,
                    textInputAction: TextInputAction.done,
                    decoration: InputDecoration(
                      hintText: 'Ingresa un nombre personalizado',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.person),
                    ),
                    onSubmitted: (_) {
                      if (_selectedUser != null && _nameController.text.trim().isNotEmpty) {
                        _saveUser();
                      }
                    },
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isLoading ? null : () => context.go('/prefs'),
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isLoading ? null : _saveUser,
                          child: _isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Guardar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
      ),
    );
  }
}

