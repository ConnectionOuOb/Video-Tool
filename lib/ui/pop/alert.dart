import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

void showInfo(BuildContext context, String message, {bool isAlert = false}) {
  showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(isAlert ? 'error'.tr() : 'info'.tr()),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text('confirm'.tr()),
          ),
        ],
      );
    },
  );
}
