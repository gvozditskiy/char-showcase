import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../constants/cyoc_dimens.dart';
import '../../../model/cyoc_relationship_type.dart';
import '../widgets/cyoc_attribute_selectors.dart';
import '../widgets/cyoc_creation_step_layout.dart';
import '../widgets/cyoc_section_header.dart';
import '../widgets/cyoc_suggest_button.dart';
import '../widgets/cyoc_synced_text_controller.dart';

class CyocNameRelationshipScreen extends StatefulWidget {
  const CyocNameRelationshipScreen({
    required this.name,
    required this.avatarUrl,
    required this.relationship,
    required this.onNameChanged,
    required this.onSuggestName,
    required this.onRelationshipSelected,
    super.key,
  });

  final String name;
  final String? avatarUrl;
  final CyocRelationshipType? relationship;
  final ValueChanged<String> onNameChanged;
  final VoidCallback onSuggestName;
  final ValueChanged<CyocRelationshipType> onRelationshipSelected;

  @override
  State<CyocNameRelationshipScreen> createState() => _CyocNameRelationshipScreenState();
}

class _CyocNameRelationshipScreenState extends State<CyocNameRelationshipScreen> {
  late final CyocSyncedTextController _controller = CyocSyncedTextController(
    initialText: widget.name,
  )..addListener(() => widget.onNameChanged(_controller.text));
  final _focusNode = FocusNode();

  @override
  void didUpdateWidget(CyocNameRelationshipScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.name != _controller.text) {
      _controller.syncFrom(widget.name);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final style = context.appStyle;
    return AutomationSemantics(
      identifier: 'cyoc_creation_name_relationship_screen',
      child: CyocCreationStepLayout(
        contentPadding: EdgeInsets.only(top: context.appStyle.spacing.space5),
        children: [
          if (widget.avatarUrl != null) ...[
            Center(
              child: ClipOval(
                child: Image.asset(
                  widget.avatarUrl!,
                  width: CyocDimens.nameAvatarSize,
                  height: CyocDimens.nameAvatarSize,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: CyocDimens.nameAvatarBottomGap),
          ],
          CyocSectionHeader(
            title: strings.cyocCreationNameSectionTitle,
            trailing: CyocSuggestButton(
              onClick: widget.onSuggestName,
              semanticsIdentifier: 'cyoc_creation_name_suggest_button',
            ),
          ),
          SizedBox(height: style.spacing.space1),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: style.spacing.space5),
            child: SizedBox(
              height: CyocDimens.nameInputHeight,
              child: SurveyFreeInput(
                focusNode: _focusNode,
                textEditingController: _controller,
                placeholder: strings.cyocCreationNameHint,
                semanticsIdentifier: 'cyoc_creation_name_input',
                autofocus: false,
                expands: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: style.spacing.space5,
                  vertical: style.spacing.space3,
                ),
                borderRadius: BorderRadius.circular(CyocDimens.nameInputRadius),
              ),
            ),
          ),
          SizedBox(height: style.spacing.space4),
          CyocSectionHeader(title: strings.cyocCreationStartAsTitle),
          SizedBox(height: style.spacing.space1),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: style.spacing.space5),
            child: CyocRelationshipSelector(
              selected: widget.relationship,
              onSelected: widget.onRelationshipSelected,
            ),
          ),
        ],
      ),
    );
  }
}

class CyocNameRelationshipFooter extends StatelessWidget implements PreferredSizeWidget {
  const CyocNameRelationshipFooter({
    required this.canCreate,
    required this.processing,
    required this.onCreate,
    super.key,
  });

  final bool canCreate;
  final bool processing;
  final VoidCallback onCreate;

  @override
  Size get preferredSize => Size.fromHeight(ThemedButtonSize.m.height);

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return ThemedButton(
      text: strings.continueButtonTitle,
      size: ThemedButtonSize.m,
      theme: ThemedButtonTheme.primary(context, enabled: canCreate),
      semanticsIdentifier: 'cyoc_creation_create_character_button',
      enabled: canCreate,
      isLoading: processing,
      onPressed: onCreate,
    );
  }
}
