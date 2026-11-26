import 'package:equatable/equatable.dart';

sealed class PollEvent extends Equatable {
  const PollEvent();

  @override
  List<Object?> get props => [];
}

final class PollRoomStarted extends PollEvent {
  const PollRoomStarted({required this.roomCode, required this.currentUid});

  final String roomCode;
  final String currentUid;

  @override
  List<Object?> get props => [roomCode, currentUid];
}

final class PollVoteSubmitted extends PollEvent {
  const PollVoteSubmitted({required this.optionId});

  final String optionId;

  @override
  List<Object?> get props => [optionId];
}

final class PollQuestionSubmitted extends PollEvent {
  const PollQuestionSubmitted({required this.text});

  final String text;

  @override
  List<Object?> get props => [text];
}

final class PollQuestionUpvoteToggled extends PollEvent {
  const PollQuestionUpvoteToggled({required this.questionId});

  final String questionId;

  @override
  List<Object?> get props => [questionId];
}

final class PollStatusToggled extends PollEvent {
  const PollStatusToggled({required this.isOpen});

  final bool isOpen;

  @override
  List<Object?> get props => [isOpen];
}

final class PollRetryRequested extends PollEvent {
  const PollRetryRequested();
}
