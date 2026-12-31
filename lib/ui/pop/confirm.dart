import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

void showConfirm(
  BuildContext context,
  String message,
  Function() onOk, {
  bool isAlert = false,
}) {
  showDialog<void>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel'.tr()),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              onOk();
            },
            child: Text(
              'confirm'.tr(),
              style: isAlert ? TextStyle(color: Theme.of(context).colorScheme.onError) : null,
            ),
          ),
        ],
      );
    },
  );
}
