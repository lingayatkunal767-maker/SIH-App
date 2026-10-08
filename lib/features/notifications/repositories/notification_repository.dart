// lib/features/notifications/repositories/notification_repository.dart
import 'package:sih_app/core/services/notification_service.dart';
import 'package:sih_app/models/notification.dart';

class NotificationRepository {
  Future<List<AppNotificationModel>> getNotifications(String studentId) async {
    return NotificationService.fetchNotifications(studentId);
  }
}
