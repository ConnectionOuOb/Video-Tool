import '../config.dart';
import '../ui/action.dart';
import '../ui/button/icon.dart';
import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

PreferredSizeWidget navBar(BuildContext context, String title, Widget otherAction) {
  return AppBar(
    title: Text(title),
    actions: [
      otherAction,
      const SizedBox(width: 8),
      languageSwitch(context),
      const SizedBox(width: 12),
    ],
  );
}

Widget languageSwitch(BuildContext context) {
  return iconButtonActionOutline(
    Icons.language_rounded,
    'home_language'.tr(),
    () {
      showSideMenu(
        context,
        supportedLocales.entries.map(
          (e) {
            final isMe = e.value == context.locale;
            return ListTile(
              title: Text(e.key),
              selected: isMe,
              onTap: () {
                context.setLocale(e.value);
                Navigator.of(context).pop();
              },
            );
          },
        ).toList(),
      );
    },
  );
}
