enum UserRole { customer, driver, admin }

enum DriverApprovalStatus { notApplicable, pending, approved, rejected }

class AppUser {
  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.driverApprovalStatus = DriverApprovalStatus.notApplicable,
  });

  final String id;
  final String fullName;
  final String email;
  final UserRole role;
  final DriverApprovalStatus driverApprovalStatus;
}
