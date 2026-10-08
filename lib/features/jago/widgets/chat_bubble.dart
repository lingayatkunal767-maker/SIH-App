import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sih_app/features/jago/models/chat_message.dart';
import 'package:sih_app/features/jago/utils/jago_localization.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final String languageCode;
  final Function(String chipText)? onChipTap;
  final VoidCallback? onListenTap;

  static const Color _brown = Color(0xFF4B2127);
  static const Color _cardBg = Colors.white;
  static const Color _softPeach = Color(0xFFFBE9EB);
  static const Color _textDark = Color(0xFF36151C);
  static const Color _textLight = Color(0xFF757575);

  const ChatBubble({
    super.key,
    required this.message,
    this.languageCode = 'EN',
    this.onChipTap,
    this.onListenTap,
  });

  @override
  Widget build(BuildContext context) {
    if (message.isUser) {
      return _buildUserBubble(context);
    } else {
      return _buildBotBubble(context);
    }
  }

  Widget _buildUserBubble(BuildContext context) {
    final timeStr = DateFormat('hh:mm a').format(message.timestamp);
    final maxWidth = MediaQuery.of(context).size.width * 0.82;

    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              constraints: BoxConstraints(maxWidth: maxWidth),
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: _brown,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                  topRight: Radius.circular(4),
                ),
              ),
              child: Text(
                message.text,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  timeStr,
                  style: const TextStyle(
                    fontSize: 10,
                    color: _textLight,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.done_all, size: 12, color: _brown),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBotBubble(BuildContext context) {
    final timeStr = DateFormat('hh:mm a').format(message.timestamp);
    final maxWidth = MediaQuery.of(context).size.width * 0.86;

    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bot header label with overflow protection
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: _brown,
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(Icons.smart_toy, color: Colors.white, size: 14),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    JagoStrings.get('assistantBadge', languageCode),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: _textLight,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Message container
            Container(
              constraints: BoxConstraints(maxWidth: maxWidth),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _cardBg,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(4),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(
                    message.text,
                    style: const TextStyle(
                      fontSize: 14,
                      color: _textDark,
                      height: 1.5,
                    ),
                  ),

                  // Optional Status Card
                  if (message.statusCard != null) ...[
                    const SizedBox(height: 16),
                    _buildStatusCard(context, message.statusCard!),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 6),

            // Time & Listen button
            Row(
              children: [
                Text(
                  timeStr,
                  style: const TextStyle(
                    fontSize: 10,
                    color: _textLight,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: onListenTap,
                  borderRadius: BorderRadius.circular(4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.volume_up_outlined,
                          size: 12, color: _brown),
                      const SizedBox(width: 4),
                      Text(
                        JagoStrings.get('listen', languageCode),
                        style: const TextStyle(
                          fontSize: 10,
                          color: _brown,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            // Follow-up suggestion chips
            if (message.suggestionChips != null &&
                message.suggestionChips!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: message.suggestionChips!.map((chip) {
                  return InkWell(
                    onTap: () => onChipTap?.call(chip),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _softPeach,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE5D5D8)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.touch_app, size: 12, color: _brown),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              chip,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _brown,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(BuildContext context, JagoStatusCard card) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _softPeach,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  card.schemeName,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _textDark,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  card.status,
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: _brown,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Items
          ...card.items.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;

            return Column(
              children: [
                if (idx > 0)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Divider(height: 1, color: Color(0xFFE5D5D8)),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(item.icon,
                        size: 18, color: item.iconColor ?? _textDark),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.bold,
                              color: _textDark,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                          if (item.subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              item.subtitle!,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: item.subtitleColor ?? _textLight,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (item.badgeText != null) ...[
                      const SizedBox(width: 6),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 3),
                          decoration: BoxDecoration(
                            color: _cardBg,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (item.badgeIcon != null) ...[
                                Icon(item.badgeIcon,
                                    size: 11, color: _textDark),
                                const SizedBox(width: 3),
                              ],
                              Flexible(
                                child: Text(
                                  item.badgeText!,
                                  style: const TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: _textDark,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            );
          }),

          // Action button
          if (card.actionButtonText != null) ...[
            const SizedBox(height: 12),
            InkWell(
              onTap: card.onAction,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE5D5D8),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (card.actionButtonIcon != null) ...[
                      Icon(card.actionButtonIcon, size: 15, color: _brown),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        card.actionButtonText!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: _brown,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward, size: 15, color: _brown),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
