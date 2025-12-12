import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class ApiCubit extends Cubit<ApiState> {
  final ApiService _apiService;

  ApiCubit({ApiService? apiService})
      : _apiService = apiService ?? ApiService(),
        super(ApiInitial());

  Future<void> fetchUsers() async {
    emit(ApiLoading());
    try {
      final users = await _apiService.getUsers();
      emit(ApiSuccess(users));
    } catch (e) {
      emit(ApiError(e.toString()));
    }
  }

  Future<void> searchUsers(String query) async {
    emit(ApiLoading());
    try {
      final users = await _apiService.searchUsers(query);
      emit(ApiSuccess(users));
    } catch (e) {
      emit(ApiError(e.toString()));
    }
  }
}

abstract class ApiState extends Equatable {
  const ApiState();

  @override
  List<Object?> get props => [];
}

class ApiInitial extends ApiState {}

class ApiLoading extends ApiState {}

class ApiSuccess extends ApiState {
  final List<User> users;

  const ApiSuccess(this.users);

  @override
  List<Object?> get props => [users];
}

class ApiError extends ApiState {
  final String message;

  const ApiError(this.message);

  @override
  List<Object?> get props => [message];
}

