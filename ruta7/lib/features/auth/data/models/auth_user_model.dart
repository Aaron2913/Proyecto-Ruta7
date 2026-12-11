import 'package:supabase_flutter/supabase_flutter.dart';

class AuthUserModel {
  const AuthUserModel(this.user);

  final User user;

  String get id => user.id;
  String get email => user.email ?? '';
  String? get phone => user.phone;
  bool get emailVerified => user.emailConfirmedAt != null;
  bool get phoneVerified => user.phoneConfirmedAt != null;
}
