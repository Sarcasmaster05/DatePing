import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/constants/app_colors.dart';
import '../../core/utils/date_utils.dart';

class CameraOCRScreen extends StatefulWidget {
  final void Function({
    String? name,
    DateTime? mfgDate,
    DateTime? expiryDate,
  }) onExtracted;

  const CameraOCRScreen({super.key, required this.onExtracted});

  @override
  State<CameraOCRScreen> createState() => _CameraOCRScreenState();
}

class _CameraOCRScreenState extends State<CameraOCRScreen> {
  File? _image;
  bool _processing = false;
  String? _extractedName;
  DateTime? _extractedMfgDate;
  DateTime? _extractedExpiryDate;
  List<String> _allDates = [];

  final _picker = ImagePicker();
  final _recognizer = TextRecognizer(script: TextRecognitionScript.latin);

  @override
  void dispose() {
    _recognizer.close();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final xFile = await _picker.pickImage(
      source: source,
      imageQuality: 90,
      maxWidth: 1920,
    );
    if (xFile == null) return;

    setState(() {
      _image = File(xFile.path);
      _processing = true;
      _extractedName = null;
      _extractedMfgDate = null;
      _extractedExpiryDate = null;
      _allDates = [];
    });

    await _runOCR(xFile.path);
  }

  Future<void> _runOCR(String path) async {
    try {
      final inputImage = InputImage.fromFilePath(path);
      final recognized = await _recognizer.processImage(inputImage);
      final text = recognized.text;

      setState(() => _processing = false);
      _parseText(text);
    } catch (e) {
      setState(() => _processing = false);
    }
  }

  void _parseText(String text) {
    final lines = text.split('\n').map((l) => l.trim()).toList();

    // --- Extract dates ---
    final dateRegexes = [
      RegExp(r'\b(\d{2}[\/\-\.]\d{2}[\/\-\.]\d{4})\b'),
      RegExp(r'\b(\d{2}[\/\-\.]\d{4})\b'),
      RegExp(r'\b(\d{4}[\/\-\.]\d{2}[\/\-\.]\d{2})\b'),
      RegExp(
          r'\b(Jan|Feb|Mar|Apr|May|Jun|Jul|Aug|Sep|Oct|Nov|Dec)[a-z]*\.?\s+\d{4}\b',
          caseSensitive: false),
    ];

    final foundDates = <String>[];
    for (final line in lines) {
      for (final rx in dateRegexes) {
        for (final m in rx.allMatches(line)) {
          if (!foundDates.contains(m.group(0))) {
            foundDates.add(m.group(0)!);
          }
        }
      }
    }

    // Try to identify mfg vs expiry based on context keywords
    DateTime? mfgDate;
    DateTime? expiryDate;
    for (final line in lines) {
      final lower = line.toLowerCase();
      final isExpiry = lower.contains('exp') ||
          lower.contains('best before') ||
          lower.contains('bb') ||
          lower.contains('use by');
      final isMfg = lower.contains('mfg') ||
          lower.contains('mfd') ||
          lower.contains('manufactured') ||
          lower.contains('prod') ||
          lower.contains('dom');

      for (final rx in dateRegexes) {
        final match = rx.firstMatch(line);
        if (match != null) {
          final parsed = AppDateUtils.tryParseAny(match.group(0)!);
          if (parsed != null) {
            if (isExpiry && expiryDate == null) expiryDate = parsed;
            if (isMfg && mfgDate == null) mfgDate = parsed;
          }
        }
      }
    }

    // Heuristic: if 2 dates, earlier = mfg, later = expiry
    if (foundDates.length >= 2 && mfgDate == null && expiryDate == null) {
      final parsed =
          foundDates.map((d) => AppDateUtils.tryParseAny(d)).whereType<DateTime>().toList()
            ..sort();
      if (parsed.length >= 2) {
        mfgDate = parsed.first;
        expiryDate = parsed.last;
      }
    } else if (foundDates.length == 1 && expiryDate == null) {
      expiryDate = AppDateUtils.tryParseAny(foundDates.first);
    }

    // Try to extract product name (first non-date, non-short line)
    String? name;
    for (final line in lines) {
      final clean = line.replaceAll(RegExp(r'\d'), '').trim();
      if (clean.length > 4 && !clean.toLowerCase().contains('exp') &&
          !clean.toLowerCase().contains('mfg')) {
        name = line.trim();
        break;
      }
    }

    setState(() {
      _allDates = foundDates;
      _extractedMfgDate = mfgDate;
      _extractedExpiryDate = expiryDate;
      _extractedName = name;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Text(
            'Scan Product Label',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : AppColors.textDark,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            'Take a photo of the label to automatically extract dates.',
            style: TextStyle(fontSize: 13, color: AppColors.textMuted),
          ),
          const SizedBox(height: 20),

          // Image buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: const Text('Take Photo'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: const Text('From Gallery'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.accent,
                    side: const BorderSide(color: AppColors.accent),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Image preview
          if (_image != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                _image!,
                height: 200,
                fit: BoxFit.cover,
              ),
            ).animate().fadeIn(),

          if (_processing) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator(color: AppColors.primary)),
            const SizedBox(height: 12),
            const Center(
              child: Text('Extracting text from image...',
                  style: TextStyle(color: AppColors.textMuted)),
            ),
          ],

          // Results
          if (!_processing && _image != null) ...[
            const SizedBox(height: 24),
            _buildResultsCard(isDark),
          ],

          // Disclaimer
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warning.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.warning.withValues(alpha: 0.2)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline_rounded,
                    color: AppColors.warning, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'OCR accuracy varies. Always verify extracted dates before saving.',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppColors.warning.withValues(alpha: 0.9)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsCard(bool isDark) {
    final hasResults =
        _extractedName != null || _extractedMfgDate != null || _extractedExpiryDate != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_fix_high_rounded,
                  color: AppColors.accent, size: 20),
              const SizedBox(width: 8),
              Text('Extracted Information',
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.textDark)),
            ],
          ),
          const SizedBox(height: 12),
          if (!hasResults)
            Text('No structured information detected. Please enter manually.',
                style: TextStyle(color: AppColors.textMuted, fontSize: 13))
          else ...[
            if (_extractedName != null)
              _resultRow('Product Name', _extractedName!, Icons.inventory_2_outlined),
            if (_extractedMfgDate != null)
              _resultRow('Manufacturing Date',
                  AppDateUtils.formatDisplay(_extractedMfgDate!), Icons.factory_outlined),
            if (_extractedExpiryDate != null)
              _resultRow('Expiry Date',
                  AppDateUtils.formatDisplay(_extractedExpiryDate!), Icons.event_outlined),
            if (_allDates.isNotEmpty)
              _resultRow('All Dates Found', _allDates.join(', '),
                  Icons.calendar_month_outlined),
          ],
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: hasResults
                ? () => widget.onExtracted(
                      name: _extractedName,
                      mfgDate: _extractedMfgDate,
                      expiryDate: _extractedExpiryDate,
                    )
                : null,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('Use This Data'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _resultRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}
