import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/poll_room.dart';
import 'poll_option_tile.dart';

class PollSectionView extends StatelessWidget {
  const PollSectionView({
    super.key,
    required this.room,
    required this.currentUid,
    required this.isSubmittingVote,
    required this.isTogglingStatus,
    required this.onVote,
    required this.onToggleRoomOpen,
  });

  final PollRoom room;
  final String currentUid;
  final bool isSubmittingVote;
  final bool isTogglingStatus;
  final ValueChanged<String> onVote;
  final ValueChanged<bool> onToggleRoomOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isHost = room.isHost(currentUid);
    final canVote = room.isOpen && !room.hasVoted && !isSubmittingVote;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ActionChip(
                avatar: const Icon(Icons.copy_rounded, size: 16),
                label: Text(
                  room.code,
                  style: theme.textTheme.labelLarge?.copyWith(
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: room.code));
                  HapticFeedback.lightImpact();
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text('تم نسخ كود الغرفة: ${room.code}'),
                      ),
                    );
                },
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                child: Chip(
                  key: ValueKey<bool>(room.isOpen),
                  avatar: Icon(
                    room.isOpen
                        ? Icons.radio_button_checked_rounded
                        : Icons.lock_outline_rounded,
                    size: 16,
                    color: room.isOpen
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                  label: Text(room.isOpen ? 'التصويت مفتوح' : 'التصويت مغلق'),
                  backgroundColor: room.isOpen
                      ? colorScheme.primaryContainer.withValues(alpha: 0.5)
                      : colorScheme.surfaceContainerHighest,
                ),
              ),
              Chip(
                avatar: const Icon(Icons.how_to_vote_outlined, size: 16),
                label: Text('${room.totalVotes} صوت'),
              ),
            ],
          ),
          if (isHost) ...[
            const SizedBox(height: 12),
            Card(
              margin: EdgeInsets.zero,
              child: SwitchListTile(
                dense: true,
                title: const Text('فتح التصويت للطلاب'),
                subtitle: Text(
                  room.isOpen
                      ? 'الطلاب يمكنهم التصويت الآن'
                      : 'التصويت متوقف حالياً (وضع العرض فقط)',
                ),
                value: room.isOpen,
                onChanged: isTogglingStatus ? null : onToggleRoomOpen,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            room.question,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            room.hasVoted
                ? 'تم تسجيل صوتك — تتحدث النتائج مباشرة.'
                : room.isOpen
                ? 'اختر إجابة واحدة للمشاركة في التصويت المباشر.'
                : 'أغلق المحاضر التصويت لهذه الجولة.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (isSubmittingVote) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
          const SizedBox(height: 16),
          for (var i = 0; i < room.options.length; i++) ...[
            PollOptionTile(
              option: room.options[i],
              fraction: room.fractionFor(room.options[i].id),
              percentage: room.percentageFor(room.options[i].id),
              isSelected: room.userVotedOptionId == room.options[i].id,
              canVote: canVote,
              onTap: () => onVote(room.options[i].id),
            ),
            if (i < room.options.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}
