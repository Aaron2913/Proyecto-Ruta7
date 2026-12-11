import '../../domain/entities/app_user.dart';

class ProfileModel {
  const ProfileModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.role,
    required this.phoneVerified,
    required this.driverApprovalStatus,
    this.phone,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final UserRole role;
  final String? phone;
  final bool phoneVerified;
  final DriverApprovalStatus driverApprovalStatus;

  factory ProfileModel.fromJson(
    Map<String, dynamic> json, {
    required String email,
  }) {
    final role = switch (json['role']) {
      'driver' => UserRole.driver,
      'admin' => UserRole.admin,
      'customer' || 'client' => UserRole.customer,
      _ =>
        throw FormatException('Rol desconocido en profiles: ${json['role']}'),
    };
    final approvalStatus = switch (json['driver_approval_status']) {
      'approved' => DriverApprovalStatus.approved,
      'rejected' => DriverApprovalStatus.rejected,
      'pending' => DriverApprovalStatus.pending,
      _ => role == UserRole.driver
          ? DriverApprovalStatus.pending
          : DriverApprovalStatus.notApplicable,
    };

    return ProfileModel(
      id: json['id'] as String,
      firstName: json['first_name'] as String? ?? '',
      lastName: json['last_name'] as String? ?? '',
      email: email,
      role: role,
      phone: json['phone'] as String?,
      phoneVerified: json['phone_verified'] as bool? ?? false,
      driverApprovalStatus: approvalStatus,
    );
  }

  AppUser toEntity() => AppUser(
        id: id,
        firstName: firstName,
        lastName: lastName,
        email: email,
        role: role,
        phone: phone,
        phoneVerified: phoneVerified,
        driverApprovalStatus: driverApprovalStatus,
      );
}
