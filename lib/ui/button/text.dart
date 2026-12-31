import '../../style.dart';
import 'package:flutter/material.dart';

Widget textButtonAction(
  String text,
  Function() onPressed, {
  bool isAlert = false,
  bool selected = false,
}) {
  return FilledButton(
    onPressed: onPressed,
    style: buttonStyle().copyWith(
      backgroundColor: WidgetStateProperty.all(
        selected ? ThemeData().colorScheme.primaryContainer : null,
      ),
    ),
    child: Text(
      text,
      style: isAlert ? TextStyle(color: Colors.red.shade700) : null,
    ),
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
