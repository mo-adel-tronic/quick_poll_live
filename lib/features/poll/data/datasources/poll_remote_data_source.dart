import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/error/exceptions.dart';
import '../models/poll_option_model.dart';
import '../models/poll_question_model.dart';
import '../models/poll_room_model.dart';

/// Isolates all Cloud Firestore queries, live snapshots, and atomic transactions in data/.
abstract class PollRemoteDataSource {
  Future<String> createRoom({
    required String hostId,
    required String question,
    required List<String> optionLabels,
  });

  Future<bool> roomExists(String roomCode);

  Stream<PollRoomModel> watchRoom({
    required String roomCode,
    required String uid,
  });

  Stream<List<PollQuestionModel>> watchQuestions(String roomCode);

  Future<void> submitVote({
    required String roomCode,
    required String optionId,
    required String uid,
  });

  Future<void> submitQuestion({
    required String roomCode,
    required String text,
    required String authorId,
  });

  Future<void> toggleUpvote({
    required String roomCode,
    required String questionId,
    required String uid,
  });

  Future<void> setRoomOpen({required String roomCode, required bool isOpen});
}

class PollRemoteDataSourceImpl implements PollRemoteDataSource {
  PollRemoteDataSourceImpl({required this.firestore, Random? random})
    : _random = random ?? Random.secure();

  final FirebaseFirestore firestore;
  final Random _random;

  static const _roomsCollection = 'rooms';
  static const _optionsSubcollection = 'options';
  static const _votesSubcollection = 'votes';
  static const _questionsSubcollection = 'questions';
  // Excludes ambiguous characters (0/O, 1/I) so projected room codes are easy to read.
  static const _codeCharset = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  DocumentReference<Map<String, dynamic>> _roomRef(String code) =>
      firestore.collection(_roomsCollection).doc(_normalizeCode(code));

  String _normalizeCode(String code) => code.trim().toUpperCase();

  String _generateCode() {
    return List.generate(
      6,
      (_) => _codeCharset[_random.nextInt(_codeCharset.length)],
    ).join();
  }

  @override
  Future<String> createRoom({
    required String hostId,
    required String question,
    required List<String> optionLabels,
  }) async {
    final cleanedQuestion = question.trim();
    final cleanedOptions = optionLabels
        .map((label) => label.trim())
        .where((label) => label.isNotEmpty)
        .toList(growable: false);

    if (cleanedQuestion.isEmpty || cleanedOptions.length < 2) {
      throw const ServerException(
        message: 'A poll requires a question and at least two options.',
      );
    }

    for (var attempt = 0; attempt < 5; attempt++) {
      final code = _generateCode();
      final roomRef = _roomRef(code);

      final created = await firestore.runTransaction<bool>((tx) async {
        final existing = await tx.get(roomRef);
        if (existing.exists) {
          return false;
        }

        tx.set(roomRef, {
          'code': code,
          'hostId': hostId,
          'question': cleanedQuestion,
          'isOpen': true,
          'createdAt': FieldValue.serverTimestamp(),
        });

        for (var i = 0; i < cleanedOptions.length; i++) {
          final optionId = 'opt_${i + 1}';
          final optionRef = roomRef
              .collection(_optionsSubcollection)
              .doc(optionId);
          tx.set(optionRef, {
            'id': optionId,
            'label': cleanedOptions[i],
            'order': i,
            'votes': 0,
          });
        }
        return true;
      });

      if (created) {
        return code;
      }
    }

    throw const ServerException(
      message: 'Could not allocate a unique room code. Please try again.',
    );
  }

  @override
  Future<bool> roomExists(String roomCode) async {
    final normalized = _normalizeCode(roomCode);
    if (normalized.isEmpty) return false;
    final snapshot = await _roomRef(normalized).get();
    return snapshot.exists;
  }

  @override
  Stream<PollRoomModel> watchRoom({
    required String roomCode,
    required String uid,
  }) {
    final code = _normalizeCode(roomCode);
    final roomRef = _roomRef(code);

    late final StreamController<PollRoomModel> controller;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? roomSub;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? optionsSub;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? voteSub;

    Map<String, dynamic>? latestRoomData;
    var latestOptions = const <PollOptionModel>[];
    String? latestVotedOptionId;
    var hasRoom = false;
    var hasOptions = false;
    var hasVote = false;

    void emitIfReady() {
      if (controller.isClosed) return;
      if (hasRoom && hasOptions && hasVote && latestRoomData != null) {
        controller.add(
          PollRoomModel.fromFirestore(
            code: code,
            data: latestRoomData!,
            options: latestOptions,
            userVotedOptionId: latestVotedOptionId,
          ),
        );
      }
    }

    void forwardError(Object error, StackTrace stackTrace) {
      if (!controller.isClosed) {
        controller.addError(error, stackTrace);
      }
    }

    controller = StreamController<PollRoomModel>(
      onListen: () {
        roomSub = roomRef.snapshots().listen((snapshot) {
          if (!snapshot.exists || snapshot.data() == null) {
            if (!controller.isClosed) {
              controller.addError(
                ServerException(message: 'Room "$code" was not found.'),
              );
            }
            return;
          }
          latestRoomData = snapshot.data();
          hasRoom = true;
          emitIfReady();
        }, onError: forwardError);

        optionsSub = roomRef
            .collection(_optionsSubcollection)
            .orderBy('order')
            .snapshots()
            .listen((snapshot) {
              latestOptions = snapshot.docs
                  .map(
                    (doc) => PollOptionModel.fromFirestore(doc.id, doc.data()),
                  )
                  .toList(growable: false);
              hasOptions = true;
              emitIfReady();
            }, onError: forwardError);

        // Emit even when voteDoc does not exist yet (userVotedOptionId stays null).
        voteSub = roomRef
            .collection(_votesSubcollection)
            .doc(uid)
            .snapshots()
            .listen((snapshot) {
              latestVotedOptionId = snapshot.exists
                  ? (snapshot.data()?['optionId'] as String?)
                  : null;
              hasVote = true;
              emitIfReady();
            }, onError: forwardError);
      },
      onCancel: () async {
        await Future.wait([
          if (roomSub != null) roomSub!.cancel(),
          if (optionsSub != null) optionsSub!.cancel(),
          if (voteSub != null) voteSub!.cancel(),
        ]);
      },
    );

    return controller.stream;
  }

  @override
  Stream<List<PollQuestionModel>> watchQuestions(String roomCode) {
    final roomRef = _roomRef(roomCode);
    // Single-field orderBy uses Firestore's automatic index; ties break by createdAt in Dart.
    return roomRef
        .collection(_questionsSubcollection)
        .orderBy('upvotes', descending: true)
        .snapshots()
        .map((snapshot) {
          final items = snapshot.docs
              .map((doc) => PollQuestionModel.fromFirestore(doc.id, doc.data()))
              .toList();
          items.sort((a, b) {
            final byVotes = b.upvotes.compareTo(a.upvotes);
            if (byVotes != 0) return byVotes;
            return a.createdAt.compareTo(b.createdAt);
          });
          return items;
        });
  }

  @override
  Future<void> submitVote({
    required String roomCode,
    required String optionId,
    required String uid,
  }) async {
    final code = _normalizeCode(roomCode);
    final roomRef = _roomRef(code);
    final optionRef = roomRef.collection(_optionsSubcollection).doc(optionId);
    final voteRef = roomRef.collection(_votesSubcollection).doc(uid);

    // Transaction + FieldValue.increment(1) prevents concurrent students from overwriting counts
    // while votes/{uid} guarantees one vote per anonymous user.
    await firestore.runTransaction<void>((tx) async {
      final roomSnap = await tx.get(roomRef);
      if (!roomSnap.exists) {
        throw ServerException(message: 'Room "$code" was not found.');
      }
      if (roomSnap.data()?['isOpen'] != true) {
        throw const ServerException(message: 'Voting is closed for this room.');
      }

      final voteSnap = await tx.get(voteRef);
      if (voteSnap.exists) {
        throw const ServerException(
          message: 'You have already voted in this poll.',
        );
      }

      final optionSnap = await tx.get(optionRef);
      if (!optionSnap.exists) {
        throw const ServerException(
          message: 'Selected option is no longer available.',
        );
      }

      tx.update(optionRef, {'votes': FieldValue.increment(1)});
      tx.set(voteRef, {
        'optionId': optionId,
        'votedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> submitQuestion({
    required String roomCode,
    required String text,
    required String authorId,
  }) async {
    final cleaned = text.trim();
    if (cleaned.isEmpty) {
      throw const ServerException(message: 'Question cannot be empty.');
    }

    final questionRef = _roomRef(roomCode)
        .collection(_questionsSubcollection)
        .doc();
    await questionRef.set({
      'id': questionRef.id,
      'text': cleaned,
      'authorId': authorId,
      'upvotes': 0,
      'upvoterIds': <String>[],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> toggleUpvote({
    required String roomCode,
    required String questionId,
    required String uid,
  }) async {
    final questionRef = _roomRef(roomCode)
        .collection(_questionsSubcollection)
        .doc(questionId);

    // Transaction + atomic increment/array ops keep upvote count and upvoterIds consistent.
    await firestore.runTransaction<void>((tx) async {
      final snapshot = await tx.get(questionRef);
      if (!snapshot.exists || snapshot.data() == null) {
        throw const ServerException(message: 'Question was not found.');
      }

      final rawUpvoters = snapshot.data()!['upvoterIds'];
      final alreadyUpvoted = rawUpvoters is List && rawUpvoters.contains(uid);

      if (alreadyUpvoted) {
        tx.update(questionRef, {
          'upvotes': FieldValue.increment(-1),
          'upvoterIds': FieldValue.arrayRemove([uid]),
        });
      } else {
        tx.update(questionRef, {
          'upvotes': FieldValue.increment(1),
          'upvoterIds': FieldValue.arrayUnion([uid]),
        });
      }
    });
  }

  @override
  Future<void> setRoomOpen({
    required String roomCode,
    required bool isOpen,
  }) async {
    await _roomRef(roomCode).update({'isOpen': isOpen});
  }
}
