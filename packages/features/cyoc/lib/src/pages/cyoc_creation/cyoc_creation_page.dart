import 'package:characters_api/characters_api.dart';
import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../l10n/l10n.dart';
import '../../bloc/cyoc_creation/cyoc_creation_cubit.dart';
import '../../bloc/cyoc_creation/cyoc_creation_step.dart';
import '../../model/builder_attributes.dart';
import '../../model/cyoc_character_choice.dart';
import '../../model/cyoc_photo_style.dart';
import '../../model/cyoc_relationship_type.dart';
import '../../widgets/cyoc_continue_footer.dart';
import '../../widgets/cyoc_flow_host.dart';
import 'screens/cyoc_gender_style_age_screen.dart';
import 'screens/cyoc_generation_screen.dart';
import 'screens/cyoc_hair_eye_screen.dart';
import 'screens/cyoc_name_relationship_screen.dart';
import 'screens/cyoc_personality_screen.dart';
import 'screens/cyoc_photo_preview_screen.dart';
import 'screens/cyoc_your_choice_screen.dart';
import 'widgets/cyoc_attribute_carousel_screen.dart';
import 'widgets/cyoc_attribute_labels.dart';
import 'widgets/cyoc_generate_button.dart';

class CyocCreationPage extends StatelessWidget {
  const CyocCreationPage({required this.cubit, super.key});

  final CyocCreationCubit cubit;

  @override
  Widget build(BuildContext context) {
    return BlocListener<CyocCreationCubit, CyocCreationState>(
      bloc: cubit,
      listenWhen: (previous, current) => previous.toast != current.toast,
      listener: _handleToast,
      child: BlocBuilder<CyocCreationCubit, CyocCreationState>(
        bloc: cubit,
        builder: (context, state) => CyocFlowHost(
          state: state.flow,
          title: context.l10n.cyocCreationToolbarTitle,
          onExit: cubit.onExitRequested,
          onBack: cubit.back,
          bodyFactory: (context, step) => _CyocCreationBody(
            step: step as CyocCreationStep,
            choice: state.choice,
            relationship: state.relationship,
            avatarUrl: state.result?.avatarUrl,
            assetUrl: cubit.assetUrl,
            ethnicityImageUrl: cubit.ethnicityImageUrl,
            bodyTypeImageUrl: cubit.bodyTypeImageUrl,
            onGenderChanged: cubit.updateGender,
            onStyleChanged: cubit.updateStyle,
            onAgeChanged: cubit.updateAge,
            onEthnicityChanged: cubit.updateEthnicity,
            onBodyTypeChanged: cubit.updateBodyType,
            onHairStyleChanged: cubit.updateHairStyle,
            onFacialHairChanged: cubit.updateFacialHair,
            onHairColorChanged: cubit.updateHairColor,
            onEyeColorChanged: cubit.updateEyeColor,
            onPersonalityChanged: cubit.updatePersonality,
            onNameChanged: cubit.updateName,
            onSuggestName: cubit.suggestName,
            onRelationshipSelected: cubit.updateRelationship,
          ),
          footerFactory: (context, step) => step == CyocCreationStep.generation
              ? null
              : _CyocCreationFooter(
                  step: step as CyocCreationStep,
                  canCreate: state.canCreateCharacter,
                  processing: state.processing,
                  onContinue: cubit.next,
                  onGenerate: cubit.generate,
                  onRegenerate: cubit.regenerate,
                  onContinueFromResult: cubit.continueFromResult,
                  onCreate: cubit.createCharacter,
                ),
        ),
      ),
    );
  }

  void _handleToast(BuildContext context, CyocCreationState state) {
    final text = switch (state.toast) {
      CyocCreationToast.none => null,
      CyocCreationToast.generationFailed => context.l10n.cyocCreationGenerationFailedToast,
      CyocCreationToast.creationFailed => context.l10n.cyocCreationCreateFailedToast,
    };
    if (text == null) {
      return;
    }
    context.showToast(text);
    cubit.onToastShown();
  }
}

class _CyocCreationFooter extends StatelessWidget implements PreferredSizeWidget {
  const _CyocCreationFooter({
    required this.step,
    required this.canCreate,
    required this.processing,
    required this.onContinue,
    required this.onGenerate,
    required this.onRegenerate,
    required this.onContinueFromResult,
    required this.onCreate,
  });

  final CyocCreationStep step;
  final bool canCreate;
  final bool processing;
  final VoidCallback onContinue;
  final VoidCallback onGenerate;
  final VoidCallback onRegenerate;
  final VoidCallback onContinueFromResult;
  final VoidCallback onCreate;

  @override
  Size get preferredSize => Size.fromHeight(ThemedButtonSize.m.height);

  @override
  Widget build(BuildContext context) {
    return switch (step) {
      CyocCreationStep.yourChoice => CyocGenerateFooterButton(onGenerate: onGenerate),
      CyocCreationStep.genderStyleAge ||
      CyocCreationStep.ethnicity ||
      CyocCreationStep.bodyType ||
      CyocCreationStep.hairEye ||
      CyocCreationStep.personality => CyocContinueFooter(
        onContinue: onContinue,
        semanticsIdentifier: step.continueSemanticsIdentifier,
      ),
      CyocCreationStep.generation => const SizedBox.shrink(),
      CyocCreationStep.photoPreview => CyocPhotoPreviewButtons(
        onRegenerate: onRegenerate,
        onContinue: onContinueFromResult,
      ),
      CyocCreationStep.nameRelationship => CyocNameRelationshipFooter(
        canCreate: canCreate,
        processing: processing,
        onCreate: onCreate,
      ),
    };
  }
}

class _CyocCreationBody extends StatelessWidget {
  const _CyocCreationBody({
    required this.step,
    required this.choice,
    required this.relationship,
    required this.avatarUrl,
    required this.assetUrl,
    required this.ethnicityImageUrl,
    required this.bodyTypeImageUrl,
    required this.onGenderChanged,
    required this.onStyleChanged,
    required this.onAgeChanged,
    required this.onEthnicityChanged,
    required this.onBodyTypeChanged,
    required this.onHairStyleChanged,
    required this.onFacialHairChanged,
    required this.onHairColorChanged,
    required this.onEyeColorChanged,
    required this.onPersonalityChanged,
    required this.onNameChanged,
    required this.onSuggestName,
    required this.onRelationshipSelected,
  });

  final CyocCreationStep step;
  final CyocCharacterChoice choice;
  final CyocRelationshipType? relationship;
  final String? avatarUrl;
  final String Function(String key) assetUrl;
  final String Function(CyocEthnicity ethnicity) ethnicityImageUrl;
  final String Function(CyocBodyType bodyType) bodyTypeImageUrl;
  final ValueChanged<CharacterGender> onGenderChanged;
  final ValueChanged<CyocPhotoStyle> onStyleChanged;
  final ValueChanged<int> onAgeChanged;
  final ValueChanged<CyocEthnicity> onEthnicityChanged;
  final ValueChanged<CyocBodyType> onBodyTypeChanged;
  final ValueChanged<CyocHairStyle> onHairStyleChanged;
  final ValueChanged<CyocFacialHair> onFacialHairChanged;
  final ValueChanged<CyocHairColor> onHairColorChanged;
  final ValueChanged<CyocEyeColor> onEyeColorChanged;
  final ValueChanged<CyocPersonality> onPersonalityChanged;
  final ValueChanged<String> onNameChanged;
  final VoidCallback onSuggestName;
  final ValueChanged<CyocRelationshipType> onRelationshipSelected;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return switch (step) {
      CyocCreationStep.genderStyleAge => CyocGenderStyleAgeScreen(
        choice: choice,
        assetUrl: assetUrl,
        onGenderChanged: onGenderChanged,
        onStyleChanged: onStyleChanged,
        onAgeChanged: onAgeChanged,
      ),
      CyocCreationStep.ethnicity => CyocAttributeCarouselScreen<CyocEthnicity>(
        title: strings.cyocCreationEthnicityTitle,
        options: CyocEthnicity.valuesFor(choice.gender),
        selected: choice.ethnicity,
        onChanged: onEthnicityChanged,
        titleOf: (value) => value.label(strings),
        imageUrlOf: ethnicityImageUrl,
        idOf: (value) => value.assetSlug,
        semanticsPrefix: 'cyoc_creation_ethnicity',
      ),
      CyocCreationStep.bodyType => CyocAttributeCarouselScreen<CyocBodyType>(
        title: strings.cyocCreationBodyTypeTitle,
        options: CyocBodyType.valuesFor(choice.gender),
        selected: choice.bodyType,
        onChanged: onBodyTypeChanged,
        titleOf: (value) => value.label(strings),
        imageUrlOf: bodyTypeImageUrl,
        idOf: (value) => value.assetSlug,
        semanticsPrefix: 'cyoc_creation_body_type',
      ),
      CyocCreationStep.hairEye => CyocHairEyeScreen(
        choice: choice,
        assetUrl: assetUrl,
        onHairStyleChanged: onHairStyleChanged,
        onFacialHairChanged: onFacialHairChanged,
        onHairColorChanged: onHairColorChanged,
        onEyeColorChanged: onEyeColorChanged,
      ),
      CyocCreationStep.personality => CyocPersonalityScreen(
        choice: choice,
        assetUrl: assetUrl,
        onChanged: onPersonalityChanged,
      ),
      CyocCreationStep.yourChoice => CyocYourChoiceScreen(choice: choice, assetUrl: assetUrl),
      CyocCreationStep.generation => const CyocGenerationScreen(),
      CyocCreationStep.photoPreview => CyocPhotoPreviewScreen(avatarUrl: avatarUrl),
      CyocCreationStep.nameRelationship => CyocNameRelationshipScreen(
        name: choice.name,
        avatarUrl: avatarUrl,
        relationship: relationship,
        onNameChanged: onNameChanged,
        onSuggestName: onSuggestName,
        onRelationshipSelected: onRelationshipSelected,
      ),
    };
  }
}
