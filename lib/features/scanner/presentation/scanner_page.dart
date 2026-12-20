import 'dart:io';
import 'package:flutter/material.dart' hide Text;
import 'package:wasteless/shared/widgets/localized_text.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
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
  String? suggestion;
  double? confidence;

  Future<void> pick(ImageSource source) async {
    setState(() => busy = true);
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1400,
      );
      if (mounted && file != null) {
        setState(() {
          image = file.path;
          suggestion = null;
          confidence = null;
        });
        await classify(file.path);
      }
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

  Future<void> classify(String path) async {
    final labeler = ImageLabeler(
      options: ImageLabelerOptions(confidenceThreshold: 0.35),
    );
    try {
      final labels = await labeler.processImage(InputImage.fromFilePath(path));
      final ranked =
          labels
              .map(
                (label) => (
                  category: _categoryFor(label.label),
                  score: label.confidence,
                ),
              )
              .where((entry) => entry.category != null)
              .toList()
            ..sort((a, b) => b.score.compareTo(a.score));
      if (!mounted) return;
      if (ranked.isNotEmpty) {
        final top = ranked.first;
        setState(() {
          category = top.category!;
          suggestion = top.category;
          confidence = top.score;
        });
      } else {
        setState(() => suggestion = 'No material match');
      }
    } catch (_) {
      if (mounted) setState(() => suggestion = 'Could not analyze photo');
    } finally {
      await labeler.close();
    }
  }

  String? _categoryFor(String label) {
    final value = label.toLowerCase();
    if (['bottle', 'plastic', 'packaging', 'container'].any(value.contains)) {
      return 'Plastic';
    }
    if (['paper', 'cardboard', 'carton', 'book'].any(value.contains)) {
      return 'Paper';
    }
    if (['glass', 'jar', 'drinking glass'].any(value.contains)) return 'Glass';
    if (['metal', 'can', 'aluminum', 'tin'].any(value.contains)) return 'Metal';
    if ([
      'food',
      'fruit',
      'vegetable',
      'plant',
      'organic',
    ].any(value.contains)) {
      return 'Organic';
    }
    if (['battery', 'electronic', 'computer', 'phone'].any(value.contains)) {
      return 'Electronics';
    }
    return null;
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
        if (suggestion != null)
          Text(
            suggestion == 'No material match' ||
                    suggestion == 'Could not analyze photo'
                ? suggestion!
                : 'Suggested: $suggestion (${(confidence! * 100).round()}%). Please confirm the material below.',
          ),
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
