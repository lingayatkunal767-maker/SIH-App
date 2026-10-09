// lib/core/services/push_notification_service.dart
// Push Notification Service (Firebase Cloud Messaging - FCM & Live Heads-Up Engine)
// Handles background lock-screen notifications, device token registration,
// in-app floating banner cards, and tap-through routing.

import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/notification.dart';
import 'package:sih_app/features/applications/views/check_scholarship_status_screen.dart';
import 'package:sih_app/features/documents/views/digivault_screen.dart';
import 'package:sih_app/features/payments/views/receipt_screen.dart';
import 'package:sih_app/features/profile/views/notifications_screen.dart';

typedef NotificationTapCallback = void Function(AppNotificationModel notification);

/// Top-level background message handler for Firebase Cloud Messaging
/// Must be declared at root and annotated with @pragma('vm:entry-point')
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
    developer.log(
      'Handling background message: ${message.messageId}',
      name: 'PushNotificationService',
    );

    final localNotifications = FlutterLocalNotificationsPlugin();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await localNotifications.initialize(initSettings);

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'mota_scholarship_alerts',
      'MoTA Scholarship Alerts',
      description: 'Real-time scholarship verification, sanction and disbursement alerts',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    final title = message.notification?.title ?? message.data['title'] ?? 'MoTA Scholarship Alert';
    final body = message.notification?.body ?? message.data['message'] ?? message.data['body'] ?? '';

    if (title.isNotEmpty || body.isNotEmpty) {
      const androidDetails = AndroidNotificationDetails(
        'mota_scholarship_alerts',
        'MoTA Scholarship Alerts',
        channelDescription: 'Real-time scholarship verification, sanction and disbursement alerts',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        ticker: 'MoTA Alert',
      );
      const details = NotificationDetails(android: androidDetails);
      await localNotifications.show(
        (message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString()).hashCode,
        title,
        body,
        details,
        payload: message.data['application_id'] ?? message.messageId,
      );
    }
  } catch (e) {
    developer.log('Background FCM handler error: $e', name: 'PushNotificationService');
  }
}

class PushNotificationService {
  static final PushNotificationService _instance = PushNotificationService._internal();
  factory PushNotificationService() => _instance;
  PushNotificationService._internal();

  String? _fcmToken;
  bool _isInitialized = false;
  NotificationTapCallback? onNotificationTapped;

  /// Global NavigatorKey to show floating in-app banners over any screen
  GlobalKey<NavigatorState>? navigatorKey;

  /// Local notifications plugin for Android heads-up floating system alerts
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Set of notification IDs already displayed to prevent duplicates
  final Set<String> _seenNotificationIds = {};
  StreamSubscription? _supabaseRealtimeSub;
  Timer? _liveWatcherTimer;
  bool _hasRecordedInitialIds = false;
  OverlayEntry? _activeBannerEntry;

  /// Current registered FCM token
  String? get fcmToken => _fcmToken;

  /// Whether push notification engine is active
  bool get isInitialized => _isInitialized;

  /// Stream of foreground notifications
  final StreamController<AppNotificationModel> _foregroundNotificationController =
      StreamController<AppNotificationModel>.broadcast();
  Stream<AppNotificationModel> get onForegroundNotification =>
      _foregroundNotificationController.stream;

  /// Stream notifying screens whenever an admin action or application update occurs
  final StreamController<void> _applicationStatusUpdateController =
      StreamController<void>.broadcast();
  Stream<void> get onApplicationStatusChanged =>
      _applicationStatusUpdateController.stream;

  /// Notify all active screens (ApplicationDetails, Status, Applications, Home) to refresh
  void notifyApplicationStatusChanged() {
    try {
      _applicationStatusUpdateController.add(null);
    } catch (_) {}
  }

  /// Initialize Push Notifications (Firebase FCM & Local Heads-Up System)
  Future<void> initialize({NotificationTapCallback? onSelectNotification}) async {
    if (_isInitialized) return;
    onNotificationTapped = onSelectNotification;

    try {
      developer.log(
        'Initializing Push Notification Service (Firebase FCM & Heads-Up Engine)...',
        name: 'PushNotificationService',
      );

      // 1. Initialize Android Local Notifications for System Heads-Up Banner
      try {
        const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
        const initSettings = InitializationSettings(android: androidInit);
        await _localNotifications.initialize(
          initSettings,
          onDidReceiveNotificationResponse: (NotificationResponse response) async {
            if (response.payload != null && response.payload!.isNotEmpty) {
              _openNotificationsScreen();
            }
          },
        );

        // Ensure high-importance notification channel is registered on Android
        const AndroidNotificationChannel channel = AndroidNotificationChannel(
          'mota_scholarship_alerts',
          'MoTA Scholarship Alerts',
          description: 'Real-time scholarship verification, sanction and disbursement alerts',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        );

        final androidPlugin = _localNotifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin != null) {
          await androidPlugin.createNotificationChannel(channel);
          await androidPlugin.requestNotificationsPermission();
        }
      } catch (locErr) {
        developer.log('Local notifications initialization note: $locErr', name: 'PushNotificationService');
      }

      // 2. Initialize Firebase Core & Cloud Messaging
      try {
        await Firebase.initializeApp();
        final messaging = FirebaseMessaging.instance;
        await messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );

        // Register top-level background message handler for background/closed app state
        FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

        _fcmToken = await messaging.getToken();
        developer.log('FCM Token acquired: $_fcmToken', name: 'PushNotificationService');

        // Handle notification click when app was in background
        FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
          _openNotificationsScreen();
        });

        // Handle notification click when app was launched from terminated state
        final initialMsg = await messaging.getInitialMessage();
        if (initialMsg != null) {
          Future.delayed(const Duration(milliseconds: 1200), () {
            _openNotificationsScreen();
          });
        }

        // Listen for foreground push messages
        FirebaseMessaging.onMessage.listen((RemoteMessage message) {
          final notification = message.notification;
          final notif = AppNotificationModel(
            id: message.messageId ?? 'fcm-${DateTime.now().millisecondsSinceEpoch}',
            studentId: message.data['student_id'] ?? SupabaseService.currentStudent?.id ?? '',
            applicationId: message.data['application_id'],
            title: notification?.title ?? message.data['title'] ?? 'MoTA Scholarship Alert',
            message: notification?.body ?? message.data['message'] ?? message.data['body'] ?? '',
            type: message.data['type'] ?? 'info',
            actionType: message.data['action_type'],
            createdAt: DateTime.now(),
          );
          handleIncomingMessage(notif);
        });
      } catch (fbErr) {
        developer.log('Firebase FCM native init note (fallback active): $fbErr', name: 'PushNotificationService');
      }

      // 3. Start Dual-Watch Engine (Supabase Realtime Stream + 3-Second High Reliability Polling)
      // When an officer triggers ANY action in MoTA Web Dashboard, immediately pop up floating banner!
      _startLiveWatcher();

      _isInitialized = true;

      // Auto-register device token if student is logged in
      final student = SupabaseService.currentStudent;
      if (student != null) {
        await registerStudentDevice(student.id);
      }
    } catch (e, st) {
      developer.log(
        'PushNotificationService initialization error: $e',
        error: e,
        stackTrace: st,
        name: 'PushNotificationService',
      );
    }
  }

  /// Start live watcher combining Realtime WebSocket stream with high-reliability 3-second polling
  void _startLiveWatcher() {
    // 1. Supabase Realtime Stream
    try {
      _supabaseRealtimeSub?.cancel();
      _supabaseRealtimeSub = SupabaseService.streamNotifications().listen((list) {
        _handleIncomingNotificationBatch(list);
      });
    } catch (e) {
      developer.log('Realtime stream subscription notice: $e', name: 'PushNotificationService');
    }

    // 2. High-reliability Polling (every 3 seconds)
    // Guarantees notifications ALWAYS pop up even if Supabase Realtime WS is blocked, disconnected, or disabled
    _liveWatcherTimer?.cancel();
    _liveWatcherTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      try {
        final list = await SupabaseService.fetchNotifications();
        _handleIncomingNotificationBatch(list);
      } catch (_) {}
    });
  }

  /// Process incoming notification batch from Realtime or Poller
  void _handleIncomingNotificationBatch(List<AppNotificationModel> list) {
    if (list.isEmpty) return;

    if (!_hasRecordedInitialIds) {
      _hasRecordedInitialIds = true;
      for (final n in list) {
        _seenNotificationIds.add(n.id);
      }
      // Check for any recent unread notifications on startup (e.g. from officer action before app opened)
      final unreadList = list.where((n) => !n.isRead).toList();
      if (unreadList.isNotEmpty) {
        final latest = unreadList.first;
        Future.delayed(const Duration(milliseconds: 1200), () {
          handleIncomingMessage(latest);
        });
      }
      return;
    }

    // Check for any newly arrived unseen notifications
    for (final notif in list) {
      if (!_seenNotificationIds.contains(notif.id)) {
        _seenNotificationIds.add(notif.id);
        if (!notif.isRead) {
          handleIncomingMessage(notif);
        }
      }
    }
  }

  /// Register or update student device FCM token in Supabase
  Future<void> registerStudentDevice(String studentId, [String? explicitToken]) async {
    try {
      final tokenToUse = explicitToken ?? _fcmToken ?? _generateDeviceToken(studentId);
      _fcmToken = tokenToUse;

      final success = await SupabaseService.updateFcmToken(studentId, tokenToUse);
      if (success) {
        developer.log(
          'FCM device token registered for student $studentId: ${tokenToUse.substring(0, 16)}...',
          name: 'PushNotificationService',
        );
      }
    } catch (e) {
      developer.log('Failed to register FCM device token: $e', name: 'PushNotificationService');
    }
  }

  /// Broadcast a notification received while app is active and show floating banner
  void handleIncomingMessage(AppNotificationModel notification) {
    developer.log(
      'Incoming Push Notification: ${notification.title} - ${notification.message}',
      name: 'PushNotificationService',
    );

    // 1. Send to active in-screen listener (e.g., NotificationsScreen list)
    _foregroundNotificationController.add(notification);

    // 2. Trigger native Android system heads-up floating notification
    showSystemNotification(notification);

    // 3. Trigger in-app animated floating banner card at top of screen
    showFloatingInAppBanner(notification);

    // 4. Notify all active screens (Applications, Status, Timeline) to refresh immediately
    notifyApplicationStatusChanged();
  }

  /// Show native Android heads-up system notification with high importance
  Future<void> showSystemNotification(AppNotificationModel notif) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'mota_scholarship_alerts',
        'MoTA Scholarship Alerts',
        channelDescription: 'Real-time scholarship verification, sanction and disbursement alerts',
        importance: Importance.max,
        priority: Priority.high,
        playSound: true,
        enableVibration: true,
        fullScreenIntent: true,
        ticker: 'MoTA Alert',
      );
      const details = NotificationDetails(android: androidDetails);

      await _localNotifications.show(
        notif.id.hashCode,
        notif.title,
        notif.message,
        details,
        payload: notif.id,
      );
    } catch (e) {
      developer.log('Native system notification error: $e', name: 'PushNotificationService');
    }
  }

  /// Safely find active OverlayState across navigatorKey and currentContext
  OverlayState? _findOverlay() {
    try {
      if (navigatorKey?.currentState?.overlay != null) {
        return navigatorKey!.currentState!.overlay;
      }
    } catch (_) {}
    try {
      final ctx = navigatorKey?.currentContext;
      if (ctx != null) {
        final ov = Overlay.maybeOf(ctx);
        if (ov != null) return ov;
      }
    } catch (_) {}
    return null;
  }

  /// Display a floating, animated top banner over any active screen with multi-attempt retry
  void showFloatingInAppBanner(AppNotificationModel notif) {
    int attempts = 0;
    void tryDisplay() {
      final overlay = _findOverlay();
      if (overlay != null) {
        _displayBanner(overlay, notif);
      } else if (attempts < 10) {
        attempts++;
        Future.delayed(const Duration(milliseconds: 250), tryDisplay);
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => tryDisplay());
  }

  void _displayBanner(OverlayState overlay, AppNotificationModel notif) {
    try {
      if (_activeBannerEntry != null) {
        try {
          if (_activeBannerEntry!.mounted) {
            _activeBannerEntry!.remove();
          }
        } catch (_) {}
        _activeBannerEntry = null;
      }

      late OverlayEntry entry;
      entry = OverlayEntry(
        builder: (context) => _FloatingBannerWidget(
          notification: notif,
          onDismiss: () {
            try {
              if (entry.mounted) {
                entry.remove();
              }
            } catch (_) {}
            if (_activeBannerEntry == entry) _activeBannerEntry = null;
          },
          onTap: () {
            try {
              if (entry.mounted) {
                entry.remove();
              }
            } catch (_) {}
            if (_activeBannerEntry == entry) _activeBannerEntry = null;
            routeNotification(notif);
          },
        ),
      );

      _activeBannerEntry = entry;
      overlay.insert(entry);
    } catch (e) {
      developer.log('Error displaying floating banner: $e', name: 'PushNotificationService');
    }
  }

  /// Route user to relevant screen on notification tap
  void routeNotification(AppNotificationModel notif) {
    final context = navigatorKey?.currentContext;
    if (context == null) return;

    final act = notif.actionType?.toLowerCase() ?? '';
    if (act == 'open_application') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CheckScholarshipStatusScreen()),
      );
    } else if (act == 'upload_document') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const DigivaultScreen()),
      );
    } else if (act == 'view_payment') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ReceiptScreen()),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NotificationsScreen()),
      );
    }
  }

  void _openNotificationsScreen() {
    final context = navigatorKey?.currentContext;
    if (context != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const NotificationsScreen()),
      );
    }
  }

  /// Manually trigger a demo floating banner to instantly test and verify the UI
  void triggerDemoFloatingBanner({
    String? title,
    String? message,
    String type = 'payment',
    String actionType = 'view_payment',
  }) {
    final notif = AppNotificationModel(
      id: 'demo-${DateTime.now().millisecondsSinceEpoch}',
      studentId: SupabaseService.currentStudent?.id ?? 'demo-student',
      title: title ?? 'Scholarship Disbursed: ₹20,000',
      message: message ?? 'Direct Benefit Transfer (DBT) has been credited to your bank account via PFMS. UTR: DBT98234129.',
      type: type,
      actionType: actionType,
      createdAt: DateTime.now(),
    );
    handleIncomingMessage(notif);
  }

  /// Simulate receiving a test push notification (useful for local dev & demo)
  void simulatePushNotification({
    required String title,
    required String message,
    String type = 'payment',
    String? applicationId,
  }) {
    final notif = AppNotificationModel(
      id: 'sim-${DateTime.now().millisecondsSinceEpoch}',
      studentId: SupabaseService.currentStudent?.id ?? '',
      applicationId: applicationId,
      title: title,
      message: message,
      type: type,
      isPushed: true,
      createdAt: DateTime.now(),
    );
    handleIncomingMessage(notif);
  }

  String _generateDeviceToken(String studentId) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final hash = (studentId + timestamp.toString()).hashCode.abs();
    return 'fcm_mota_${studentId.substring(0, studentId.length.clamp(0, 8))}_$hash';
  }

  void dispose() {
    _supabaseRealtimeSub?.cancel();
    _liveWatcherTimer?.cancel();
    _foregroundNotificationController.close();
    _applicationStatusUpdateController.close();
  }
}

/// Floating Heads-Up Banner Widget
class _FloatingBannerWidget extends StatefulWidget {
  final AppNotificationModel notification;
  final VoidCallback onDismiss;
  final VoidCallback onTap;

  const _FloatingBannerWidget({
    required this.notification,
    required this.onDismiss,
    required this.onTap,
  });

  @override
  State<_FloatingBannerWidget> createState() => _FloatingBannerWidgetState();
}

class _FloatingBannerWidgetState extends State<_FloatingBannerWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  Timer? _autoDismissTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward();
    try {
      HapticFeedback.mediumImpact();
    } catch (_) {}

    // Auto dismiss after 6 seconds
    _autoDismissTimer = Timer(const Duration(seconds: 6), _dismiss);
  }

  void _dismiss() async {
    _autoDismissTimer?.cancel();
    if (mounted) {
      await _controller.reverse();
      widget.onDismiss();
    }
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notif = widget.notification;
    Color accentColor = const Color(0xFF5D2A33);
    Color bgColor = Colors.white;
    IconData icon = Icons.notifications_active;

    switch (notif.type.toLowerCase()) {
      case 'payment':
        accentColor = const Color(0xFF1B5E20);
        icon = Icons.account_balance_wallet;
        break;
      case 'alert':
      case 'deficiency':
        accentColor = const Color(0xFFB71C1C);
        icon = Icons.warning_amber_rounded;
        break;
      case 'success':
        accentColor = const Color(0xFF2E7D32);
        icon = Icons.check_circle_outline;
        break;
      case 'warning':
        accentColor = const Color(0xFFE65100);
        icon = Icons.info_outline;
        break;
      default:
        accentColor = const Color(0xFF5D2A33);
        icon = Icons.notifications;
    }

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Dismissible(
                key: Key(notif.id),
                direction: DismissDirection.up,
                onDismissed: (_) => widget.onDismiss(),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: widget.onTap,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: accentColor.withValues(alpha: 0.35),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(icon, color: accentColor, size: 22),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        notif.title,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1E1E1E),
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: accentColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        'LIVE',
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w900,
                                          color: accentColor,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  notif.message,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF4A4A4A),
                                    height: 1.3,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Text(
                                      'Tap to view details',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: accentColor,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(Icons.arrow_forward_ios, size: 10, color: accentColor),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: _dismiss,
                            child: const Padding(
                              padding: EdgeInsets.all(4.0),
                              child: Icon(Icons.close, size: 16, color: Color(0xFF9E9E9E)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
