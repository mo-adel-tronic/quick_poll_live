import 'package:equatable/equatable.dart';

class PollOption extends Equatable {
  const PollOption({
    required this.id,
    required this.label,
    required this.votes,
  });

  final String id;
  final String label;
  final int votes;

  @override
  List<Object?> get props => [id, label, votes];
}
