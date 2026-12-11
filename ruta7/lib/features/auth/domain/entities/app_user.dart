enum UserRole { customer, driver, admin }

enum DriverApprovalStatus { notApplicable, pending, approved, rejected }

class AppUser {
  const AppUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.phone,
    required this.phoneVerified,
    this.driverApprovalStatus = DriverApprovalStatus.notApplicable,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final UserRole role;
  final String? phone;
  final bool phoneVerified;
  final DriverApprovalStatus driverApprovalStatus;

  String get fullName => '$firstName $lastName'.trim();
}
