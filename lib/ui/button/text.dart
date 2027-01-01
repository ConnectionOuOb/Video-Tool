import '../../style.dart';
import 'package:flutter/material.dart';

Widget textButtonAction(
  String text,
  Function() onPressed, {
  bool isAlert = false,
  bool selected = false,
}) {
  return Builder(
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return FilledButton(
        onPressed: onPressed,
        style: buttonStyle().copyWith(
          backgroundColor: WidgetStateProperty.all(
            selected ? scheme.primaryContainer : scheme.secondaryContainer,
          ),
          foregroundColor: WidgetStateProperty.all(
            selected ? scheme.onPrimaryContainer : scheme.onSecondaryContainer,
          ),
        ),
        child: Text(
          text,
          style: isAlert ? TextStyle(color: scheme.error) : null,
        ),
      );
    },
  );
}

Widget textIconButtonAction(
  IconData icon,
  String text,
  Function() onPressed,
) {
  return FilledButton.icon(
    icon: Icon(icon, size: 18),
    onPressed: onPressed,
    label: Text(text),
  );
}
