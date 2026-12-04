import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../constants/cyoc_dimens.dart';

class CyocPhotoPreviewScreen extends StatelessWidget {
  const CyocPhotoPreviewScreen({required this.avatarUrl, super.key});

  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = this.avatarUrl;
    return AutomationSemantics(
      identifier: 'cyoc_creation_photo_preview_screen',
      child: Padding(
        padding: EdgeInsets.only(
          top: CyocDimens.previewPhotoTopGap,
          bottom: CharPadding.of(context).bottom,
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: CyocDimens.photoBoxWidth),
            child: AspectRatio(
              aspectRatio: CyocDimens.photoBoxWidth / CyocDimens.photoBoxHeight,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(CyocDimens.photoBoxRadius),
                child: avatarUrl == null
                    ? const SizedBox.expand()
                    : Image.asset(avatarUrl, fit: BoxFit.cover),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CyocPhotoPreviewButtons extends StatelessWidget {
  const CyocPhotoPreviewButtons({required this.onRegenerate, required this.onContinue, super.key});

  final VoidCallback onRegenerate;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Row(
      children: [
        CharIconButton(
          icon: Icons.refresh_rounded,
          size: CharIconButtonSize.medium,
          iconSide: CyocDimens.previewRegenerateIconSize,
          hasCircularBackground: true,
          hasShadow: false,
          color: context.palette.buttonSecondaryDefault,
          colorFilter: context.palette.iconOnSurfacePrimary,
          semanticsIdentifier: 'cyoc_creation_regenerate_button',
          onTap: onRegenerate,
        ),
        const SizedBox(width: CyocDimens.previewButtonGap),
        Expanded(
          child: ThemedButton(
            text: strings.continueButtonTitle,
            size: ThemedButtonSize.m,
            theme: ThemedButtonTheme.primary(context),
            semanticsIdentifier: 'cyoc_creation_preview_continue_button',
            onPressed: onContinue,
          ),
        ),
      ],
    );
  }
}
