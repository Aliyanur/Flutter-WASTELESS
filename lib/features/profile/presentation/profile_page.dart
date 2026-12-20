import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/providers/demo_auth_provider.dart';
import '../../../shared/providers/waste_provider.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(wasteProvider);
    final user = ref.watch(demoAuthProvider);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PageHeading('Profile', 'Your local WASTELESS profile.'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 36,
                    child: Icon(Icons.person, size: 40),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    data.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (user != null) Text(user.email),
                  Text(
                    '${data.points} Eco Points · Level ${data.points ~/ 100 + 1}',
                  ),
                  TextButton(
                    onPressed: () async {
                      var name = data.name;
                      final result = await showDialog<String>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Edit profile'),
                          content: TextFormField(
                            initialValue: name,
                            decoration: const InputDecoration(
                              labelText: 'Display name',
                            ),
                            onChanged: (v) => name = v,
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () {
                                if (name.trim().isNotEmpty) {
                                  Navigator.pop(context, name.trim());
                                }
                              },
                              child: const Text('Save'),
                            ),
                          ],
                        ),
                      );
                      if (result != null) {
                        await ref.read(wasteProvider.notifier).rename(result);
                        await ref
                            .read(demoAuthProvider.notifier)
                            .rename(result);
                      }
                    },
                    child: const Text('Edit profile'),
                  ),
                ],
              ),
            ),
          ),
          FeatureTile(
            icon: Icons.insights,
            title: 'Eco Impact',
            subtitle: 'Activity and progress',
            onTap: () => context.push('/impact'),
          ),
          FeatureTile(
            icon: Icons.history,
            title: 'Waste history',
            subtitle: '${data.records.length} saved actions',
            onTap: () => context.push('/history'),
          ),
          FeatureTile(
            icon: Icons.settings_outlined,
            title: 'Settings',
            subtitle: 'Appearance and help',
            onTap: () => context.push('/settings'),
          ),
        ],
      ),
    );
  }
}
