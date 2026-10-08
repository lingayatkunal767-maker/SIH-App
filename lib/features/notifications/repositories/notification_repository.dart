// lib/features/notifications/repositories/notification_repository.dart
import 'package:sih_app/core/services/notification_service.dart';
import 'package:sih_app/models/notification.dart';

class NotificationRepository {
  Future<List<AppNotificationModel>> getNotifications([String? studentId]) async {
    if (studentId != null && studentId.isNotEmpty) {
      return NotificationService.fetchNotifications(studentId);
    }
    return [
      AppNotificationModel(
        id: '1',
        studentId: 'demo-student',
        title: 'Application Under Verification',
        message: 'Your Post-Matric Scholarship application is currently being verified by DTWO.',
        type: 'info',
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      AppNotificationModel(
        id: '2',
        studentId: 'demo-student',
        title: 'DBT Readiness Active',
        message: 'Aadhaar seeding with NPCI has been verified. Bank account is ready for DBT.',
        type: 'success',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }
}
