import 'package:flutter/material.dart';

BorderRadius radius15 = BorderRadius.circular(8);

ButtonStyle buttonStyle() {
  return FilledButton.styleFrom(
    minimumSize: const Size(48, 48),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );
}
