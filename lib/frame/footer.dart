import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

Widget footer() {
  return SafeArea(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Text(
        'copyright'.tr(),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 13),
      ),
    ),
  );
}
