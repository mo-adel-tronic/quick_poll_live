import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/poll_question.dart';
import '../repositories/poll_repository.dart';

class WatchPollQuestions
    extends StreamUseCase<List<PollQuestion>, WatchPollQuestionsParams> {
  WatchPollQuestions(this.repository);

  final PollRepository repository;

  @override
  Stream<Either<Failure, List<PollQuestion>>> call(
    WatchPollQuestionsParams params,
  ) {
    return repository.watchQuestions(params.roomCode);
  }
}

class WatchPollQuestionsParams extends Equatable {
  const WatchPollQuestionsParams({required this.roomCode});

  final String roomCode;

  @override
  List<Object?> get props => [roomCode];
}
