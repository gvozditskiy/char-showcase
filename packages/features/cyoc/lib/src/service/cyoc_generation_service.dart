import '../model/cyoc_character_choice.dart';
import '../model/cyoc_generation_result.dart';

class CyocGenerationCancelledException implements Exception {
  const CyocGenerationCancelledException();
}

abstract interface class CyocGenerationService {
  Future<CyocGenerationResult> generate(CyocCharacterChoice choice);

  Future<CyocGenerationResult> regenerate(String generationId);

  Future<void> cancel();
}
