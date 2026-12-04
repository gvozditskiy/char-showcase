import 'package:common_ui/common_ui.dart';
import 'package:flutter/material.dart';

class FeedPromoBenefit extends StatelessWidget {
  const FeedPromoBenefit({required this.icon, required this.title, super.key});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final foreground = context.palette.textOnSurfaceFixedWhite;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.appStyle.spacing.space10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: context.appStyle.spacing.space6, color: foreground),
          SizedBox(width: context.appStyle.spacing.space5),
          Expanded(
            child: Text(title, style: context.appStyle.text.subtitle2.copyWith(color: foreground)),
          ),
        ],
      ),
    );
  }
}
