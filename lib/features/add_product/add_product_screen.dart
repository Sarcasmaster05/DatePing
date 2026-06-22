import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/models/product.dart';
import '../../providers/product_provider.dart';
import '../../providers/settings_provider.dart';
import 'barcode_scan_screen.dart';
import 'camera_ocr_screen.dart';
import 'widgets/manual_entry_form.dart';

class AddProductScreen extends StatefulWidget {
  final Product? existingProduct;

  const AddProductScreen({super.key, this.existingProduct});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  bool _isSaving = false;

  // Pre-filled data (from barcode or OCR)
  String? _prefillName;
  String? _prefillCategory;
  DateTime? _prefillMfgDate;
  DateTime? _prefillExpiryDate;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    // Pre-fill from existing product for edit mode
    if (widget.existingProduct != null) {
      final p = widget.existingProduct!;
      _prefillName = p.name;
      _prefillCategory = p.category;
      _prefillMfgDate = p.manufacturingDate;
      _prefillExpiryDate = p.expiryDate;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _save({
    required String name,
    required String category,
    DateTime? mfgDate,
    required String expiryType,
    required DateTime expiryDate,
    String? notes,
  }) async {
    setState(() => _isSaving = true);
    try {
      final settings = context.read<SettingsProvider>();
      final provider = context.read<ProductProvider>();

      final product = Product(
        id: widget.existingProduct?.id,
        name: name,
        category: category,
        manufacturingDate: mfgDate,
        expiryType: expiryType,
        expiryDate: expiryDate,
        notes: notes,
        createdAt: widget.existingProduct?.createdAt ?? DateTime.now(),
      );

      if (widget.existingProduct != null) {
        await provider.updateProduct(
          product,
          notify30d: settings.notify30d,
          notify7d: settings.notify7d,
          notify0d: settings.notify0d,
        );
      } else {
        await provider.addProduct(
          product,
          notify30d: settings.notify30d,
          notify7d: settings.notify7d,
          notify0d: settings.notify0d,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.existingProduct != null
                ? AppStrings.productUpdated
                : AppStrings.productSaved),
            backgroundColor: AppColors.safe,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        );
        Navigator.pop(context);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingProduct != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Product' : 'Add Product'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textMuted,
          indicatorColor: AppColors.primary,
          dividerColor: Colors.transparent,
          tabs: const [
            Tab(icon: Icon(Icons.edit_note_rounded), text: 'Manual'),
            Tab(icon: Icon(Icons.qr_code_scanner_rounded), text: 'Barcode'),
            Tab(icon: Icon(Icons.camera_alt_rounded), text: 'Camera OCR'),
          ],
        ),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.primary),
              ),
            ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Manual
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ManualEntryForm(
              initialName: _prefillName,
              initialCategory: _prefillCategory,
              initialMfgDate: _prefillMfgDate,
              initialExpiryType: widget.existingProduct?.expiryType,
              initialExpiryDate: _prefillExpiryDate,
              initialNotes: widget.existingProduct?.notes,
              onSave: _save,
            ),
          ),

          // Tab 2: Barcode
          BarcodeScanScreen(
            onProductFound: ({
              required String name,
              String? category,
            }) {
              setState(() {
                _prefillName = name;
                _prefillCategory = category;
              });
              _tabController.animateTo(0);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Product found: $name. Fill in expiry details.'),
                  backgroundColor: AppColors.accent,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),

          // Tab 3: Camera OCR
          CameraOCRScreen(
            onExtracted: ({
              String? name,
              DateTime? mfgDate,
              DateTime? expiryDate,
            }) {
              setState(() {
                if (name != null) _prefillName = name;
                if (mfgDate != null) _prefillMfgDate = mfgDate;
                if (expiryDate != null) _prefillExpiryDate = expiryDate;
              });
              _tabController.animateTo(0);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Info extracted! Please review and correct if needed.'),
                  backgroundColor: AppColors.accent,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
