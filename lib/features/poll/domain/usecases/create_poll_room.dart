import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/poll_repository.dart';

class CreatePollRoom extends UseCase<String, CreatePollRoomParams> {
  CreatePollRoom(this.repository);

  final PollRepository repository;

  @override
  Future<Either<Failure, String>> call(CreatePollRoomParams params) {
    return repository.createRoom(
      hostId: params.hostId,
      question: params.question,
      optionLabels: params.optionLabels,
    );
  }
}

class CreatePollRoomParams extends Equatable {
  const CreatePollRoomParams({
    required this.hostId,
    required this.question,
    required this.optionLabels,
  });

  final String hostId;
  final String question;
  final List<String> optionLabels;

  @override
  List<Object?> get props => [hostId, question, optionLabels];
}
