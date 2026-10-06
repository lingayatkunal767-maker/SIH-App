import 'package:flutter/material.dart';

class JagoStatusItem {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final Color? subtitleColor;
  final String? badgeText;
  final IconData? badgeIcon;

  const JagoStatusItem({
    required this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.subtitleColor,
    this.badgeText,
    this.badgeIcon,
  });
}

class JagoStatusCard {
  final String schemeName;
  final String status;
  final String statusSubtitle;
  final List<JagoStatusItem> items;
  final String? actionButtonText;
  final IconData? actionButtonIcon;
  final VoidCallback? onAction;

  const JagoStatusCard({
    required this.schemeName,
    required this.status,
    required this.statusSubtitle,
    required this.items,
    this.actionButtonText,
    this.actionButtonIcon,
    this.onAction,
  });
}

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final JagoStatusCard? statusCard;
  final List<String>? suggestionChips;
  final bool isTyping;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.statusCard,
    this.suggestionChips,
    this.isTyping = false,
  });

  ChatMessage copyWith({
    String? id,
    String? text,
    bool? isUser,
    DateTime? timestamp,
    JagoStatusCard? statusCard,
    List<String>? suggestionChips,
    bool? isTyping,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      text: text ?? this.text,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      statusCard: statusCard ?? this.statusCard,
      suggestionChips: suggestionChips ?? this.suggestionChips,
      isTyping: isTyping ?? this.isTyping,
    );
  }
}
