import 'package:flutter/material.dart';

import 'package:dayleaf/app/app_theme.dart';
import 'package:dayleaf/shared/cute_icon.dart';

/// A pill that holds one or more icon buttons.
class ButtonPill extends StatelessWidget {
  const ButtonPill({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const ShapeDecoration(
      color: AppColors.card,
      shape: StadiumBorder(),
      shadows: [
        BoxShadow(
          color: Color(0x141D2A24),
          blurRadius: 14,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    ),
  );
}

class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final CuteIcon icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: label,
    padding: EdgeInsets.zero,
    icon: AnimatedOpacity(
      duration: const Duration(milliseconds: 160),
      opacity: onPressed == null ? .3 : 1,
      child: CuteIconView(icon),
    ),
    constraints: const BoxConstraints.tightFor(width: 46, height: 46),
  );
}
