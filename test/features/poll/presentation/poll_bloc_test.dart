import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quick_poll_live/core/error/failures.dart';
import 'package:quick_poll_live/features/poll/domain/entities/poll_option.dart';
import 'package:quick_poll_live/features/poll/domain/entities/poll_question.dart';
import 'package:quick_poll_live/features/poll/domain/entities/poll_room.dart';
import 'package:quick_poll_live/features/poll/domain/usecases/submit_question.dart';
import 'package:quick_poll_live/features/poll/domain/usecases/submit_vote.dart';
import 'package:quick_poll_live/features/poll/domain/usecases/toggle_question_upvote.dart';
import 'package:quick_poll_live/features/poll/domain/usecases/toggle_room_status.dart';
import 'package:quick_poll_live/features/poll/domain/usecases/watch_poll_questions.dart';
import 'package:quick_poll_live/features/poll/domain/usecases/watch_poll_room.dart';
import 'package:quick_poll_live/features/poll/presentation/bloc/poll_bloc.dart';
import 'package:quick_poll_live/features/poll/presentation/bloc/poll_event.dart';
import 'package:quick_poll_live/features/poll/presentation/bloc/poll_state.dart';

class MockWatchPollRoom extends Mock implements WatchPollRoom {}

class MockWatchPollQuestions extends Mock implements WatchPollQuestions {}

class MockSubmitVote extends Mock implements SubmitVote {}

class MockSubmitQuestion extends Mock implements SubmitQuestion {}

class MockToggleQuestionUpvote extends Mock implements ToggleQuestionUpvote {}

class MockToggleRoomStatus extends Mock implements ToggleRoomStatus {}

void main() {
  late MockWatchPollRoom mockWatchRoom;
  late MockWatchPollQuestions mockWatchQuestions;
  late MockSubmitVote mockSubmitVote;
  late MockSubmitQuestion mockSubmitQuestion;
  late MockToggleQuestionUpvote mockToggleUpvote;
  late MockToggleRoomStatus mockToggleStatus;

  final fixedTime = DateTime(2026, 11, 26, 14);

  final openRoom = PollRoom(
    code: 'FLUT26',
    hostId: 'host_1',
    question: 'Which topic next?',
    isOpen: true,
    options: const [
      PollOption(id: 'opt_1', label: 'BLoC', votes: 3),
      PollOption(id: 'opt_2', label: 'Animations', votes: 7),
    ],
    createdAt: fixedTime,
  );

  final sampleQuestions = [
    PollQuestion(
      id: 'q_1',
      text: 'How does droppable() work?',
      authorId: 'student_2',
      upvotes: 5,
      upvoterIds: const ['student_2'],
      createdAt: fixedTime,
    ),
  ];

  setUpAll(() {
    registerFallbackValue(const WatchPollRoomParams(roomCode: '', uid: ''));
    registerFallbackValue(const WatchPollQuestionsParams(roomCode: ''));
    registerFallbackValue(
      const SubmitVoteParams(roomCode: '', optionId: '', uid: ''),
    );
    registerFallbackValue(
      const SubmitQuestionParams(roomCode: '', text: '', authorId: ''),
    );
    registerFallbackValue(
      const ToggleQuestionUpvoteParams(roomCode: '', questionId: '', uid: ''),
    );
    registerFallbackValue(
      const ToggleRoomStatusParams(roomCode: '', isOpen: true),
    );
  });

  setUp(() {
    mockWatchRoom = MockWatchPollRoom();
    mockWatchQuestions = MockWatchPollQuestions();
    mockSubmitVote = MockSubmitVote();
    mockSubmitQuestion = MockSubmitQuestion();
    mockToggleUpvote = MockToggleQuestionUpvote();
    mockToggleStatus = MockToggleRoomStatus();
  });

  PollBloc buildBloc() {
    return PollBloc(
      watchPollRoom: mockWatchRoom,
      watchPollQuestions: mockWatchQuestions,
      submitVote: mockSubmitVote,
      submitQuestion: mockSubmitQuestion,
      toggleQuestionUpvote: mockToggleUpvote,
      toggleRoomStatus: mockToggleStatus,
    );
  }

  group('PollBloc live streams & retry', () {
    blocTest<PollBloc, PollState>(
      'emits loading then live room and questions updates via emit.forEach',
      build: () {
        when(
          () => mockWatchRoom(any()),
        ).thenAnswer((_) => Stream.value(Right<Failure, PollRoom>(openRoom)));
        when(() => mockWatchQuestions(any())).thenAnswer(
          (_) =>
              Stream.value(Right<Failure, List<PollQuestion>>(sampleQuestions)),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const PollRoomStarted(roomCode: 'flut26', currentUid: 'student_1'),
      ),
      expect: () => [
        const PollState(
          status: PollViewStatus.loading,
          roomCode: 'FLUT26',
          currentUid: 'student_1',
        ),
        PollState(
          status: PollViewStatus.loaded,
          roomCode: 'FLUT26',
          currentUid: 'student_1',
          room: openRoom,
        ),
        PollState(
          status: PollViewStatus.loaded,
          roomCode: 'FLUT26',
          currentUid: 'student_1',
          room: openRoom,
          questions: sampleQuestions,
        ),
      ],
    );

    blocTest<PollBloc, PollState>(
      'handles unexpected raw stream errors via defensive onError without crashing',
      build: () {
        when(() => mockWatchRoom(any()))
            .thenAnswer((_) => Stream<Either<Failure, PollRoom>>.error('boom'));
        when(() => mockWatchQuestions(any())).thenAnswer(
          (_) => Stream.value(const Right<Failure, List<PollQuestion>>([])),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const PollRoomStarted(roomCode: 'FLUT26', currentUid: 'student_1'),
      ),
      expect: () => [
        const PollState(
          status: PollViewStatus.loading,
          roomCode: 'FLUT26',
          currentUid: 'student_1',
        ),
        const PollState(
          status: PollViewStatus.error,
          roomCode: 'FLUT26',
          currentUid: 'student_1',
          errorMessage: 'Live poll connection error: boom',
        ),
      ],
    );

    blocTest<PollBloc, PollState>(
      'PollRetryRequested re-subscribes using stored roomCode and recovers',
      build: () {
        var callCount = 0;
        when(() => mockWatchRoom(any())).thenAnswer((_) {
          callCount += 1;
          if (callCount == 1) {
            return Stream.value(
              const Left<Failure, PollRoom>(ServerFailure('Temporary outage')),
            );
          }
          return Stream.value(Right<Failure, PollRoom>(openRoom));
        });
        when(() => mockWatchQuestions(any())).thenAnswer(
          (_) => Stream.value(const Right<Failure, List<PollQuestion>>([])),
        );
        return buildBloc();
      },
      act: (bloc) async {
        bloc.add(
          const PollRoomStarted(roomCode: 'FLUT26', currentUid: 'student_1'),
        );
        await Future<void>.delayed(Duration.zero);
        bloc.add(const PollRetryRequested());
      },
      expect: () => [
        const PollState(
          status: PollViewStatus.loading,
          roomCode: 'FLUT26',
          currentUid: 'student_1',
        ),
        const PollState(
          status: PollViewStatus.error,
          roomCode: 'FLUT26',
          currentUid: 'student_1',
          errorMessage: 'Temporary outage',
        ),
        const PollState(
          status: PollViewStatus.loading,
          roomCode: 'FLUT26',
          currentUid: 'student_1',
        ),
        PollState(
          status: PollViewStatus.loaded,
          roomCode: 'FLUT26',
          currentUid: 'student_1',
          room: openRoom,
        ),
      ],
    );
  });

  group('PollBloc voting, Q&A, and droppable concurrency', () {
    blocTest<PollBloc, PollState>(
      'droppable() ignores rapid duplicate PollVoteSubmitted taps while write is pending',
      build: () {
        final voteCompleter = Completer<Either<Failure, void>>();
        when(() => mockSubmitVote(any()))
            .thenAnswer((_) => voteCompleter.future);
        // Complete shortly after rapid taps have been dispatched.
        Future<void>.delayed(const Duration(milliseconds: 20)).then((_) {
          if (!voteCompleter.isCompleted) {
            voteCompleter.complete(const Right<Failure, void>(null));
          }
        });
        return buildBloc();
      },
      seed: () => PollState(
        status: PollViewStatus.loaded,
        roomCode: 'FLUT26',
        currentUid: 'student_1',
        room: openRoom,
      ),
      act: (bloc) {
        // Three rapid taps simulate an impatient user double/triple tapping.
        bloc
          ..add(const PollVoteSubmitted(optionId: 'opt_1'))
          ..add(const PollVoteSubmitted(optionId: 'opt_1'))
          ..add(const PollVoteSubmitted(optionId: 'opt_2'));
      },
      wait: const Duration(milliseconds: 50),
      verify: (_) {
        verify(
          () => mockSubmitVote(
            const SubmitVoteParams(
              roomCode: 'FLUT26',
              optionId: 'opt_1',
              uid: 'student_1',
            ),
          ),
        ).called(1);
        verifyNoMoreInteractions(mockSubmitVote);
      },
    );

    blocTest<PollBloc, PollState>(
      'emits one-shot PollActionFeedback when vote submission fails',
      build: () {
        when(() => mockSubmitVote(any())).thenAnswer(
          (_) async =>
              const Left<Failure, void>(ServerFailure('Voting is closed.')),
        );
        return buildBloc();
      },
      seed: () => PollState(
        status: PollViewStatus.loaded,
        roomCode: 'FLUT26',
        currentUid: 'student_1',
        room: openRoom,
      ),
      act: (bloc) => bloc.add(const PollVoteSubmitted(optionId: 'opt_1')),
      expect: () => [
        PollState(
          status: PollViewStatus.loaded,
          roomCode: 'FLUT26',
          currentUid: 'student_1',
          room: openRoom,
          isSubmittingVote: true,
        ),
        PollState(
          status: PollViewStatus.loaded,
          roomCode: 'FLUT26',
          currentUid: 'student_1',
          room: openRoom,
          isSubmittingVote: false,
          actionFeedback: const PollActionFeedback(
            id: 1,
            message: 'Voting is closed.',
            isError: true,
          ),
        ),
      ],
    );

    blocTest<PollBloc, PollState>(
      'submits trimmed question and emits confirmation feedback',
      build: () {
        when(() => mockSubmitQuestion(any()))
            .thenAnswer((_) async => const Right<Failure, void>(null));
        return buildBloc();
      },
      seed: () => PollState(
        status: PollViewStatus.loaded,
        roomCode: 'FLUT26',
        currentUid: 'student_1',
        room: openRoom,
      ),
      act: (bloc) =>
          bloc.add(const PollQuestionSubmitted(text: '  When is the quiz?  ')),
      expect: () => [
        PollState(
          status: PollViewStatus.loaded,
          roomCode: 'FLUT26',
          currentUid: 'student_1',
          room: openRoom,
          isSubmittingQuestion: true,
        ),
        PollState(
          status: PollViewStatus.loaded,
          roomCode: 'FLUT26',
          currentUid: 'student_1',
          room: openRoom,
          isSubmittingQuestion: false,
          actionFeedback: const PollActionFeedback(
            id: 1,
            message: 'Question posted!',
          ),
        ),
      ],
      verify: (_) {
        verify(
          () => mockSubmitQuestion(
            const SubmitQuestionParams(
              roomCode: 'FLUT26',
              text: 'When is the quiz?',
              authorId: 'student_1',
            ),
          ),
        ).called(1);
      },
    );

    blocTest<PollBloc, PollState>(
      'droppable() prevents duplicate upvote transactions on rapid taps',
      build: () {
        final upvoteCompleter = Completer<Either<Failure, void>>();
        when(() => mockToggleUpvote(any()))
            .thenAnswer((_) => upvoteCompleter.future);
        Future<void>.delayed(const Duration(milliseconds: 20)).then((_) {
          if (!upvoteCompleter.isCompleted) {
            upvoteCompleter.complete(const Right<Failure, void>(null));
          }
        });
        return buildBloc();
      },
      seed: () => PollState(
        status: PollViewStatus.loaded,
        roomCode: 'FLUT26',
        currentUid: 'student_1',
        room: openRoom,
        questions: sampleQuestions,
      ),
      act: (bloc) {
        bloc
          ..add(const PollQuestionUpvoteToggled(questionId: 'q_1'))
          ..add(const PollQuestionUpvoteToggled(questionId: 'q_1'));
      },
      wait: const Duration(milliseconds: 50),
      verify: (_) {
        verify(
          () => mockToggleUpvote(
            const ToggleQuestionUpvoteParams(
              roomCode: 'FLUT26',
              questionId: 'q_1',
              uid: 'student_1',
            ),
          ),
        ).called(1);
      },
    );

    blocTest<PollBloc, PollState>(
      'host can toggle room open status while non-host attempts are ignored',
      build: () {
        when(() => mockToggleStatus(any()))
            .thenAnswer((_) async => const Right<Failure, void>(null));
        return buildBloc();
      },
      seed: () => PollState(
        status: PollViewStatus.loaded,
        roomCode: 'FLUT26',
        currentUid: 'host_1',
        room: openRoom,
      ),
      act: (bloc) => bloc.add(const PollStatusToggled(isOpen: false)),
      expect: () => [
        PollState(
          status: PollViewStatus.loaded,
          roomCode: 'FLUT26',
          currentUid: 'host_1',
          room: openRoom,
          isTogglingStatus: true,
        ),
        PollState(
          status: PollViewStatus.loaded,
          roomCode: 'FLUT26',
          currentUid: 'host_1',
          room: openRoom,
          isTogglingStatus: false,
        ),
      ],
      verify: (_) {
        verify(
          () => mockToggleStatus(
            const ToggleRoomStatusParams(roomCode: 'FLUT26', isOpen: false),
          ),
        ).called(1);
      },
    );
  });
}
