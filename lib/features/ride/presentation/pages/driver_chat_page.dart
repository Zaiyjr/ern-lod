import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/driver.dart';

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.fromRider,
    required this.timeLabel,
  });

  final String text;
  final bool fromRider;
  final String timeLabel;
}

/// Native iOS Cupertino chat screen between passenger and assigned driver,
/// featuring one-tap quick replies and pickup-note messaging (`design.md` v4.0).
class DriverChatPage extends StatefulWidget {
  const DriverChatPage({
    super.key,
    required this.driver,
    required this.pickup,
  });

  final Driver driver;
  final String pickup;

  @override
  State<DriverChatPage> createState() => _DriverChatPageState();
}

class _DriverChatPageState extends State<DriverChatPage> {
  static const List<String> _quickReplies = [
    "I'm at the pickup point",
    'Coming down in 2 min',
    'Waiting at the main gate',
    'Please call when you arrive',
  ];

  final TextEditingController _controller = TextEditingController();
  late final List<_ChatMessage> _messages;

  @override
  void initState() {
    super.initState();
    _messages = [
      _ChatMessage(
        text: 'Hi! On my way to ${widget.pickup}.',
        fromRider: false,
        timeLabel: _nowTime(),
      ),
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static String _nowTime() {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  void _sendMessage(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return;
    setState(() {
      _messages.add(
        _ChatMessage(
          text: trimmed,
          fromRider: true,
          timeLabel: _nowTime(),
        ),
      );
      _controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return CupertinoPageScaffold(
      backgroundColor: colors.base,
      navigationBar: CupertinoNavigationBar(
        previousPageTitle: 'Ride',
        middle: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.driver.name,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
            Text(
              '${widget.driver.vehicle} · ${widget.driver.plate}',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
        backgroundColor: colors.surface.withValues(alpha: 0.92),
        border: Border(bottom: BorderSide(color: colors.line, width: 0.5)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Message thread
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.md,
                ),
                itemCount: _messages.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return Align(
                    alignment: msg.fromRider
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * 0.76,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: msg.fromRider ? colors.brand : colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: msg.fromRider
                              ? null
                              : Border.all(color: colors.line, width: 0.5),
                        ),
                        child: Column(
                          crossAxisAlignment: msg.fromRider
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Text(
                              msg.text,
                              style: TextStyle(
                                fontSize: 15,
                                color: msg.fromRider
                                    ? Colors.white
                                    : colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              msg.timeLabel,
                              style: TextStyle(
                                fontSize: 11,
                                color: msg.fromRider
                                    ? Colors.white.withValues(alpha: 0.78)
                                    : colors.textMuted,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Quick reply pills
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                scrollDirection: Axis.horizontal,
                itemCount: _quickReplies.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final reply = _quickReplies[index];
                  return Center(
                    child: CupertinoButton(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      minimumSize: const Size(44, 36),
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(18),
                      onPressed: () => _sendMessage(reply),
                      child: Text(
                        reply,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Input bar
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                10,
                AppSpacing.md,
                10,
              ),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(
                  top: BorderSide(color: colors.line, width: 0.5),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoTextField(
                      key: const Key('driver_chat_input'),
                      controller: _controller,
                      placeholder: 'Add pickup note or message…',
                      placeholderStyle: TextStyle(
                        fontSize: 15,
                        color: colors.textMuted,
                      ),
                      style: TextStyle(
                        fontSize: 15,
                        color: colors.textPrimary,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: colors.base,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: colors.line, width: 0.5),
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: _sendMessage,
                    ),
                  ),
                  const SizedBox(width: 10),
                  CupertinoButton(
                    key: const Key('driver_chat_send_button'),
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(44, 44),
                    color: colors.brand,
                    borderRadius: BorderRadius.circular(22),
                    onPressed: () => _sendMessage(_controller.text),
                    child: const Icon(
                      LucideIcons.send,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
