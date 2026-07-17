import '../../core/errors/app_exception.dart';
import '../datasources/local/auth_local_data_source.dart';
import '../datasources/remote/fake_store_api_client.dart';
import '../models/user.dart';

class AuthRepository {
  AuthRepository(this._client, this._local);

  final FakeStoreApiClient _client;
  final AuthLocalDataSource _local;

  User? get currentUser => _local.loadUser();

  bool get isLoggedIn => _local.loadUser() != null;

  Future<User> signIn({
    required String username,
    required String password,
  }) async {
    final map = await _client.login(
      username: username,
      password: password,
    );
    final token = map['token'] as String?;
    if (token == null || token.isEmpty) {
      throw const AppException('Login failed. Please check your credentials.');
    }
    _local.saveToken(token);

    // Fake Store login only returns a token — store username for the session.
    final user = User(id: 0, email: '', username: username);
    _local.saveUser(user);
    return user;
  }

  Future<User> signUp({
    required String email,
    required String username,
    required String password,
    String? name,
  }) async {
    final body = <String, dynamic>{
      'email': email,
      'username': username,
      'password': password,
      if (name != null && name.trim().isNotEmpty)
        'name': {
          'firstname': name.trim(),
          'lastname': '',
        },
    };

    final map = await _client.registerUser(body);
    final parsed = User.fromJson(map);

    // Prefer form values if the mock response is sparse.
    final user = User(
      id: parsed.id,
      email: parsed.email.isNotEmpty ? parsed.email : email,
      username: parsed.username.isNotEmpty ? parsed.username : username,
      name: parsed.name ?? name,
    );
    _local.saveUser(user);
    return user;
  }

  void signOut() {
    _local.clearSession();
  }
}
