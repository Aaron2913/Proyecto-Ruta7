import 'package:flutter_test/flutter_test.dart';
import 'package:macara_movilidad/features/auth/data/models/profile_model.dart';
import 'package:macara_movilidad/features/auth/domain/entities/app_user.dart';

void main() {
  test('ProfileModel lee rol, teléfono verificado y aprobación de conductor',
      () {
    final profile = ProfileModel.fromJson(
      {
        'id': 'user-1',
        'first_name': 'María',
        'last_name': 'López',
        'phone': '+593987654321',
        'phone_verified': true,
        'role': 'driver',
        'driver_approval_status': 'pending',
      },
      email: 'maria@gmail.com',
    ).toEntity();

    expect(profile.fullName, 'María López');
    expect(profile.role, UserRole.driver);
    expect(profile.phoneVerified, isTrue);
    expect(profile.driverApprovalStatus, DriverApprovalStatus.pending);
  });

  test('ProfileModel rechaza roles desconocidos', () {
    expect(
      () => ProfileModel.fromJson(
        {
          'id': 'user-1',
          'first_name': 'María',
          'last_name': 'López',
          'role': 'superuser',
        },
        email: 'maria@gmail.com',
      ),
      throwsFormatException,
    );
  });
}
