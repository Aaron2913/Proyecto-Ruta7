import 'app_user.dart';

class DriverProfile {
  const DriverProfile({
    required this.userId,
    required this.approvalStatus,
    this.phone,
  });

  final String userId;
  final DriverApprovalStatus approvalStatus;
  final String? phone;

  bool get canReceiveRequests =>
      approvalStatus == DriverApprovalStatus.approved;
}
