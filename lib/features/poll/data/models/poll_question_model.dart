import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/poll_question.dart';

class PollQuestionModel extends PollQuestion {
  const PollQuestionModel({
    required super.id,
    required super.text,
    required super.authorId,
    required super.upvotes,
    required super.upvoterIds,
    required super.createdAt,
  });

  factory PollQuestionModel.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    final rawUpvoters = data['upvoterIds'];
    final upvoterIds = rawUpvoters is List
        ? rawUpvoters.whereType<String>().toList(growable: false)
        : const <String>[];

    // Local latency-compensated snapshots emit null for serverTimestamp() before server ack.
    final createdAt =
        (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();

    return PollQuestionModel(
      id: (data['id'] as String?) ?? id,
      text: (data['text'] as String?) ?? '',
      authorId: (data['authorId'] as String?) ?? '',
      upvotes: (data['upvotes'] as num?)?.toInt() ?? 0,
      upvoterIds: upvoterIds,
      createdAt: createdAt,
    );
  }

  PollQuestion toEntity() {
    return PollQuestion(
      id: id,
      text: text,
      authorId: authorId,
      upvotes: upvotes,
      upvoterIds: upvoterIds,
      createdAt: createdAt,
    );
  }
}
