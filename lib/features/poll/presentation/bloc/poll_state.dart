import 'package:equatable/equatable.dart';

import '../../domain/entities/poll_question.dart';
import '../../domain/entities/poll_room.dart';

enum PollViewStatus { initial, loading, loaded, error }

/// Carries a monotonic id so BlocListener's listenWhen fires SnackBars strictly once
/// and never re-triggers when subsequent live Firestore snapshots arrive.
class PollActionFeedback extends Equatable {
  const PollActionFeedback({
    required this.id,
    required this.message,
    this.isError = false,
  });

  final int id;
  final String message;
  final bool isError;

  @override
  List<Object?> get props => [id, message, isError];
}

class PollState extends Equatable {
  const PollState({
    this.status = PollViewStatus.initial,
    this.roomCode = '',
    this.currentUid = '',
    this.room,
    this.questions = const [],
    this.isSubmittingVote = false,
    this.isSubmittingQuestion = false,
    this.isTogglingStatus = false,
    this.errorMessage,
    this.actionFeedback,
  });

  final PollViewStatus status;
  final String roomCode;
  final String currentUid;
  final PollRoom? room;
  final List<PollQuestion> questions;
  final bool isSubmittingVote;
  final bool isSubmittingQuestion;
  final bool isTogglingStatus;
  final String? errorMessage;
  final PollActionFeedback? actionFeedback;

  PollState copyWith({
    PollViewStatus? status,
    String? roomCode,
    String? currentUid,
    PollRoom? room,
    List<PollQuestion>? questions,
    bool? isSubmittingVote,
    bool? isSubmittingQuestion,
    bool? isTogglingStatus,
    String? errorMessage,
    bool clearError = false,
    PollActionFeedback? actionFeedback,
    bool clearFeedback = false,
  }) {
    return PollState(
      status: status ?? this.status,
      roomCode: roomCode ?? this.roomCode,
      currentUid: currentUid ?? this.currentUid,
      room: room ?? this.room,
      questions: questions ?? this.questions,
      isSubmittingVote: isSubmittingVote ?? this.isSubmittingVote,
      isSubmittingQuestion: isSubmittingQuestion ?? this.isSubmittingQuestion,
      isTogglingStatus: isTogglingStatus ?? this.isTogglingStatus,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionFeedback: clearFeedback
          ? null
          : (actionFeedback ?? this.actionFeedback),
    );
  }

  @override
  List<Object?> get props => [
    status,
    roomCode,
    currentUid,
    room,
    questions,
    isSubmittingVote,
    isSubmittingQuestion,
    isTogglingStatus,
    errorMessage,
    actionFeedback,
  ];
}
