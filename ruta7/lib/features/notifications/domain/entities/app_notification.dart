class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    this.rideId,
  });

  final String id;
  final String title;
  final String message;
  final DateTime createdAt;
  final String? rideId;
}
