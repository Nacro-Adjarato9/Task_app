import '../../core/error/exceptions.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remoteDataSource);

  final AuthRemoteDataSource _remoteDataSource;

  @override
  String? get currentUserId => _remoteDataSource.currentUserId;

  @override
  Stream<AppUser?> watchAuthState() {
    return _remoteDataSource.watchAuthState().map((user) {
      if (user == null) {
        return null;
      }
      return AppUser(id: user.uid, email: user.email ?? '');
    });
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _remoteDataSource.signIn(email: email, password: password);
    } on AuthException catch (error) {
      throw AuthFailure(error.message);
    } on NetworkException catch (error) {
      throw NetworkFailure(error.message);
    } on ServerException catch (error) {
      throw ServerFailure(error.message);
    }
  }

  @override
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    try {
      await _remoteDataSource.signUp(email: email, password: password);
    } on AuthException catch (error) {
      throw AuthFailure(error.message);
    } on NetworkException catch (error) {
      throw NetworkFailure(error.message);
    } on ServerException catch (error) {
      throw ServerFailure(error.message);
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _remoteDataSource.signOut();
    } on ServerException catch (error) {
      throw ServerFailure(error.message);
    }
  }
}
