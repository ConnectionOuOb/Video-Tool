import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

Widget footer() {
  return SafeArea(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      child: Builder(
        builder: (context) {
          return Text(
            'copyright'.tr(),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          );
        },
      ),
    ),
  );
}
