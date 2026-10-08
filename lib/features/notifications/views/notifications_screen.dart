// lib/features/notifications/views/notifications_screen.dart
// Full realtime notifications screen with live badge, categories, and action routing

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sih_app/core/services/realtime_service.dart';
import 'package:sih_app/core/services/chat_service.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/notification.dart';
import 'package:sih_app/models/chat_ticket.dart';
import 'package:sih_app/features/notifications/views/live_chat_screen.dart';
import 'package:sih_app/features/documents/views/document_provisioning_screen.dart';
import 'package:sih_app/features/applications/views/applications_screen.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with SingleTickerProviderStateMixin {
  static const Color _brown = Color(0xFF4B2127);
  static const Color _bg = Color(0xFFFFF5F6);
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _brown,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Notifications & Support',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        actions: [
          TextButton(
            onPressed: () {
              final studentId = SupabaseService.currentStudent?.id;
              if (studentId != null) {
                context.read<RealtimeService>().markAllAsRead();
              }
            },
            child: const Text('Mark All Read',
                style: TextStyle(color: Colors.white70, fontSize: 13)),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white54,
          tabs: const [
            Tab(text: 'Notifications'),
            Tab(text: 'Live Support'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _NotificationsTab(),
          _SupportTab(),
        ],
      ),
    );
  }
}

// ── Notifications Tab ──────────────────────────────────────────
class _NotificationsTab extends StatelessWidget {
  static const Color _brown = Color(0xFF4B2127);

  @override
  Widget build(BuildContext context) {
    final service = context.watch<RealtimeService>();
    final notifications = service.notifications;

    if (notifications.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: notifications.length,
      separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
      itemBuilder: (_, i) => _NotificationTile(
        notif: notifications[i],
        onTap: () => _handleTap(context, notifications[i], service),
      ),
    );
  }

  void _handleTap(BuildContext context, AppNotificationModel notif,
      RealtimeService service) {
    service.markAsRead(notif.id);
    
    if (notif.actionType == 'upload_document') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const DocumentProvisioningScreen(isFromCreateAccount: false),
        ),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ApplicationsScreen(onNavigate: (int index) {
            Navigator.popUntil(context, (route) => route.isFirst);
          }),
        ),
      );
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFFBE9EB),
              borderRadius: BorderRadius.circular(40),
            ),
            child: const Icon(Icons.notifications_none,
                color: _brown, size: 40),
          ),
          const SizedBox(height: 16),
          const Text('All caught up!',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF36151C))),
          const SizedBox(height: 8),
          const Text('No notifications yet.',
              style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotificationModel notif;
  final VoidCallback onTap;
  const _NotificationTile({required this.notif, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        color: notif.isRead
            ? Colors.white
            : const Color(0xFFFFF5F6),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildIcon(),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notif.title,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: notif.isRead
                                ? FontWeight.normal
                                : FontWeight.bold,
                            color: const Color(0xFF36151C),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!notif.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF4B2127),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notif.message,
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF757575)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _timeAgo(notif.createdAt),
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    IconData icon;
    Color color;
    Color bg;

    switch (notif.type) {
      case 'payment':
        icon = Icons.account_balance_wallet;
        color = const Color(0xFF2E7D32);
        bg = const Color(0xFFE8F5E9);
        break;
      case 'success':
        icon = Icons.check_circle_outline;
        color = const Color(0xFF1565C0);
        bg = const Color(0xFFE3F2FD);
        break;
      case 'alert':
      case 'deficiency':
        icon = Icons.warning_amber_rounded;
        color = const Color(0xFFE65100);
        bg = const Color(0xFFFFF3E0);
        break;
      case 'warning':
        icon = Icons.cancel_outlined;
        color = const Color(0xFFC62828);
        bg = const Color(0xFFFFEBEE);
        break;
      default:
        icon = Icons.info_outline;
        color = const Color(0xFF4B2127);
        bg = const Color(0xFFFBE9EB);
    }

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, color: color, size: 22),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

// ── Support Tab ────────────────────────────────────────────────
class _SupportTab extends StatefulWidget {
  @override
  State<_SupportTab> createState() => _SupportTabState();
}

class _SupportTabState extends State<_SupportTab> {
  static const Color _brown = Color(0xFF4B2127);
  List<ChatTicketModel> _tickets = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTickets();
  }

  Future<void> _loadTickets() async {
    final studentId = SupabaseService.currentStudent?.id;
    if (studentId == null) {
      setState(() => _loading = false);
      return;
    }
    final tickets = await ChatService.fetchTickets(studentId);
    setState(() { _tickets = tickets; _loading = false; });
  }

  Future<void> _openNewTicket() async {
    final studentId = SupabaseService.currentStudent?.id;
    if (studentId == null) return;

    final subject = await showDialog<String>(
      context: context,
      builder: (_) => _NewTicketDialog(),
    );
    if (subject == null || subject.isEmpty) return;

    final ticket = await ChatService.createTicket(
      studentId: studentId,
      subject: subject,
    );
    if (ticket != null && mounted) {
      setState(() => _tickets.insert(0, ticket));
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => LiveChatScreen(ticket: ticket)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: _brown));
    }

    return Column(
      children: [
        // New ticket button
        Container(
          width: double.infinity,
          margin: const EdgeInsets.all(16),
          child: ElevatedButton.icon(
            onPressed: _openNewTicket,
            icon: const Icon(Icons.add_comment_outlined),
            label: const Text('New Support Ticket'),
            style: ElevatedButton.styleFrom(
              backgroundColor: _brown,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),

        if (_tickets.isEmpty)
          Expanded(child: _buildEmptyState())
        else
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _tickets.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _TicketCard(
                ticket: _tickets[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) =>
                          LiveChatScreen(ticket: _tickets[i])),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.support_agent, size: 64, color: Color(0xFFE5D5D8)),
          const SizedBox(height: 16),
          const Text('No support tickets yet',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF36151C))),
          const SizedBox(height: 8),
          const Text(
            'Create a ticket to talk to a MoTA desk agent',
            style: TextStyle(color: Colors.grey, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  final ChatTicketModel ticket;
  final VoidCallback onTap;
  const _TicketCard({required this.ticket, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isOpen = ticket.isOpen;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isOpen
                ? const Color(0xFF4B2127).withValues(alpha: 0.2)
                : const Color(0xFFE5D5D8),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isOpen
                    ? const Color(0xFFE8F5E9)
                    : const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.chat_bubble_outline,
                color: isOpen
                    ? const Color(0xFF2E7D32)
                    : Colors.grey,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ticket.subject,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold,
                          color: Color(0xFF36151C))),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      _StatusChip(ticket.status),
                      const SizedBox(width: 8),
                      _PriorityChip(ticket.priority),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip(this.status);

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'Open': color = const Color(0xFF2E7D32); break;
      case 'In Progress': color = const Color(0xFF1565C0); break;
      case 'Resolved': color = Colors.grey; break;
      default: color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(status,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }
}

class _PriorityChip extends StatelessWidget {
  final String priority;
  const _PriorityChip(this.priority);

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (priority) {
      case 'Critical': color = Colors.red; break;
      case 'High': color = Colors.orange; break;
      case 'Medium': color = const Color(0xFF4B2127); break;
      default: color = Colors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(priority,
          style: TextStyle(color: color, fontSize: 11)),
    );
  }
}

class _NewTicketDialog extends StatelessWidget {
  final TextEditingController _ctrl = TextEditingController();

  _NewTicketDialog();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('New Support Ticket',
          style: TextStyle(
              fontWeight: FontWeight.bold, color: Color(0xFF36151C))),
      content: TextField(
        controller: _ctrl,
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Describe your issue...',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(10)),
            borderSide: BorderSide(color: Color(0xFF4B2127), width: 1.5),
          ),
        ),
        maxLines: 3,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, _ctrl.text.trim()),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4B2127),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Create'),
        ),
      ],
    );
  }
}
