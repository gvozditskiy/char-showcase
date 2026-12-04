import 'package:characters_api/characters_api.dart';
import 'package:core/core.dart';

import '../model/cyoc_character_choice.dart';
import '../model/cyoc_generation_result.dart';

class CreateCharacterFromGenerationUseCase {
  CreateCharacterFromGenerationUseCase(this._repository);

  final CharacterRepository _repository;

  Future<Result<String, CharacterError>> call({
    required CyocCharacterChoice choice,
    required CyocGenerationResult result,
  }) {
    final name = choice.name.trim();
    return _repository.createCharacterFromGeneration(
      CharacterModel(
        id: result.generationId,
        name: name,
        fullName: name,
        age: choice.age,
        gender: [choice.gender],
        cyoc: true,
        avatar: result.avatar,
        photos: const [],
        publicBio: '',
      ),
    );
  }
}
