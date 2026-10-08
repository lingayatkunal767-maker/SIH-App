// lib/core/services/notification_service.dart
// Handles in-app notification fetching and badge management via Supabase

import 'dart:developer' as developer;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sih_app/models/notification.dart';

class NotificationService {
  static final SupabaseClient _client = Supabase.instance.client;

  /// Fetch all notifications for a student (latest first)
  static Future<List<AppNotificationModel>> fetchNotifications(
      String studentId,
      {int limit = 50}) async {
    try {
      final res = await _client
          .from('notifications')
          .select()
          .eq('student_id', studentId)
          .order('created_at', ascending: false)
          .limit(limit);
      return (res as List)
          .map((e) => AppNotificationModel.fromJson(e))
          .toList();
    } catch (e) {
      developer.log('NotificationService: fetch error: $e');
      return [];
    }
  }

  /// Get count of unread notifications using RPC
  static Future<int> getUnreadCount(String studentId) async {
    try {
      final result = await _client.rpc(
        'get_unread_count',
        params: {'p_student_id': studentId},
      );
      return (result as int?) ?? 0;
    } catch (e) {
      developer.log('NotificationService: unread count error: $e');
      return 0;
    }
  }

  /// Mark one notification as read
  static Future<void> markRead(String notificationId) async {
    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
    } catch (e) {
      developer.log('NotificationService: markRead error: $e');
    }
  }

  /// Mark all notifications as read for a student
  static Future<void> markAllRead(String studentId) async {
    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('student_id', studentId)
          .eq('is_read', false);
    } catch (e) {
      developer.log('NotificationService: markAllRead error: $e');
    }
  }

  /// Insert a manual notification (for testing or admin use)
  static Future<void> createNotification({
    required String studentId,
    String? applicationId,
    required String title,
    required String message,
    String type = 'info',
    String? actionType,
    Map<String, dynamic>? actionPayload,
  }) async {
    try {
      await _client.from('notifications').insert({
        'student_id': studentId,
        if (applicationId != null) 'application_id': applicationId,
        'title': title,
        'message': message,
        'type': type,
        if (actionType != null) 'action_type': actionType,
        if (actionPayload != null) 'action_payload': actionPayload,
      });
    } catch (e) {
      developer.log('NotificationService: create error: $e');
    }
  }

  /// Stream of realtime notifications for a student
  static Stream<List<AppNotificationModel>> streamNotifications(
      String studentId) {
    return _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('student_id', studentId)
        .order('created_at', ascending: false)
        .limit(50)
        .map((list) =>
            list.map((e) => AppNotificationModel.fromJson(e)).toList());
  }
}
