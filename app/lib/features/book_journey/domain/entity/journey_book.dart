import 'package:equatable/equatable.dart';

/// 여정 맵에 올릴 성경 책 한 권.
class JourneyBook extends Equatable {
  const JourneyBook({
    required this.id,
    required this.englishName,
    required this.koreanName,
  });

  final String id;
  final String englishName;
  final String koreanName;

  @override
  List<Object?> get props => [id, englishName, koreanName];
}
