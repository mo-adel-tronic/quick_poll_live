import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/poll_room.dart';
import 'poll_option_model.dart';

class PollRoomModel extends PollRoom {
  const PollRoomModel({
    required super.code,
    required super.hostId,
    required super.question,
    required super.isOpen,
    required List<PollOptionModel> options,
    super.userVotedOptionId,
    super.createdAt,
  }) : super(options: options);

  factory PollRoomModel.fromFirestore({
    required String code,
    required Map<String, dynamic> data,
    required List<PollOptionModel> options,
    String? userVotedOptionId,
  }) {
    // Local latency-compensated snapshots emit null for serverTimestamp() before server ack.
    final createdAt =
        (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();

    return PollRoomModel(
      code: (data['code'] as String?) ?? code,
      hostId: (data['hostId'] as String?) ?? '',
      question: (data['question'] as String?) ?? '',
      isOpen: (data['isOpen'] as bool?) ?? false,
      options: options,
      userVotedOptionId: userVotedOptionId,
      createdAt: createdAt,
    );
  }

  PollRoom toEntity() {
    return PollRoom(
      code: code,
      hostId: hostId,
      question: question,
      isOpen: isOpen,
      options: options
          .map(
            (option) => option is PollOptionModel ? option.toEntity() : option,
          )
          .toList(growable: false),
      userVotedOptionId: userVotedOptionId,
      createdAt: createdAt,
    );
  }
}
