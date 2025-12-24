import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/storage/token_storage.dart';
import '../../../core/network/dio_client.dart';
import '../cubit/auth_state.dart';
import '../models/auth_response.dart';
import '../services/auth_api_service.dart';

/// Cubit for managing authentication state
class AuthCubit extends Cubit<AuthState> {
  final AuthApiService _authApiService;
  final TokenStorage _tokenStorage;
  
  AuthCubit({
    AuthApiService? authApiService,
    TokenStorage? tokenStorage,
  })  : _authApiService = authApiService ?? AuthApiService(),
        _tokenStorage = tokenStorage ?? TokenStorage(),
        super(const AuthInitial());
  
  /// Register a new user
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(const AuthLoading());
    
    try {
      final authResponse = await _authApiService.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      
      // Save token and user data
      await _tokenStorage.saveToken(authResponse.token);
      await _tokenStorage.saveUser(authResponse.user);
      
      // Update Dio client with token
      _updateDioToken(authResponse.token);
      
      emit(AuthAuthenticated(authResponse.user));
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      emit(AuthError(errorMessage));
    }
  }
  
  /// Login with email and password
  Future<void> login({
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    
    try {
      final authResponse = await _authApiService.login(
        email: email,
        password: password,
      );
      
      // Save token and user data
      await _tokenStorage.saveToken(authResponse.token);
      await _tokenStorage.saveUser(authResponse.user);
      
      // Update Dio client with token
      _updateDioToken(authResponse.token);
      
      emit(AuthAuthenticated(authResponse.user));
    } catch (e) {
      final errorMessage = e.toString().replaceAll('Exception: ', '');
      emit(AuthError(errorMessage));
    }
  }
  
  /// Logout current user
  Future<void> logout() async {
    emit(const AuthLoading());
    
    try {
      await _authApiService.logout();
    } catch (e) {
      // Even if logout fails on server, clear local token
    } finally {
      // Clear token from storage
      await _tokenStorage.deleteToken();
      
      // Remove token from Dio client
      _updateDioToken(null);
      
      emit(const AuthUnauthenticated());
    }
  }
  
  /// Update Dio client with authentication token
  void _updateDioToken(String? token) {
    final dio = DioClient.instance.dio;
    if (token != null) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      dio.options.headers.remove('Authorization');
    }
  }
  
  /// Initialize auth state with stored token and user data
  Future<void> initialize() async {
    emit(const AuthLoading());
    
    final token = await _tokenStorage.getToken();
    final user = await _tokenStorage.getUser();
    
    if (token != null && token.isNotEmpty && user != null) {
      // Restore authentication state
      _updateDioToken(token);
      emit(AuthAuthenticated(user));
    } else {
      // Clear any partial data
      if (token != null) await _tokenStorage.deleteToken();
      emit(const AuthUnauthenticated());
    }
  }
}

