import 'dart:io';

import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/waste_provider.dart';

/// Главная страница профиля, статистики и переходов к личным данным.
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  bool photoBusy = false;

  /// Удаляет фото и личные поля профиля, оставляя историю действий.
  Future<void> clearPersonalDetails() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear profile details?'),
        content: const Text(
          'This removes your profile photo, bio, location and contact details. Your activity history stays saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear details'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final oldPath = ref.read(wasteProvider).avatarPath;
    await ref
        .read(wasteProvider.notifier)
        .updateProfile(name: 'Norai', bio: '', location: '', contact: '');
    await ref.read(wasteProvider.notifier).setAvatar(null);
    if (oldPath != null) {
      final file = File(oldPath);
      if (await file.exists()) await file.delete();
    }
  }

  /// Устанавливает фотографию профиля из камеры или галереи.
  Future<void> choosePhoto() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take profile photo'),
              onTap: () => Navigator.pop(sheetContext, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () => Navigator.pop(sheetContext, 'gallery'),
            ),
            if (ref.read(wasteProvider).avatarPath != null)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Remove profile photo'),
                onTap: () => Navigator.pop(sheetContext, 'remove'),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !mounted) return;
    if (choice == 'remove') {
      final oldPath = ref.read(wasteProvider).avatarPath;
      await ref.read(wasteProvider.notifier).setAvatar(null);
      if (oldPath != null) {
        final oldFile = File(oldPath);
        if (await oldFile.exists()) await oldFile.delete();
      }
      return;
    }

    setState(() => photoBusy = true);
    try {
      final picked = await ImagePicker().pickImage(
        source: choice == 'camera' ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 84,
        maxWidth: 1200,
      );
      if (picked == null) return;
      final directory = await getApplicationDocumentsDirectory();
      final target = File(
        '${directory.path}/profile_${DateTime.now().millisecondsSinceEpoch}.jpg',
      );
      await File(picked.path).copy(target.path);
      final oldPath = ref.read(wasteProvider).avatarPath;
      await ref.read(wasteProvider.notifier).setAvatar(target.path);
      if (oldPath != null && oldPath != target.path) {
        final oldFile = File(oldPath);
        if (await oldFile.exists()) await oldFile.delete();
      }
    } catch (_) {
      if (mounted) {
        showMessage(context, 'Could not save the profile photo. Try again.');
      }
    } finally {
      if (mounted) setState(() => photoBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(wasteProvider);
    final user = ref.watch(authProvider);
    final hasPhoto =
        data.avatarPath != null && File(data.avatarPath!).existsSync();
    final reused = data.records
        .where((record) => record.action == 'Reuse')
        .length;
    final recycled = data.records
        .where((record) => record.action == 'Recycle')
        .length;
    final levelProgress = (data.points % 100) / 100;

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
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: 48,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.primaryContainer,
                        backgroundImage: hasPhoto
                            ? FileImage(File(data.avatarPath!))
                            : null,
                        child: hasPhoto
                            ? null
                            : const Icon(Icons.person_outline, size: 48),
                      ),
                      Positioned(
                        right: -4,
                        bottom: -2,
                        child: IconButton.filled(
                          tooltip: 'Change profile photo',
                          onPressed: photoBusy ? null : choosePhoto,
                          icon: photoBusy
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.camera_alt_outlined),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    data.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (user != null) ...[
                    const SizedBox(height: 4),
                    Text(user.email, textAlign: TextAlign.center),
                  ],
                  TextButton.icon(
                    onPressed: () => context.push('/profile/edit'),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit profile'),
                  ),
                  const Divider(height: 28),
                  if (data.bio.isNotEmpty ||
                      data.location.isNotEmpty ||
                      data.contact.isNotEmpty) ...[
                    if (data.bio.isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.notes_outlined),
                        title: const Text('About me'),
                        subtitle: Text(data.bio),
                        contentPadding: EdgeInsets.zero,
                      ),
                    if (data.location.isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.place_outlined),
                        title: const Text('Location'),
                        subtitle: Text(data.location),
                        contentPadding: EdgeInsets.zero,
                      ),
                    if (data.contact.isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.contact_mail_outlined),
                        title: const Text('Contact'),
                        subtitle: Text(data.contact),
                        contentPadding: EdgeInsets.zero,
                      ),
                    const Divider(height: 24),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _ProfileStat(
                        icon: Icons.stars_outlined,
                        value: '${data.points}',
                        label: 'Eco Points',
                      ),
                      _ProfileStat(
                        icon: Icons.trending_up,
                        value: '${data.points ~/ 100 + 1}',
                        label: 'Level',
                      ),
                      _ProfileStat(
                        icon: Icons.task_alt,
                        value: '${data.rewards.length}',
                        label: 'Challenges',
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(value: levelProgress),
                  const SizedBox(height: 6),
                  Text(
                    '${100 - data.points % 100} ${localize(context, 'Points to next level')}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text('Your activity', style: Theme.of(context).textTheme.titleLarge),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: const Text('Items tracked'),
                  trailing: Text('${data.records.length}'),
                  onTap: () => context.push('/profile/activity/tracked'),
                ),
                ListTile(
                  leading: const Icon(Icons.replay_outlined),
                  title: const Text('Items reused'),
                  trailing: Text('$reused'),
                  onTap: () => context.push('/profile/activity/reuse'),
                ),
                ListTile(
                  leading: const Icon(Icons.recycling_outlined),
                  title: const Text('Items recycled'),
                  trailing: Text('$recycled'),
                  onTap: () => context.push('/profile/activity/recycle'),
                ),
                ListTile(
                  leading: const Icon(Icons.favorite_outline),
                  title: const Text('Saved ideas'),
                  trailing: Text('${data.favorites.length}'),
                  onTap: () => context.push('/profile/saved-ideas'),
                ),
              ],
            ),
          ),
          FeatureTile(
            icon: Icons.insights_outlined,
            title: 'Eco Impact',
            subtitle: 'Activity and progress',
            onTap: () => context.push('/impact'),
          ),
          TextButton.icon(
            onPressed: clearPersonalDetails,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Clear personal profile details'),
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
            subtitle: 'Appearance, language and help',
            onTap: () => context.push('/settings'),
          ),
        ],
      ),
    );
  }
}

/// Экран редактирования имени, описания, города и контакта.
class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  late final name = TextEditingController(text: ref.read(wasteProvider).name);
  late final bio = TextEditingController(text: ref.read(wasteProvider).bio);
  late final location = TextEditingController(
    text: ref.read(wasteProvider).location,
  );
  late final contact = TextEditingController(
    text: ref.read(wasteProvider).contact,
  );
  bool saving = false;

  @override
  void dispose() {
    name.dispose();
    bio.dispose();
    location.dispose();
    contact.dispose();
    super.dispose();
  }

  /// Проверяет имя, сохраняет поля профиля и возвращается назад.
  Future<void> save() async {
    if (name.text.trim().isEmpty || saving) return;
    setState(() => saving = true);
    try {
      await ref
          .read(wasteProvider.notifier)
          .updateProfile(
            name: name.text.trim(),
            bio: bio.text.trim(),
            location: location.text.trim(),
            contact: contact.text.trim(),
          );
      if (mounted) {
        setState(() => saving = false);
        context.pop();
      }
    } catch (_) {
      if (mounted) showMessage(context, 'Could not save profile. Try again.');
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit profile')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const PageHeading(
          'Your details',
          'Add only the information you want to show on your profile.',
        ),
        TextField(
          controller: name,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Name',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: bio,
          maxLength: 160,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'About me',
            alignLabelWithHint: true,
            prefixIcon: Icon(Icons.notes_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: location,
          maxLength: 60,
          decoration: const InputDecoration(
            labelText: 'City or location',
            prefixIcon: Icon(Icons.place_outlined),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: contact,
          maxLength: 100,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Contact (optional)',
            prefixIcon: Icon(Icons.contact_mail_outlined),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: saving ? null : save,
          icon: saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.check),
          label: Text(saving ? 'Saving…' : 'Save profile'),
        ),
      ],
    ),
  );
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Icon(icon, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 4),
      Text(value, style: Theme.of(context).textTheme.titleLarge),
      Text(label, textAlign: TextAlign.center),
    ],
  );
}
