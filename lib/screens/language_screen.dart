import 'package:flutter/material.dart';
import '../l10n/app_language.dart';
import '../l10n/app_localizations.dart';
import '../state/app_controller.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final currentLanguage = controller.settings.language;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.tr('languageTitle'),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            l10n.tr('languageSubtitle'),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < AppLanguage.values.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _LanguageTile(
                    language: AppLanguage.values[i],
                    selected: AppLanguage.values[i] == currentLanguage,
                    onTap: () {
                      controller.updateSettings(
                        controller.settings.copyWith(
                          language: AppLanguage.values[i],
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.language,
    required this.selected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      title: Text(
        language.nativeName,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? primary : theme.colorScheme.onSurface,
        ),
      ),
      subtitle: language.nativeName != language.englishName
          ? Text(
              language.englishName,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
              ),
            )
          : null,
      trailing: selected
          ? Icon(Icons.check_circle_rounded, color: primary)
          : Icon(
              Icons.circle_outlined,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.28),
            ),
    );
  }
}
