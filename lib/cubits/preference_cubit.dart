import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/saved_user_model.dart';
import '../models/user_model.dart';
import '../services/hive_service.dart';

class PreferenceCubit extends Cubit<PreferenceState> {
  PreferenceCubit() : super(PreferenceInitial()) {
    loadUsers();
  }

  void loadUsers() {
    try {
      final users = HiveService.getAllUsers();
      emit(PreferenceLoaded(users));
    } catch (e) {
      emit(PreferenceError(e.toString()));
    }
  }

  Future<void> saveUser(User user, String customName) async {
    try {
      final savedUser = SavedUser.fromUser(user, customName);
      await HiveService.saveUser(savedUser);
      final users = HiveService.getAllUsers();
      emit(PreferenceSuccess('Usuario agregado correctamente', users));
    } catch (e) {
      emit(PreferenceError(e.toString()));
    }
  }

  Future<void> updateUser(String id, String newCustomName) async {
    try {
      final savedUser = HiveService.getUserById(id);
      if (savedUser != null) {
        final updatedUser = SavedUser(
          id: savedUser.id,
          customName: newCustomName,
          userJson: savedUser.userJson,
          createdAt: savedUser.createdAt,
        );
        await HiveService.saveUser(updatedUser);
        final users = HiveService.getAllUsers();
        emit(PreferenceSuccess('Usuario actualizado correctamente', users));
      }
    } catch (e) {
      emit(PreferenceError(e.toString()));
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      await HiveService.deleteUser(id);
      final users = HiveService.getAllUsers();
      emit(PreferenceSuccess('Usuario eliminado correctamente', users));
    } catch (e) {
      emit(PreferenceError(e.toString()));
    }
  }

  SavedUser? getUserById(String id) {
    return HiveService.getUserById(id);
  }
}

abstract class PreferenceState extends Equatable {
  const PreferenceState();

  @override
  List<Object?> get props => [];
}

class PreferenceInitial extends PreferenceState {}

class PreferenceLoaded extends PreferenceState {
  final List<SavedUser> users;

  const PreferenceLoaded(this.users);

  @override
  List<Object?> get props => [users];
}

class PreferenceSuccess extends PreferenceState {
  final String message;
  final List<SavedUser> users;

  const PreferenceSuccess(this.message, this.users);

  @override
  List<Object?> get props => [message, users];
}

class PreferenceError extends PreferenceState {
  final String message;

  const PreferenceError(this.message);

  @override
  List<Object?> get props => [message];
}

