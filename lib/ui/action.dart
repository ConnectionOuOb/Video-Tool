import 'button/icon.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

void showSideMenu(BuildContext context, List<Widget> children) {
  showDialog<void>(
    context: context,
    builder: (context) {
      return Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.only(right: 16, top: 16),
          child: Material(
            borderRadius: BorderRadius.circular(4),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 180),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  iconButtonAction(
                    Icons.close_outlined,
                    'cancel'.tr(),
                    () => Navigator.of(context).pop(),
                  ),
                  ...children,
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
