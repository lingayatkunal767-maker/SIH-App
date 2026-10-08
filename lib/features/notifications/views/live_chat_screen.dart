// lib/features/notifications/views/live_chat_screen.dart
// Full realtime support chat UI

import 'package:flutter/material.dart';
import 'package:sih_app/core/services/chat_service.dart';
import 'package:sih_app/core/services/supabase_service.dart';
import 'package:sih_app/models/chat_message.dart';
import 'package:sih_app/models/chat_ticket.dart';

class LiveChatScreen extends StatefulWidget {
  final ChatTicketModel ticket;
  const LiveChatScreen({super.key, required this.ticket});

  @override
  State<LiveChatScreen> createState() => _LiveChatScreenState();
}

class _LiveChatScreenState extends State<LiveChatScreen> {
  static const Color _brown = Color(0xFF4B2127);
  static const Color _bg = Color(0xFFFFF5F6);
  static const Color _cardBg = Colors.white;

  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();

  List<ChatMessageModel> _messages = [];
  bool _loading = true;
  bool _sending = false;

  late final Stream<List<ChatMessageModel>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = ChatService.streamMessages(widget.ticket.id);
    _loadInitial();
  }

  Future<void> _loadInitial() async {
    final msgs = await ChatService.fetchMessages(widget.ticket.id);
    if (mounted) setState(() { _messages = msgs; _loading = false; });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;

    final studentId = SupabaseService.currentStudent?.id;
    if (studentId == null) return;

    setState(() => _sending = true);
    _ctrl.clear();

    await ChatService.sendMessage(
      ticketId: widget.ticket.id,
      senderId: studentId,
      content: text,
    );

    setState(() => _sending = false);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildStatusBanner(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: _brown))
                : StreamBuilder<List<ChatMessageModel>>(
                    stream: _stream,
                    initialData: _messages,
                    builder: (context, snap) {
                      final msgs = snap.data ?? _messages;
                      if (msgs.isEmpty) return _buildEmptyState();
                      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
                      return ListView.builder(
                        controller: _scroll,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        itemCount: msgs.length,
                        itemBuilder: (_, i) => _buildBubble(msgs[i]),
                      );
                    },
                  ),
          ),
          _buildInputBar(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _brown,
      foregroundColor: Colors.white,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('MoTA Support',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text(widget.ticket.subject,
              style: const TextStyle(fontSize: 11, color: Colors.white70),
              overflow: TextOverflow.ellipsis),
        ],
      ),
      actions: [
        Container(
          margin: const EdgeInsets.only(right: 16, top: 12, bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: widget.ticket.isOpen
                ? Colors.green.withValues(alpha: 0.3)
                : Colors.grey.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: widget.ticket.isOpen ? Colors.green : Colors.grey,
              width: 1,
            ),
          ),
          child: Text(
            widget.ticket.status,
            style: TextStyle(
              color: widget.ticket.isOpen ? Colors.greenAccent : Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBanner() {
    return Container(
      width: double.infinity,
      color: const Color(0xFFFBE9EB),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.support_agent, color: _brown, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Ticket #${widget.ticket.id.substring(0, 8).toUpperCase()} • Priority: ${widget.ticket.priority}',
              style: const TextStyle(
                  color: _brown, fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(ChatMessageModel msg) {
    final isMe = msg.isFromStudent;
    final isBot = msg.isFromBot;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: isBot
                  ? const Color(0xFF4B2127)
                  : const Color(0xFF2E7D32),
              child: Icon(
                isBot ? Icons.smart_toy : Icons.support_agent,
                color: Colors.white,
                size: 14,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isMe ? _brown : _cardBg,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isMe ? 16 : 4),
                  bottomRight: Radius.circular(isMe ? 4 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!isMe)
                    Text(
                      isBot ? 'JAGO AI Assistant' : 'MoTA Support Agent',
                      style: TextStyle(
                        color: isBot ? _brown : const Color(0xFF2E7D32),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  if (!isMe) const SizedBox(height: 4),
                  Text(
                    msg.content,
                    style: TextStyle(
                      color: isMe ? Colors.white : const Color(0xFF36151C),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(msg.sentAt),
                    style: TextStyle(
                      color: isMe
                          ? Colors.white.withValues(alpha: 0.6)
                          : Colors.grey,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMe) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _ctrl,
              maxLines: null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Type your message...',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                filled: true,
                fillColor: const Color(0xFFFFF5F6),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(
                      color: Color(0xFFE5D5D8), width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: _brown, width: 1.5),
                ),
              ),
              onSubmitted: (_) => _send(),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _sending ? null : _send,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: _sending ? Colors.grey : _brown,
                shape: BoxShape.circle,
              ),
              child: _sending
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.send_rounded,
                      color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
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
            child: const Icon(Icons.chat_bubble_outline,
                color: _brown, size: 40),
          ),
          const SizedBox(height: 16),
          const Text('No messages yet',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF36151C))),
          const SizedBox(height: 8),
          const Text('Start the conversation below!',
              style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
