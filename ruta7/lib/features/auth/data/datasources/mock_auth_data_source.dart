import '../../domain/entities/app_user.dart';
import 'auth_remote_data_source.dart';

class MockAuthDataSource implements AuthRemoteDataSource {
  const MockAuthDataSource();

  static const AppUser _customer = AppUser(
    id: 'demo-client',
    fullName: 'Cliente demo',
    email: 'cliente@macara.app',
    role: UserRole.customer,
  );

  static const AppUser _driver = AppUser(
    id: 'demo-driver',
    fullName: 'Conductor demo',
    email: 'conductor@macara.app',
    role: UserRole.driver,
    driverApprovalStatus: DriverApprovalStatus.approved,
  );

  AppUser userForRole(UserRole role) =>
      role == UserRole.driver ? _driver : _customer;

  @override
  Future<AppUser> signIn({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final role =
        email.toLowerCase().contains('conductor') ? UserRole.driver : UserRole.customer;
    return userForRole(role);
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<AppUser> getCurrentUser() async => _customer;
}
