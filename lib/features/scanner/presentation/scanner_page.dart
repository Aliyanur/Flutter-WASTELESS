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
  const ScanDraft(this.category, this.image, {this.detectedAs});
  final String category;
  final String? image;
  final String? detectedAs;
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
  bool resultOpened = false;
  String? invalidPhotoMessage;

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
          resultOpened = false;
          invalidPhotoMessage = null;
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
      options: ImageLabelerOptions(confidenceThreshold: 0.20),
    );
    try {
      final labels = await labeler.processImage(InputImage.fromFilePath(path));
      final scores = <String, double>{};
      final confidentScores = <String, double>{};
      String? detectedLabel;
      for (final label in labels) {
        final match = _categoryFor(label.label);
        if (match == null) continue;
        final (material, weight) = match;
        detectedLabel ??= label.label;
        scores.update(
          material,
          (score) => score + label.confidence * weight,
          ifAbsent: () => label.confidence * weight,
        );
        if (weight >= 0.55 && label.confidence >= 0.60) {
          confidentScores.update(
            material,
            (score) => score + label.confidence * weight,
            ifAbsent: () => label.confidence * weight,
          );
        }
      }
      final ranked = scores.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      if (!mounted) return;
      if (ranked.isNotEmpty && ranked.first.value >= 0.30) {
        final top = ranked.first;
        setState(() {
          category = top.key;
          suggestion = top.key;
        });
        final confidentRanked = confidentScores.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));
        if (confidentRanked.isNotEmpty && !resultOpened) {
          final detected = confidentRanked.first.key;
          setState(() {
            category = detected;
            suggestion = detected;
            resultOpened = true;
            invalidPhotoMessage = null;
          });
          context.push(
            '/result',
            extra: ScanDraft(detected, path, detectedAs: detectedLabel),
          );
        }
      } else {
        setState(() {
          suggestion = 'This photo does not clearly show a reusable item.';
          invalidPhotoMessage =
              'Try a closer, well-lit photo of one item, or choose a category manually.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          suggestion = 'This photo could not be analyzed.';
          invalidPhotoMessage =
              'Try another image or choose a category manually.';
        });
      }
    } finally {
      await labeler.close();
    }
  }

  (String, double)? _categoryFor(String label) {
    final value = label.toLowerCase();
    // Material labels outrank object shapes such as “bottle” or “container”.
    if (['plastic', 'polyethylene', 'pet bottle'].any(value.contains)) {
      return ('Plastic', 1.0);
    }
    if (['glass', 'glass bottle', 'glass jar'].any(value.contains)) {
      return ('Glass', 1.0);
    }
    if ([
      'paper',
      'cardboard',
      'carton',
      'newspaper',
      'book',
    ].any(value.contains)) {
      return ('Paper', 1.0);
    }
    if ([
      'metal',
      'aluminum',
      'aluminium',
      'tin can',
      'steel',
    ].any(value.contains)) {
      return ('Metal', 1.0);
    }
    if ([
      'battery',
      'electronic',
      'computer',
      'mobile phone',
      'smartphone',
    ].any(value.contains)) {
      return ('Electronics', 1.0);
    }
    if ([
      'food',
      'fruit',
      'vegetable',
      'plant',
      'flower',
      'produce',
    ].any(value.contains)) {
      return ('Organic', 0.9);
    }
    if ([
      'cloth',
      'fabric',
      'textile',
      'shirt',
      'clothing',
      'towel',
    ].any(value.contains)) {
      return ('Textile', 0.9);
    }
    if (value == 'bottle' || value == 'plastic bottle') {
      return ('Plastic', 0.55);
    }
    if (value == 'jar' || value == 'container') {
      return ('Plastic', 0.4);
    }
    if (['packaging', 'wrapper'].any(value.contains)) {
      return ('Plastic', 0.45);
    }
    if (['can'].any(value.contains)) {
      return ('Metal', 0.45);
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
          'Photograph one item. We’ll identify it and suggest the next step.',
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
        else ...[
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => pick(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined, size: 22),
                  label: const Text('Open camera'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => pick(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined, size: 22),
                  label: const Text('Choose photo'),
                ),
              ),
            ],
          ),
          if (image != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => setState(() {
                  image = null;
                  suggestion = null;
                  invalidPhotoMessage = null;
                  resultOpened = false;
                }),
                icon: const Icon(Icons.close),
                label: const Text('Remove photo'),
              ),
            ),
        ],
        const SizedBox(height: 24),
        if (invalidPhotoMessage != null)
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: ListTile(
              leading: Icon(
                Icons.image_not_supported_outlined,
                color: Theme.of(context).colorScheme.onErrorContainer,
                size: 30,
              ),
              title: Text(suggestion!),
              subtitle: Text(invalidPhotoMessage!),
              isThreeLine: true,
            ),
          ),
        Text('Confirm material', style: Theme.of(context).textTheme.titleLarge),
        if (suggestion != null && invalidPhotoMessage == null)
          Text(
            invalidPhotoMessage != null
                ? suggestion!
                : resultOpened
                ? 'Detected: $suggestion. Recommendations are ready; you can change the material on the next screen.'
                : 'Possible match: $suggestion. Confirm the material below to get recommendations.',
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
