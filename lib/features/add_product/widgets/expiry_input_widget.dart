import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/date_utils.dart';
import '../../../core/utils/expiry_calculator.dart';

/// Widget that handles both expiry input modes:
/// Mode A: Direct expiry date picker
/// Mode B: Duration-based calculation from manufacturing date
class ExpiryInputWidget extends StatefulWidget {
  final DateTime? manufacturingDate;
  final String expiryType;
  final DateTime? initialExpiryDate;
  final ValueChanged<DateTime?> onExpiryChanged;
  final ValueChanged<String> onExpiryTypeChanged;

  const ExpiryInputWidget({
    super.key,
    this.manufacturingDate,
    required this.expiryType,
    this.initialExpiryDate,
    required this.onExpiryChanged,
    required this.onExpiryTypeChanged,
  });

  @override
  State<ExpiryInputWidget> createState() => _ExpiryInputWidgetState();
}

class _ExpiryInputWidgetState extends State<ExpiryInputWidget> {
  bool _useCalculation = false;
  String? _selectedDuration;
  DateTime? _pickedExpiryDate;
  DateTime? _calculatedDate;

  @override
  void initState() {
    super.initState();
    _pickedExpiryDate = widget.initialExpiryDate;
  }

  void _recalculate() {
    if (widget.manufacturingDate != null && _selectedDuration != null) {
      final months =
          ExpiryCalculator.parseDurationLabel(_selectedDuration!);
      setState(() {
        _calculatedDate =
            ExpiryCalculator.calculate(widget.manufacturingDate!, months);
      });
      widget.onExpiryChanged(_calculatedDate);
    }
  }

  Future<void> _pickExpiryDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _pickedExpiryDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2050),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: AppColors.primary),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => _pickedExpiryDate = picked);
      widget.onExpiryChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Expiry Type selector
        _buildLabel('Expiry Type'),
        const SizedBox(height: 8),
        _buildExpiryTypeSelector(isDark),
        const SizedBox(height: 20),

        // Mode toggle
        _buildLabel('How to enter expiry?'),
        const SizedBox(height: 8),
        _buildModeToggle(isDark),
        const SizedBox(height: 16),

        // Input based on mode
        if (!_useCalculation) ...[
          _buildLabel('Expiry Date'),
          const SizedBox(height: 8),
          _buildDatePickerButton(
            date: _pickedExpiryDate,
            onTap: _pickExpiryDate,
            isDark: isDark,
          ),
        ] else ...[
          _buildLabel('Duration from Manufacturing Date'),
          const SizedBox(height: 8),
          _buildDurationSelector(isDark),
          if (_calculatedDate != null) ...[
            const SizedBox(height: 12),
            _buildCalculatedDateChip(isDark),
          ],
        ],
      ],
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.textMuted,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _buildExpiryTypeSelector(bool isDark) {
    return Row(
      children: AppStrings.expiryTypes.map((type) {
        final selected = type == widget.expiryType;
        return Expanded(
          child: GestureDetector(
            onTap: () => widget.onExpiryTypeChanged(type),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(
                  right: type == AppStrings.expiryTypes.first ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary
                    : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.borderLight,
                ),
              ),
              child: Center(
                child: Text(
                  type,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected
                        ? Colors.white
                        : (isDark ? Colors.white70 : AppColors.textMuted),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildModeToggle(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          _modeTab('Direct Date', !_useCalculation, isDark, () {
            setState(() => _useCalculation = false);
            widget.onExpiryChanged(_pickedExpiryDate);
          }),
          _modeTab('Calculate', _useCalculation, isDark, () {
            setState(() => _useCalculation = true);
            widget.onExpiryChanged(_calculatedDate);
          }),
        ],
      ),
    );
  }

  Widget _modeTab(
      String label, bool selected, bool isDark, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? (isDark ? AppColors.primary : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 4,
                    )
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected
                    ? (isDark ? Colors.white : AppColors.primary)
                    : AppColors.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDatePickerButton(
      {DateTime? date, required VoidCallback onTap, required bool isDark}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: date != null ? AppColors.primary : AppColors.borderLight,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_rounded,
              size: 18,
              color: date != null ? AppColors.primary : AppColors.textMuted,
            ),
            const SizedBox(width: 12),
            Text(
              date != null
                  ? AppDateUtils.formatDisplay(date)
                  : 'Select expiry date',
              style: TextStyle(
                fontSize: 15,
                color: date != null
                    ? (isDark ? Colors.white : AppColors.textDark)
                    : AppColors.textMuted,
                fontWeight:
                    date != null ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
            const Spacer(),
            Icon(Icons.chevron_right_rounded,
                color: AppColors.textLight, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationSelector(bool isDark) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AppStrings.durations.map((dur) {
        final selected = dur == _selectedDuration;
        return GestureDetector(
          onTap: () {
            setState(() => _selectedDuration = dur);
            _recalculate();
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.primary
                  : (isDark ? AppColors.surfaceDark : AppColors.surfaceLight),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.borderLight,
              ),
            ),
            child: Text(
              dur,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: selected
                    ? Colors.white
                    : (isDark ? Colors.white70 : AppColors.textMuted),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalculatedDateChip(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.accent.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_fix_high_rounded,
              color: AppColors.accent, size: 18),
          const SizedBox(width: 8),
          Text(
            'Calculated Expiry Date: ${AppDateUtils.formatDisplay(_calculatedDate!)}',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.accent,
            ),
          ),
        ],
      ),
    );
  }
}
