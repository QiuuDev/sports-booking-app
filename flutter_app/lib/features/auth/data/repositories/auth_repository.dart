import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/services/api_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiService _apiService;
  final SharedPreferences _sharedPreferences;

  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  AuthRepository(this._apiService, this._sharedPreferences);

  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    final response = await _apiService.post('/auth/register', data: {
      'name': name,
      'email': email,
      'password': password,
      if (phone != null) 'phone': phone,
    });

    final authResponse = AuthResponse.fromJson(response.data);
    await _saveAuthData(authResponse);
    return authResponse;
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _apiService.post('/auth/login', data: {
      'email': email,
      'password': password,
    });

    final authResponse = AuthResponse.fromJson(response.data);
    await _saveAuthData(authResponse);
    return authResponse;
  }

  Future<void> logout() async {
    await _sharedPreferences.remove(_tokenKey);
    await _sharedPreferences.remove(_userKey);
    _apiService.clearAuthToken();
  }

  Future<bool> isLoggedIn() async {
    final token = _sharedPreferences.getString(_tokenKey);
    if (token != null) {
      _apiService.setAuthToken(token);
      return true;
    }
    return false;
  }

  UserModel? getCurrentUser() {
    final userData = _sharedPreferences.getString(_userKey);
    if (userData != null) {
      return UserModel.fromJson(Map<String, dynamic>.from(
        Uri.splitQueryString(userData),
      ));
    }
    return null;
  }

  Future<void> _saveAuthData(AuthResponse authResponse) async {
    await _sharedPreferences.setString(_tokenKey, authResponse.accessToken);
    await _sharedPreferences.setString(_userKey, authResponse.user.toJson().toString());
    _apiService.setAuthToken(authResponse.accessToken);
  }
}
