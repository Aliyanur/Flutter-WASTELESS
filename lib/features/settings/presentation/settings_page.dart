import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../shared/services/reminder_service.dart';

/// Позволяет менять тему, язык, напоминания и читать справочную информацию.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const PageHeading('Preferences', 'Personalize your local experience.'),
        Card(
          child: SwitchListTile(
            title: const Text('Dark theme'),
            subtitle: const Text('Use dark surfaces throughout the app'),
            value: ref.watch(settingsProvider) == ThemeMode.dark,
            onChanged: (value) =>
                ref.read(settingsProvider.notifier).setDark(value),
          ),
        ),
        FeatureTile(
          icon: Icons.language,
          title: 'Language',
          subtitle: ref.watch(localeProvider).languageCode == 'ru'
              ? 'Русский'
              : 'English',
          onTap: () => showDialog<void>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('Language'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: const Text('English'),
                    onTap: () async {
                      await ref.read(localeProvider.notifier).setLanguage('en');
                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                    },
                  ),
                  ListTile(
                    title: const Text('Русский'),
                    onTap: () async {
                      await ref.read(localeProvider.notifier).setLanguage('ru');
                      if (dialogContext.mounted) Navigator.pop(dialogContext);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        Card(
          child: FutureBuilder<bool>(
            future: SharedPreferences.getInstance().then(
              (p) => p.getBool('daily_reminder') ?? false,
            ),
            builder: (context, snapshot) => SwitchListTile(
              title: const Text('Daily sorting reminder'),
              subtitle: const Text('A local reminder every day at 6:00 PM'),
              value: snapshot.data ?? false,
              onChanged: snapshot.connectionState != ConnectionState.done
                  ? null
                  : (value) async {
                      final prefs = await SharedPreferences.getInstance();
                      if (value) {
                        final allowed = await ReminderService.instance
                            .enableDaily();
                        if (!allowed && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Allow notifications in system settings to enable the reminder.',
                              ),
                            ),
                          );
                          return;
                        }
                      } else {
                        await ReminderService.instance.disable();
                      }
                      await prefs.setBool('daily_reminder', value);
                      if (context.mounted) {
                        (context as Element).markNeedsBuild();
                      }
                    },
            ),
          ),
        ),
        FeatureTile(
          icon: Icons.person_outline,
          title: 'Edit profile',
          subtitle: 'Change your display name',
          onTap: () => context.go('/profile'),
        ),
        FeatureTile(
          icon: Icons.privacy_tip_outlined,
          title: 'Privacy',
          subtitle: 'How local data is used',
          onTap: () => info(
            context,
            'Privacy',
            'Your profile, activity and favorites are stored on this device. Map searches and location queries are sent to OpenStreetMap services when you request them.',
          ),
        ),
        FeatureTile(
          icon: Icons.help_outline,
          title: 'Help & support',
          subtitle: 'How to use WASTELESS',
          onTap: () => info(
            context,
            'Help',
            'Open Scan, choose a material and save an action. Explore contains reuse ideas, sorting guidance and the collection map. Challenges award points once per period.',
          ),
        ),
        FeatureTile(
          icon: Icons.eco_outlined,
          title: 'About WASTELESS',
          subtitle: 'Version 1.0',
          onTap: () => info(
            context,
            'WASTELESS',
            "Don't Throw It Away. Give It Another Life. A local household waste assistant.",
          ),
        ),
        FeatureTile(
          icon: Icons.school_outlined,
          title: 'Onboarding',
          subtitle: 'View the introduction again',
          onTap: () => context.push('/onboarding'),
        ),
        FeatureTile(
          icon: Icons.logout,
          title: 'Log out',
          subtitle: 'Sign out of your WASTELESS account',
          onTap: () async {
            await ref.read(authProvider.notifier).signOut();
            if (context.mounted) context.go('/auth');
          },
        ),
      ],
    ),
  );

  /// Открывает короткую справку в диалоговом окне.
  void info(BuildContext context, String title, String body) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
