import 'package:equatable/equatable.dart';

class VocabEntry extends Equatable {
  const VocabEntry({
    required this.english,
    required this.meaningKo,
  });

  final String english;
  final String meaningKo;

  @override
  List<Object?> get props => [english, meaningKo];
}
