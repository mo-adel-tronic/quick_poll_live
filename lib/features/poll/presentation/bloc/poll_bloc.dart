import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/poll_question.dart';
import '../../domain/entities/poll_room.dart';
import '../../domain/usecases/submit_question.dart';
import '../../domain/usecases/submit_vote.dart';
import '../../domain/usecases/toggle_question_upvote.dart';
import '../../domain/usecases/toggle_room_status.dart';
import '../../domain/usecases/watch_poll_questions.dart';
import '../../domain/usecases/watch_poll_room.dart';
import 'poll_event.dart';
import 'poll_state.dart';

/// Uses full Bloc instead of Cubit for event-driven concurrency control
/// (restartable streams + droppable writes) via bloc_concurrency.
class PollBloc extends Bloc<PollEvent, PollState> {
  PollBloc({
    required this.watchPollRoom,
    required this.watchPollQuestions,
    required this.submitVote,
    required this.submitQuestion,
    required this.toggleQuestionUpvote,
    required this.toggleRoomStatus,
  }) : super(const PollState()) {
    // restartable() cancels previous Firestore stream subscriptions on retry or room switch.
    on<PollRoomStarted>(_onRoomStarted, transformer: restartable());
    // droppable() ignores rapid double-taps while a Firestore write transaction is in flight.
    on<PollVoteSubmitted>(_onVoteSubmitted, transformer: droppable());
    on<PollQuestionUpvoteToggled>(
      _onQuestionUpvoteToggled,
      transformer: droppable(),
    );
    on<PollQuestionSubmitted>(_onQuestionSubmitted, transformer: droppable());
    on<PollStatusToggled>(_onStatusToggled, transformer: droppable());
    on<PollRetryRequested>(_onRetryRequested);
  }

  final WatchPollRoom watchPollRoom;
  final WatchPollQuestions watchPollQuestions;
  final SubmitVote submitVote;
  final SubmitQuestion submitQuestion;
  final ToggleQuestionUpvote toggleQuestionUpvote;
  final ToggleRoomStatus toggleRoomStatus;

  int _feedbackSeq = 0;

  PollActionFeedback _nextFeedback(String message, {bool isError = false}) {
    _feedbackSeq += 1;
    return PollActionFeedback(
      id: _feedbackSeq,
      message: message,
      isError: isError,
    );
  }

  Future<void> _onRoomStarted(
    PollRoomStarted event,
    Emitter<PollState> emit,
  ) async {
    final normalizedCode = event.roomCode.trim().toUpperCase();
    emit(
      state.copyWith(
        status: PollViewStatus.loading,
        roomCode: normalizedCode,
        currentUid: event.currentUid,
        clearError: true,
      ),
    );

    // emit.forEach binds both Firestore streams to the BLoC lifecycle so close()
    // or restartable() cancels them automatically with zero leaked subscriptions.
    await Future.wait([
      emit.forEach<Either<Failure, PollRoom>>(
        watchPollRoom(
          WatchPollRoomParams(roomCode: normalizedCode, uid: event.currentUid),
        ),
        onData: (result) => result.fold(
          (failure) => state.copyWith(
            status: PollViewStatus.error,
            errorMessage: failure.message,
          ),
          (room) => state.copyWith(
            status: PollViewStatus.loaded,
            room: room,
            clearError: true,
          ),
        ),
        onError: (error, _) => state.copyWith(
          status: PollViewStatus.error,
          errorMessage: 'Live poll connection error: $error',
        ),
      ),
      emit.forEach<Either<Failure, List<PollQuestion>>>(
        watchPollQuestions(WatchPollQuestionsParams(roomCode: normalizedCode)),
        onData: (result) => result.fold(
          (failure) => state.copyWith(
            actionFeedback: _nextFeedback(failure.message, isError: true),
          ),
          (questions) => state.copyWith(questions: questions),
        ),
        onError: (error, _) => state.copyWith(
          status: state.room == null ? PollViewStatus.error : state.status,
          errorMessage: state.room == null
              ? 'Live Q&A connection error: $error'
              : state.errorMessage,
          actionFeedback: _nextFeedback(
            'Live Q&A stream error: $error',
            isError: true,
          ),
        ),
      ),
    ]);
  }

  Future<void> _onVoteSubmitted(
    PollVoteSubmitted event,
    Emitter<PollState> emit,
  ) async {
    final room = state.room;
    if (room == null || state.currentUid.isEmpty) return;

    if (!room.isOpen) {
      emit(
        state.copyWith(
          actionFeedback: _nextFeedback(
            'Voting is currently closed.',
            isError: true,
          ),
        ),
      );
      return;
    }

    if (room.hasVoted) return;

    emit(state.copyWith(isSubmittingVote: true));
    final result = await submitVote(
      SubmitVoteParams(
        roomCode: state.roomCode,
        optionId: event.optionId,
        uid: state.currentUid,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          isSubmittingVote: false,
          actionFeedback: _nextFeedback(failure.message, isError: true),
        ),
      ),
      (_) => emit(state.copyWith(isSubmittingVote: false)),
    );
  }

  Future<void> _onQuestionSubmitted(
    PollQuestionSubmitted event,
    Emitter<PollState> emit,
  ) async {
    final cleaned = event.text.trim();
    if (cleaned.isEmpty || state.roomCode.isEmpty || state.currentUid.isEmpty) {
      return;
    }

    emit(state.copyWith(isSubmittingQuestion: true));
    final result = await submitQuestion(
      SubmitQuestionParams(
        roomCode: state.roomCode,
        text: cleaned,
        authorId: state.currentUid,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          isSubmittingQuestion: false,
          actionFeedback: _nextFeedback(failure.message, isError: true),
        ),
      ),
      (_) => emit(
        state.copyWith(
          isSubmittingQuestion: false,
          actionFeedback: _nextFeedback('Question posted!'),
        ),
      ),
    );
  }

  Future<void> _onQuestionUpvoteToggled(
    PollQuestionUpvoteToggled event,
    Emitter<PollState> emit,
  ) async {
    if (state.roomCode.isEmpty || state.currentUid.isEmpty) return;

    final result = await toggleQuestionUpvote(
      ToggleQuestionUpvoteParams(
        roomCode: state.roomCode,
        questionId: event.questionId,
        uid: state.currentUid,
      ),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          actionFeedback: _nextFeedback(failure.message, isError: true),
        ),
      ),
      (_) {},
    );
  }

  Future<void> _onStatusToggled(
    PollStatusToggled event,
    Emitter<PollState> emit,
  ) async {
    final room = state.room;
    if (room == null || !room.isHost(state.currentUid)) return;

    emit(state.copyWith(isTogglingStatus: true));
    final result = await toggleRoomStatus(
      ToggleRoomStatusParams(roomCode: state.roomCode, isOpen: event.isOpen),
    );
    result.fold(
      (failure) => emit(
        state.copyWith(
          isTogglingStatus: false,
          actionFeedback: _nextFeedback(failure.message, isError: true),
        ),
      ),
      (_) => emit(state.copyWith(isTogglingStatus: false)),
    );
  }

  void _onRetryRequested(PollRetryRequested event, Emitter<PollState> emit) {
    if (state.roomCode.isEmpty || state.currentUid.isEmpty) return;
    add(
      PollRoomStarted(roomCode: state.roomCode, currentUid: state.currentUid),
    );
  }
}
