// lib/core/services/realtime_service.dart
// Central Realtime hub — manages all Supabase realtime subscriptions
// for notifications, applications, deficiencies, and chat

import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sih_app/models/notification.dart';
import 'package:sih_app/models/application.dart';
import 'package:sih_app/models/deficiency.dart';
import 'package:sih_app/models/chat_message.dart';

class RealtimeService extends ChangeNotifier {
  static final RealtimeService _instance = RealtimeService._internal();
  factory RealtimeService() => _instance;
  RealtimeService._internal();

  final SupabaseClient _client = Supabase.instance.client;

  // ── State ──────────────────────────────────────────────────
  final List<AppNotificationModel> _notifications = [];
  final List<ApplicationModel> _applications = [];
  final List<DeficiencyModel> _deficiencies = [];
  final Map<String, List<ChatMessageModel>> _chatMessages = {};

  int _unreadCount = 0;

  // Active subscriptions
  RealtimeChannel? _notifChannel;
  RealtimeChannel? _appChannel;
  RealtimeChannel? _defChannel;
  final Map<String, RealtimeChannel> _chatChannels = {};

  String? _currentStudentId;

  // ── Public Getters ─────────────────────────────────────────
  List<AppNotificationModel> get notifications =>
      List.unmodifiable(_notifications);

  List<ApplicationModel> get applications =>
      List.unmodifiable(_applications);

  List<DeficiencyModel> get deficiencies =>
      List.unmodifiable(_deficiencies);

  int get unreadCount => _unreadCount;

  List<ChatMessageModel> chatMessagesFor(String ticketId) =>
      List.unmodifiable(_chatMessages[ticketId] ?? []);

  // ── Subscribe ──────────────────────────────────────────────

  /// Call this once after login with the student ID
  Future<void> subscribe(String studentId) async {
    if (_currentStudentId == studentId) return;
    _currentStudentId = studentId;

    await _disposeAll();
    await _loadInitialData(studentId);
    _subscribeToNotifications(studentId);
    _subscribeToApplications(studentId);
    _subscribeToDeficiencies(studentId);
    developer.log('RealtimeService: Subscribed for student $studentId',
        name: 'RealtimeService');
  }

  Future<void> _loadInitialData(String studentId) async {
    try {
      // Load recent notifications (last 50)
      final notifRes = await _client
          .from('notifications')
          .select()
          .eq('student_id', studentId)
          .order('created_at', ascending: false)
          .limit(50);
      _notifications.clear();
      _notifications.addAll(
        (notifRes as List).map((e) => AppNotificationModel.fromJson(e)),
      );
      _unreadCount = _notifications.where((n) => !n.isRead).length;

      // Load applications
      final appRes = await _client
          .from('applications')
          .select()
          .eq('student_id', studentId)
          .order('created_at', ascending: false);
      _applications.clear();
      _applications.addAll(
        (appRes as List).map((e) => ApplicationModel.fromJson(e)),
      );

      // Load deficiencies for all applications
      if (_applications.isNotEmpty) {
        final appIds = _applications.map((a) => a.id).toList();
        final defRes = await _client
            .from('deficiencies')
            .select()
            .inFilter('application_id', appIds)
            .eq('status', 'Pending')
            .order('created_at', ascending: false);
        _deficiencies.clear();
        _deficiencies.addAll(
          (defRes as List).map((e) => DeficiencyModel.fromJson(e)),
        );
      }

      notifyListeners();
    } catch (e) {
      developer.log('RealtimeService: Error loading initial data: $e',
          name: 'RealtimeService');
    }
  }

  void _subscribeToNotifications(String studentId) {
    _notifChannel = _client
        .channel('notifications:$studentId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'student_id',
            value: studentId,
          ),
          callback: (payload) {
            final notif =
                AppNotificationModel.fromJson(payload.newRecord);
            _notifications.insert(0, notif);
            if (!notif.isRead) _unreadCount++;
            developer.log(
                'RealtimeService: New notification "${notif.title}"',
                name: 'RealtimeService');
            notifyListeners();
          },
        )
        .subscribe();
  }

  void _subscribeToApplications(String studentId) {
    _appChannel = _client
        .channel('applications:$studentId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'applications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'student_id',
            value: studentId,
          ),
          callback: (payload) {
            final updated =
                ApplicationModel.fromJson(payload.newRecord);
            final idx = _applications.indexWhere((a) => a.id == updated.id);
            if (idx >= 0) {
              _applications[idx] = updated;
            } else {
              _applications.insert(0, updated);
            }
            developer.log(
                'RealtimeService: Application ${updated.id} → ${updated.status}',
                name: 'RealtimeService');
            notifyListeners();
          },
        )
        .subscribe();
  }

  void _subscribeToDeficiencies(String studentId) {
    // Subscribe on applications channel — deficiencies are linked by app_id
    // We fetch by application IDs which belong to this student
    _defChannel = _client
        .channel('deficiencies:$studentId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'deficiencies',
          callback: (payload) {
            final def = DeficiencyModel.fromJson(payload.newRecord);
            final appIds = _applications.map((a) => a.id).toList();
            if (appIds.contains(def.applicationId)) {
              _deficiencies.insert(0, def);
              notifyListeners();
            }
          },
        )
        .subscribe();
  }

  /// Subscribe to live messages for a support ticket
  void subscribeToChat(String ticketId) {
    if (_chatChannels.containsKey(ticketId)) return;

    final channel = _client
        .channel('chat:$ticketId')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'chat_messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'ticket_id',
            value: ticketId,
          ),
          callback: (payload) {
            final msg = ChatMessageModel.fromJson(payload.newRecord);
            _chatMessages.putIfAbsent(ticketId, () => []).add(msg);
            notifyListeners();
          },
        )
        .subscribe();

    _chatChannels[ticketId] = channel;
  }

  void unsubscribeFromChat(String ticketId) {
    _chatChannels[ticketId]?.unsubscribe();
    _chatChannels.remove(ticketId);
  }

  // ── Actions ────────────────────────────────────────────────

  /// Mark a single notification as read
  Future<void> markAsRead(String notificationId) async {
    final idx = _notifications.indexWhere((n) => n.id == notificationId);
    if (idx < 0) return;
    if (_notifications[idx].isRead) return;

    _notifications[idx] = _notifications[idx].copyWith(isRead: true);
    if (_unreadCount > 0) _unreadCount--;
    notifyListeners();

    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
    } catch (e) {
      developer.log('RealtimeService: Error marking read: $e',
          name: 'RealtimeService');
    }
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    final studentId = _currentStudentId;
    if (studentId == null) return;

    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }
    _unreadCount = 0;
    notifyListeners();

    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('student_id', studentId)
          .eq('is_read', false);
    } catch (e) {
      developer.log('RealtimeService: Error marking all read: $e',
          name: 'RealtimeService');
    }
  }

  /// Load chat messages for a ticket from DB
  Future<List<ChatMessageModel>> loadChatMessages(String ticketId) async {
    try {
      final res = await _client
          .from('chat_messages')
          .select()
          .eq('ticket_id', ticketId)
          .order('sent_at', ascending: true);
      final messages =
          (res as List).map((e) => ChatMessageModel.fromJson(e)).toList();
      _chatMessages[ticketId] = messages;
      notifyListeners();
      return messages;
    } catch (e) {
      developer.log('RealtimeService: Error loading chat: $e',
          name: 'RealtimeService');
      return [];
    }
  }

  // ── Dispose ────────────────────────────────────────────────
  Future<void> _disposeAll() async {
    await _notifChannel?.unsubscribe();
    await _appChannel?.unsubscribe();
    await _defChannel?.unsubscribe();
    for (final ch in _chatChannels.values) {
      await ch.unsubscribe();
    }
    _chatChannels.clear();
    _currentStudentId = null;
  }

  @override
  void dispose() {
    _disposeAll();
    super.dispose();
  }
}
