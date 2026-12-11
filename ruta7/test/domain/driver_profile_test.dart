import 'package:flutter_test/flutter_test.dart';
import 'package:macara_movilidad/features/auth/domain/entities/app_user.dart';
import 'package:macara_movilidad/features/auth/domain/entities/driver_profile.dart';

void main() {
  test('solo un conductor aprobado puede recibir solicitudes', () {
    const pending = DriverProfile(
      userId: 'driver-1',
      approvalStatus: DriverApprovalStatus.pending,
    );
    const approved = DriverProfile(
      userId: 'driver-2',
      approvalStatus: DriverApprovalStatus.approved,
    );

    expect(pending.canReceiveRequests, isFalse);
    expect(approved.canReceiveRequests, isTrue);
  });
}
