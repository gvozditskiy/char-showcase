import 'package:characters_api/characters_api.dart';
import 'package:equatable/equatable.dart';

class CyocGenerationResult extends Equatable {
  const CyocGenerationResult({required this.generationId, required this.avatar});

  final String generationId;
  final AvatarModel avatar;

  String get avatarUrl => avatar.image ?? '';

  @override
  List<Object?> get props => [generationId, avatar];
}
