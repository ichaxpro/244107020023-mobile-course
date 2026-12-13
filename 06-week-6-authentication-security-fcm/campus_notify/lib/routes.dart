class AppRoutes {
  static const String login = '/login';
  static const String home = '/';
  static const String announcement = '/announcement/:id';
  static String announcementDetail(String id) => '/announcement/$id';
}

// Notification data comes from outside the app, so it is untrusted input.
// Only an announcement detail route is accepted; anything else falls back
// to home.
final RegExp _allowedNotificationRoute = RegExp(r'^/announcement/\d{1,9}$');

String routeFromMessage(Map<String, dynamic> data) {
  final raw = data['route']?.toString().trim() ?? '';
  if (raw.isEmpty) return AppRoutes.home;
  final route = raw.startsWith('/') ? raw : '/$raw';
  return _allowedNotificationRoute.hasMatch(route) ? route : AppRoutes.home;
}
