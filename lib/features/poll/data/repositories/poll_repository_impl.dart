import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/poll_question.dart';
import '../../domain/entities/poll_room.dart';
import '../../domain/repositories/poll_repository.dart';
import '../datasources/poll_remote_data_source.dart';
import '../models/poll_question_model.dart';
import '../models/poll_room_model.dart';

class PollRepositoryImpl implements PollRepository {
  PollRepositoryImpl({required this.remoteDataSource});

  final PollRemoteDataSource remoteDataSource;

  Failure _mapError(Object error) {
    if (error is FirebaseException) {
      if (error.code == 'unavailable' || error.code == 'deadline-exceeded') {
        return const NetworkFailure(
          'Unable to reach server. Check your internet connection.',
        );
      }
      return ServerFailure(error.message ?? 'Firestore error (${error.code}).');
    }
    if (error is ServerException) {
      return ServerFailure(error.message, statusCode: error.statusCode);
    }
    if (error is RealtimeException) {
      return ServerFailure(error.message);
    }
    return ServerFailure('Unexpected error: $error');
  }

  Future<Either<Failure, T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Right(await action());
    } catch (error) {
      return Left(_mapError(error));
    }
  }

  @override
  Future<Either<Failure, String>> createRoom({
    required String hostId,
    required String question,
    required List<String> optionLabels,
  }) {
    return _guard(
      () => remoteDataSource.createRoom(
        hostId: hostId,
        question: question,
        optionLabels: optionLabels,
      ),
    );
  }

  @override
  Future<Either<Failure, bool>> roomExists(String roomCode) {
    return _guard(() => remoteDataSource.roomExists(roomCode));
  }

  @override
  Stream<Either<Failure, PollRoom>> watchRoom({
    required String roomCode,
    required String uid,
  }) {
    return remoteDataSource
        .watchRoom(roomCode: roomCode, uid: uid)
        .transform(
          StreamTransformer<
            PollRoomModel,
            Either<Failure, PollRoom>
          >.fromHandlers(
            handleData: (model, sink) => sink.add(Right(model.toEntity())),
            handleError: (error, _, sink) => sink.add(Left(_mapError(error))),
          ),
        );
  }

  @override
  Stream<Either<Failure, List<PollQuestion>>> watchQuestions(String roomCode) {
    return remoteDataSource
        .watchQuestions(roomCode)
        .transform(
          StreamTransformer<
            List<PollQuestionModel>,
            Either<Failure, List<PollQuestion>>
          >.fromHandlers(
            handleData: (models, sink) => sink.add(
              Right(models.map((m) => m.toEntity()).toList(growable: false)),
            ),
            handleError: (error, _, sink) => sink.add(Left(_mapError(error))),
          ),
        );
  }

  @override
  Future<Either<Failure, void>> submitVote({
    required String roomCode,
    required String optionId,
    required String uid,
  }) {
    return _guard(
      () => remoteDataSource.submitVote(
        roomCode: roomCode,
        optionId: optionId,
        uid: uid,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> submitQuestion({
    required String roomCode,
    required String text,
    required String authorId,
  }) {
    return _guard(
      () => remoteDataSource.submitQuestion(
        roomCode: roomCode,
        text: text,
        authorId: authorId,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> toggleUpvote({
    required String roomCode,
    required String questionId,
    required String uid,
  }) {
    return _guard(
      () => remoteDataSource.toggleUpvote(
        roomCode: roomCode,
        questionId: questionId,
        uid: uid,
      ),
    );
  }

  @override
  Future<Either<Failure, void>> setRoomOpen({
    required String roomCode,
    required bool isOpen,
  }) {
    return _guard(
      () => remoteDataSource.setRoomOpen(roomCode: roomCode, isOpen: isOpen),
    );
  }
}
