import '../../style.dart';
import 'package:flutter/material.dart';

Widget iconButtonAction(
  IconData icon,
  String tooltip,
  Function()? onPressed, {
  Color? color,
}) {
  return IconButton(
    tooltip: tooltip,
    icon: Icon(icon, color: color),
    onPressed: onPressed,
  );
}

Widget iconButtonActionOutline(
  IconData icon,
  String tooltip,
  Function()? onPressed, {
  Color? color,
}) {
  return IconButton(
    tooltip: tooltip,
    style: buttonStyle().copyWith(
      backgroundColor: WidgetStateProperty.all(color),
    ),
    icon: Icon(icon),
    onPressed: onPressed,
  );
}
