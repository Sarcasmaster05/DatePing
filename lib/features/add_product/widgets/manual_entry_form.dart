import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_utils.dart';
import 'expiry_input_widget.dart';

class ManualEntryForm extends StatefulWidget {
  final String? initialName;
  final String? initialCategory;
  final DateTime? initialMfgDate;
  final String? initialExpiryType;
  final DateTime? initialExpiryDate;
  final String? initialNotes;
  final void Function({
    required String name,
    required String category,
    DateTime? mfgDate,
    required String expiryType,
    required DateTime expiryDate,
    String? notes,
  }) onSave;

  const ManualEntryForm({
    super.key,
    this.initialName,
    this.initialCategory,
    this.initialMfgDate,
    this.initialExpiryType,
    this.initialExpiryDate,
    this.initialNotes,
    required this.onSave,
  });

  @override
  State<ManualEntryForm> createState() => _ManualEntryFormState();
}

class _ManualEntryFormState extends State<ManualEntryForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  String _category = AppStrings.categories.first;
  DateTime? _mfgDate;
  String _expiryType = AppStrings.expiryTypes.first;
  DateTime? _expiryDate;

  @override
  void initState() {
    super.initState();
    _nameCtrl.text = widget.initialName ?? '';
    _notesCtrl.text = widget.initialNotes ?? '';
    _category = widget.initialCategory ?? AppStrings.categories.first;
    _mfgDate = widget.initialMfgDate;
    _expiryType = widget.initialExpiryType ?? AppStrings.expiryTypes.first;
    _expiryDate = widget.initialExpiryDate;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickMfgDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _mfgDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme:
              const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _mfgDate = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_expiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select or calculate an expiry date.'),
          backgroundColor: AppColors.expired,
        ),
      );
      return;
    }
    widget.onSave(
      name: _nameCtrl.text.trim(),
      category: _category,
      mfgDate: _mfgDate,
      expiryType: _expiryType,
      expiryDate: _expiryDate!,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Product Name
          _buildSectionLabel('Product Name *'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              hintText: 'e.g. Paracetamol 500mg',
              prefixIcon: Icon(Icons.inventory_2_outlined),
            ),
            textCapitalization: TextCapitalization.words,
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Name is required' : null,
          ),
          const SizedBox(height: 20),

          // Category
          _buildSectionLabel('Category *'),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: _category,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.category_outlined),
            ),
            items: AppStrings.categories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => _category = v!),
            borderRadius: BorderRadius.circular(12),
          ),
          const SizedBox(height: 20),

          // Manufacturing Date
          _buildSectionLabel('Manufacturing Date (Optional)'),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: _pickMfgDate,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.surfaceDark
                    : AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _mfgDate != null
                      ? AppColors.primary
                      : AppColors.borderLight,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.factory_outlined,
                      size: 18,
                      color: _mfgDate != null
                          ? AppColors.primary
                          : AppColors.textMuted),
                  const SizedBox(width: 12),
                  Text(
                    _mfgDate != null
                        ? AppDateUtils.formatDisplay(_mfgDate!)
                        : 'Select manufacturing date',
                    style: TextStyle(
                      fontSize: 15,
                      color: _mfgDate != null
                          ? (isDark ? Colors.white : AppColors.textDark)
                          : AppColors.textMuted,
                    ),
                  ),
                  const Spacer(),
                  Icon(Icons.chevron_right_rounded,
                      color: AppColors.textLight, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Expiry Section
          _buildSectionLabel('Expiry Information *'),
          const SizedBox(height: 12),
          ExpiryInputWidget(
            manufacturingDate: _mfgDate,
            expiryType: _expiryType,
            initialExpiryDate: _expiryDate,
            onExpiryChanged: (d) => setState(() => _expiryDate = d),
            onExpiryTypeChanged: (t) => setState(() => _expiryType = t),
          ),
          const SizedBox(height: 20),

          // Notes
          _buildSectionLabel('Notes (Optional)'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _notesCtrl,
            decoration: const InputDecoration(
              hintText: 'Any additional notes...',
              prefixIcon: Icon(Icons.notes_outlined),
            ),
            maxLines: 3,
            minLines: 1,
          ),
          const SizedBox(height: 28),

          // Save Button
          ElevatedButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Save Product'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
        letterSpacing: 0.3,
      ),
    );
  }
}
