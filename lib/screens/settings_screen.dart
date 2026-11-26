import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/accent_palette.dart';
import '../state/app_controller.dart';
import '../utils/date_utils.dart';
import '../widgets/ambient_header_backdrop.dart';
import 'language_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  Future<void> _pickDefaultTime(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final settings = controller.settings;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.defaultReminderHour,
        minute: settings.defaultReminderMinute,
      ),
      helpText: l10n.tr('defaultReminderTimeHelp'),
      cancelText: l10n.tr('cancel'),
      confirmText: l10n.tr('save'),
    );
    if (picked != null) {
      await controller.updateSettings(
        settings.copyWith(
          defaultReminderHour: picked.hour,
          defaultReminderMinute: picked.minute,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final settings = controller.settings;

    return AmbientHeaderBackdrop(
      accent: settings.accent,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 36),
          children: [
            Text(
              l10n.tr('settingsTitle'),
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 18),
            _SectionLabel(title: l10n.tr('sectionAppearance')),
            Card(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.tr('themeMode'),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.tr('themeModeSubtitle'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.62),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<ThemeMode>(
                            segments: [
                              ButtonSegment(
                                value: ThemeMode.system,
                                icon: const Icon(
                                  Icons.brightness_auto_rounded,
                                  size: 18,
                                ),
                                label: Text(l10n.tr('themeSystem')),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                icon: const Icon(
                                  Icons.light_mode_outlined,
                                  size: 18,
                                ),
                                label: Text(l10n.tr('themeLight')),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                icon: const Icon(
                                  Icons.dark_mode_outlined,
                                  size: 18,
                                ),
                                label: Text(l10n.tr('themeDark')),
                              ),
                            ],
                            selected: {settings.themeMode},
                            onSelectionChanged: (selection) {
                              controller.triggerSelectionHaptic();
                              controller.updateSettings(
                                settings.copyWith(themeMode: selection.first),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  // Accent Color Palette Picker
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.tr('accentColor'),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              l10n.accentLabel(settings.accent),
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.tr('accentColorSubtitle'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface
                                .withValues(alpha: 0.62),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: AccentPalette.values.map((palette) {
                            final selected = settings.accent == palette;
                            return GestureDetector(
                              onTap: () {
                                controller.triggerSelectionHaptic();
                                controller.updateSettings(
                                  settings.copyWith(accent: palette),
                                );
                              },
                              child: AnimatedScale(
                                scale: selected ? 1.12 : 1.0,
                                duration: const Duration(milliseconds: 180),
                                child: Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [
                                        palette.lightPrimary,
                                        palette.lightSecondary,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    border: selected
                                        ? Border.all(
                                            color: theme.colorScheme.onSurface,
                                            width: 2.5,
                                          )
                                        : null,
                                    boxShadow: selected
                                        ? [
                                            BoxShadow(
                                              color: palette.lightPrimary
                                                  .withValues(alpha: 0.4),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: selected
                                      ? const Icon(
                                          Icons.check_rounded,
                                          color: Colors.white,
                                          size: 20,
                                        )
                                      : null,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.language_rounded),
                    title: Text(
                      l10n.tr('languageTitle'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(settings.language.nativeName),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              LanguageScreen(controller: controller),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _SectionLabel(title: l10n.tr('sectionNotifications')),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(
                      l10n.tr('taskReminders'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(l10n.tr('taskRemindersSubtitle')),
                    value: settings.notificationsEnabled,
                    onChanged: (value) {
                      controller.updateSettings(
                        settings.copyWith(notificationsEnabled: value),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    enabled: settings.notificationsEnabled,
                    leading: const Icon(Icons.access_time_rounded),
                    title: Text(l10n.tr('defaultReminderTime')),
                    trailing: Text(
                      AppDateUtils.formatTime(
                        settings.defaultReminderHour,
                        settings.defaultReminderMinute,
                      ),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    onTap: () => _pickDefaultTime(context),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    enabled: settings.notificationsEnabled,
                    leading: const Icon(Icons.notifications_active_outlined),
                    title: Text(l10n.tr('defaultReminderTiming')),
                    trailing: DropdownButton<int>(
                      value: settings.defaultReminderOffsetMinutes,
                      underline: const SizedBox.shrink(),
                      items: AppDateUtils.reminderOffsetOptions
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(l10n.offsetLabel(m)),
                            ),
                          )
                          .toList(),
                      onChanged: settings.notificationsEnabled
                          ? (value) {
                              if (value != null) {
                                controller.updateSettings(
                                  settings.copyWith(
                                    defaultReminderOffsetMinutes: value,
                                  ),
                                );
                              }
                            }
                          : null,
                    ),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.send_outlined),
                    title: Text(l10n.tr('sendTestNotification')),
                    subtitle: Text(l10n.tr('sendTestNotificationSubtitle')),
                    onTap: () async {
                      await controller.sendTestNotification();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(l10n.tr('testNotificationSent')),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _SectionLabel(title: l10n.tr('sectionTaskPrefs')),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(
                      l10n.tr('hapticsTitle'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(l10n.tr('hapticsSubtitle')),
                    value: settings.hapticsEnabled,
                    onChanged: (value) {
                      controller.updateSettings(
                        settings.copyWith(hapticsEnabled: value),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: Text(
                      l10n.tr('showCompleted'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(l10n.tr('showCompletedSubtitle')),
                    value: settings.showCompletedTasks,
                    onChanged: (value) {
                      controller.updateSettings(
                        settings.copyWith(showCompletedTasks: value),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: Text(
                      l10n.tr('confirmBeforeDelete'),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(l10n.tr('confirmBeforeDeleteSubtitle')),
                    value: settings.confirmBeforeDelete,
                    onChanged: (value) {
                      controller.updateSettings(
                        settings.copyWith(confirmBeforeDelete: value),
                      );
                    },
                  ),
                  if (controller.completedCount > 0) ...[
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.delete_sweep_outlined,
                        color: Color(0xFFEF4444),
                      ),
                      title: Text(
                        l10n.tr('clearCompleted', {
                          'count': '${controller.completedCount}',
                        }),
                        style: const TextStyle(
                          color: Color(0xFFEF4444),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () async {
                        await controller.clearCompleted();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.tr('completedCleared')),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.widgets_outlined,
                    color: theme.colorScheme.primary,
                  ),
                ),
                title: Text(
                  l10n.tr('widgetTipTitle'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(l10n.tr('widgetTipSubtitle')),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _SectionLabel(title: l10n.tr('sectionAbout')),
            Card(
              child: ListTile(
                leading: const Icon(Icons.task_alt_rounded),
                title: Text(
                  l10n.tr('appTitle'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(l10n.tr('aboutSubtitle')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
      child: Text(
        title,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
