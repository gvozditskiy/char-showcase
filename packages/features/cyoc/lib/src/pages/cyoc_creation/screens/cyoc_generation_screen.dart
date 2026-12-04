import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

import '../../../constants/cyoc_dimens.dart';
import '../widgets/cyoc_loading_progress_footer.dart';

class CyocGenerationScreen extends StatelessWidget {
  const CyocGenerationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final style = context.appStyle;
    final palette = context.palette;

    return AutomationSemantics(
      identifier: 'cyoc_creation_generation_screen',
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: CyocDimens.photoBoxWidth),
                child: AspectRatio(
                  aspectRatio: CyocDimens.photoBoxWidth / CyocDimens.photoBoxHeight,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(CyocDimens.photoBoxRadius),
                    child: ColoredBox(
                      color: palette.surfaceExtraLight,
                      child: const Center(
                        child: CharLoader(
                          dimension: CyocDimens.generationLoaderSize,
                          dark: true,
                          fixedColor: false,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              left: style.spacing.space5,
              right: style.spacing.space5,
              bottom: CharPadding.of(context).bottom,
            ),
            child: Column(
              children: [
                const SizedBox(height: CyocDimens.generationPhotoToTextGap),
                CyocLoadingProgressFooter(
                  titleColor: palette.textOnSurfacePrimary,
                  subtitleColor: palette.textOnSurfaceSecondary,
                  titleBoxHeight: CyocDimens.generationTitleBlockHeight,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
