import 'package:equatable/equatable.dart';

class PollQuestion extends Equatable {
  const PollQuestion({
    required this.id,
    required this.text,
    required this.authorId,
    required this.upvotes,
    required this.upvoterIds,
    required this.createdAt,
  });

  final String id;
  final String text;
  final String authorId;
  final int upvotes;
  final List<String> upvoterIds;
  final DateTime createdAt;

  bool isUpvotedBy(String uid) => upvoterIds.contains(uid);

  @override
  List<Object?> get props => [
    id,
    text,
    authorId,
    upvotes,
    upvoterIds,
    createdAt,
  ];
}
