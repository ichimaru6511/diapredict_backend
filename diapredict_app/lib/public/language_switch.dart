import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'public_strings.dart';

// The chosen language of the public self-check. In memory only (never
// saved), and shared by the form, result and report. BM is the default.
// Screens listen to it with ValueListenableBuilder, so a switch only
// redraws the text: the form keeps its step, answers and typed text.
final ValueNotifier<Lang> publicLang = ValueNotifier(Lang.bm);

// Small "BM | EN" switch for the app bar. The current language is
// shown as a filled green box.
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Lang>(
      valueListenable: publicLang,
      builder: (context, lang, _) {
        return Padding(
          padding: const EdgeInsets.only(right: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _option('BM', 'Bahasa Melayu', Lang.bm, lang),
              const Text('|', style: TextStyle(color: AppColors.textSecondary)),
              _option('EN', 'English', Lang.en, lang),
            ],
          ),
        );
      },
    );
  }

  Widget _option(String code, String fullName, Lang value, Lang current) {
    final selected = value == current;
    return Semantics(
      label: fullName,
      selected: selected,
      button: true,
      child: InkWell(
        onTap: () => publicLang.value = value,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 40),
          alignment: Alignment.center,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            code,
            style: TextStyle(
              fontSize: 14,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

// App bar title that shrinks to fit next to the BM | EN switch,
// instead of being cut off on a small phone.
class PublicAppBarTitle extends StatelessWidget {
  final String text;

  const PublicAppBarTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(text, maxLines: 1),
    );
  }
}
