import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/poll_room.dart';
import '../repositories/poll_repository.dart';

class WatchPollRoom extends StreamUseCase<PollRoom, WatchPollRoomParams> {
  WatchPollRoom(this.repository);

  final PollRepository repository;

  @override
  Stream<Either<Failure, PollRoom>> call(WatchPollRoomParams params) {
    return repository.watchRoom(roomCode: params.roomCode, uid: params.uid);
  }
}

class WatchPollRoomParams extends Equatable {
  const WatchPollRoomParams({required this.roomCode, required this.uid});

  final String roomCode;
  final String uid;

  @override
  List<Object?> get props => [roomCode, uid];
}
