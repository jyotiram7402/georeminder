import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;

  AuthRepositoryImpl(this._remote);

  @override
  Stream<UserEntity?> authStateChanges() => _remote.authStateChanges();

  @override
  UserEntity? get currentUser => _remote.currentUser();

  @override
  Future<UserEntity> signInWithEmail({
    required String email,
    required String password,
  }) =>
      _remote.signInWithEmail(email.trim(), password);

  @override
  Future<UserEntity> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) =>
      _remote.registerWithEmail(
        email: email.trim(),
        password: password,
        displayName: displayName.trim(),
      );

  @override
  Future<UserEntity> signInWithGoogle() => _remote.signInWithGoogle();

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _remote.sendPasswordResetEmail(email.trim());

  @override
  Future<void> signOut() => _remote.signOut();

  @override
  Future<void> updateProfile({String? displayName, String? photoUrl}) =>
      _remote.updateProfile(displayName: displayName, photoUrl: photoUrl);
}
