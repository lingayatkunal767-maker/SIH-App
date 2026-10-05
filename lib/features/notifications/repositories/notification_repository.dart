// lib/features/notifications/repositories/notification_repository.dart
import 'package:sih_app/models/notification.dart';

class NotificationRepository {
  Future<List<AppNotificationModel>> getNotifications() async {
    return [
      AppNotificationModel(
        id: '1',
        title: 'Application Under Verification',
        message: 'Your Post-Matric Scholarship application is currently being verified by DTWO.',
        type: 'info',
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      AppNotificationModel(
        id: '2',
        title: 'DBT Readiness Active',
        message: 'Aadhaar seeding with NPCI has been verified. Bank account is ready for DBT.',
        type: 'success',
        timestamp: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }
}
