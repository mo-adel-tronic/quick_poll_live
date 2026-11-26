import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/utils/responsive.dart';
import '../bloc/poll_bloc.dart';
import '../bloc/poll_event.dart';
import '../bloc/poll_state.dart';
import '../widgets/poll_error_view.dart';
import '../widgets/poll_section_view.dart';
import '../widgets/poll_shimmer_view.dart';
import '../widgets/qa_section_view.dart';

enum _MobileRoomTab { poll, qa }

class PollRoomPage extends StatelessWidget {
  const PollRoomPage({
    super.key,
    required this.roomCode,
    required this.currentUid,
  });

  final String roomCode;
  final String currentUid;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PollBloc>(
      create: (_) =>
          sl<PollBloc>()
            ..add(PollRoomStarted(roomCode: roomCode, currentUid: currentUid)),
      child: _PollRoomView(roomCode: roomCode),
    );
  }
}

class _PollRoomView extends StatefulWidget {
  const _PollRoomView({required this.roomCode});

  final String roomCode;

  @override
  State<_PollRoomView> createState() => _PollRoomViewState();
}

class _PollRoomViewState extends State<_PollRoomView> {
  _MobileRoomTab _selectedTab = _MobileRoomTab.poll;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('غرفة ${widget.roomCode.toUpperCase()}')),
      body: BlocListener<PollBloc, PollState>(
        // Compare monotonic feedback id so SnackBars never re-fire on live Firestore ticks.
        listenWhen: (previous, current) =>
            current.actionFeedback != null &&
            previous.actionFeedback != current.actionFeedback,
        listener: (context, state) {
          final feedback = state.actionFeedback;
          if (feedback == null) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(feedback.message),
                backgroundColor: feedback.isError
                    ? Theme.of(context).colorScheme.error
                    : null,
              ),
            );
        },
        child: BlocBuilder<PollBloc, PollState>(
          builder: (context, state) {
            switch (state.status) {
              case PollViewStatus.initial:
              case PollViewStatus.loading:
                return const PollShimmerView();
              case PollViewStatus.error:
                return PollErrorView(
                  message:
                      state.errorMessage ?? 'حدث خطأ أثناء الاتصال بالغرفة.',
                  onRetry: () =>
                      context.read<PollBloc>().add(const PollRetryRequested()),
                );
              case PollViewStatus.loaded:
                final room = state.room;
                if (room == null) {
                  return const PollShimmerView();
                }

                Widget buildPollPane() => PollSectionView(
                  room: room,
                  currentUid: state.currentUid,
                  isSubmittingVote: state.isSubmittingVote,
                  isTogglingStatus: state.isTogglingStatus,
                  onVote: (optionId) => context.read<PollBloc>().add(
                    PollVoteSubmitted(optionId: optionId),
                  ),
                  onToggleRoomOpen: (isOpen) => context.read<PollBloc>().add(
                    PollStatusToggled(isOpen: isOpen),
                  ),
                );

                Widget buildQaPane() => QaSectionView(
                  questions: state.questions,
                  currentUid: state.currentUid,
                  isSubmittingQuestion: state.isSubmittingQuestion,
                  onSubmitQuestion: (text) => context.read<PollBloc>().add(
                    PollQuestionSubmitted(text: text),
                  ),
                  onToggleUpvote: (questionId) => context.read<PollBloc>().add(
                    PollQuestionUpvoteToggled(questionId: questionId),
                  ),
                );

                return ResponsiveLayout(
                  mobile: (context) => Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                        child: SegmentedButton<_MobileRoomTab>(
                          segments: [
                            const ButtonSegment<_MobileRoomTab>(
                              value: _MobileRoomTab.poll,
                              icon: Icon(Icons.poll_outlined),
                              label: Text('التصويت (Poll)'),
                            ),
                            ButtonSegment<_MobileRoomTab>(
                              value: _MobileRoomTab.qa,
                              icon: const Icon(Icons.forum_outlined),
                              label: Text(
                                'الأسئلة (${state.questions.length})',
                              ),
                            ),
                          ],
                          selected: {_selectedTab},
                          onSelectionChanged: (selection) {
                            setState(() => _selectedTab = selection.first);
                          },
                        ),
                      ),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          child: _selectedTab == _MobileRoomTab.poll
                              ? KeyedSubtree(
                                  key: const ValueKey('mobile_poll'),
                                  child: buildPollPane(),
                                )
                              : KeyedSubtree(
                                  key: const ValueKey('mobile_qa'),
                                  child: buildQaPane(),
                                ),
                        ),
                      ),
                    ],
                  ),
                  // Bounded Expanded panes with independent scrolling prevent RenderFlex overflow.
                  tablet: (context) => Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 5, child: buildPollPane()),
                      const VerticalDivider(width: 1),
                      Expanded(flex: 6, child: buildQaPane()),
                    ],
                  ),
                );
            }
          },
        ),
      ),
    );
  }
}
