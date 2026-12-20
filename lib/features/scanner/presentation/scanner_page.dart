import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/page_parts.dart';
import '../../../shared/models/waste_data.dart';

class ScanDraft {
  const ScanDraft(this.category, this.image);
  final String category;
  final String? image;
}

class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});
  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  String category = 'Plastic';
  String? image;
  bool busy = false;

  Future<void> pick(ImageSource source) async {
    setState(() => busy = true);
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1400,
      );
      if (mounted && file != null) setState(() => image = file.path);
    } catch (_) {
      if (mounted) {
        showMessage(
          context,
          'Could not open the image source. Check device permissions and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const PageHeading(
          'Scan your waste',
          'Take a photo or select a material manually.',
        ),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Container(
            height: 230,
            color: AppColors.dark,
            child: image != null
                ? Image.file(File(image!), fit: BoxFit.cover)
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.center_focus_strong,
                        size: 74,
                        color: AppColors.lime,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Add an item photo',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        if (busy)
          const LinearProgressIndicator()
        else
          Wrap(
            spacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => pick(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: const Text('Camera'),
              ),
              OutlinedButton.icon(
                onPressed: () => pick(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Gallery'),
              ),
              if (image != null)
                TextButton(
                  onPressed: () => setState(() => image = null),
                  child: const Text('Remove'),
                ),
            ],
          ),
        const SizedBox(height: 24),
        Text('Confirm material', style: Theme.of(context).textTheme.titleLarge),
        const Text('Choose the category that best fits your item.'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: categories
              .map(
                (c) => ChoiceChip(
                  avatar: Icon(categoryIcon(c), size: 18),
                  label: Text(c),
                  selected: category == c,
                  onSelected: (_) => setState(() => category = c),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: busy
              ? null
              : () =>
                    context.push('/result', extra: ScanDraft(category, image)),
          child: const Text('See recommendations'),
        ),
      ],
    ),
  );
}
