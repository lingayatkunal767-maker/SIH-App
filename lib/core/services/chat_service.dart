// lib/core/services/chat_service.dart
// Handles live support chat — create tickets, send messages, load history

import 'dart:developer' as developer;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:sih_app/models/chat_ticket.dart';
import 'package:sih_app/models/chat_message.dart';

class ChatService {
  static final SupabaseClient _client = Supabase.instance.client;

  // ── Tickets ────────────────────────────────────────────────

  /// Create a new support ticket
  static Future<ChatTicketModel?> createTicket({
    required String studentId,
    String? applicationId,
    required String subject,
    String priority = 'Medium',
  }) async {
    try {
      final res = await _client
          .from('chat_tickets')
          .insert({
            'student_id': studentId,
            if (applicationId != null) 'application_id': applicationId,
            'subject': subject,
            'priority': priority,
            'status': 'Open',
          })
          .select()
          .single();
      return ChatTicketModel.fromJson(res);
    } catch (e) {
      developer.log('ChatService: createTicket error: $e');
      return null;
    }
  }

  /// Fetch all tickets for a student
  static Future<List<ChatTicketModel>> fetchTickets(String studentId) async {
    try {
      final res = await _client
          .from('chat_tickets')
          .select()
          .eq('student_id', studentId)
          .order('last_message_at', ascending: false);
      return (res as List).map((e) => ChatTicketModel.fromJson(e)).toList();
    } catch (e) {
      developer.log('ChatService: fetchTickets error: $e');
      return [];
    }
  }

  // ── Messages ───────────────────────────────────────────────

  /// Load all messages for a ticket
  static Future<List<ChatMessageModel>> fetchMessages(
      String ticketId) async {
    try {
      final res = await _client
          .from('chat_messages')
          .select()
          .eq('ticket_id', ticketId)
          .order('sent_at', ascending: true);
      return (res as List).map((e) => ChatMessageModel.fromJson(e)).toList();
    } catch (e) {
      developer.log('ChatService: fetchMessages error: $e');
      return [];
    }
  }

  /// Send a message in a ticket
  static Future<ChatMessageModel?> sendMessage({
    required String ticketId,
    required String senderId,
    required String content,
    String senderRole = 'student',
    String? attachmentUrl,
  }) async {
    try {
      final res = await _client
          .from('chat_messages')
          .insert({
            'ticket_id': ticketId,
            'sender_id': senderId,
            'sender_role': senderRole,
            'content': content,
            if (attachmentUrl != null) 'attachment_url': attachmentUrl,
          })
          .select()
          .single();
      return ChatMessageModel.fromJson(res);
    } catch (e) {
      developer.log('ChatService: sendMessage error: $e');
      return null;
    }
  }

  /// Stream of realtime messages for a ticket
  static Stream<List<ChatMessageModel>> streamMessages(String ticketId) {
    return _client
        .from('chat_messages')
        .stream(primaryKey: ['id'])
        .eq('ticket_id', ticketId)
        .order('sent_at', ascending: true)
        .map((list) =>
            list.map((e) => ChatMessageModel.fromJson(e)).toList());
  }

  /// Add a JAGO bot message to a ticket
  static Future<void> sendBotMessage({
    required String ticketId,
    required String botId,
    required String content,
  }) async {
    try {
      await _client.from('chat_messages').insert({
        'ticket_id': ticketId,
        'sender_id': botId,
        'sender_role': 'jago_bot',
        'content': content,
      });
    } catch (e) {
      developer.log('ChatService: sendBotMessage error: $e');
    }
  }

  /// Close a resolved ticket
  static Future<void> closeTicket(String ticketId) async {
    try {
      await _client
          .from('chat_tickets')
          .update({'status': 'Resolved', 'resolved_at': DateTime.now().toIso8601String()})
          .eq('id', ticketId);
    } catch (e) {
      developer.log('ChatService: closeTicket error: $e');
    }
  }
}
