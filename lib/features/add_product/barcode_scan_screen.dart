import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../core/constants/app_colors.dart';

class BarcodeScanScreen extends StatefulWidget {
  final void Function({required String name, String? category}) onProductFound;

  const BarcodeScanScreen({super.key, required this.onProductFound});

  @override
  State<BarcodeScanScreen> createState() => _BarcodeScanScreenState();
}

class _BarcodeScanScreenState extends State<BarcodeScanScreen> {
  final MobileScannerController _controller = MobileScannerController();
  bool _scanned = false;
  bool _loading = false;
  String? _statusMessage;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleBarcode(BarcodeCapture capture) async {
    if (_scanned || _loading) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    final code = barcode!.rawValue!;
    setState(() {
      _scanned = true;
      _loading = true;
      _statusMessage = 'Barcode detected: $code\nLooking up product...';
    });

    await _controller.stop();

    try {
      final result = await _lookupProduct(code);
      if (result != null) {
        widget.onProductFound(
          name: result['name'] ?? code,
          category: result['category'],
        );
      } else {
        // Offline or no result — use barcode as name, let user fill manually
        setState(() {
          _statusMessage = 'Product not found in database.\nUsing barcode: $code';
          _loading = false;
        });
        await Future.delayed(const Duration(seconds: 1));
        widget.onProductFound(name: code, category: null);
      }
    } catch (e) {
      // Network error — fall back gracefully
      setState(() {
        _statusMessage = 'Offline mode: barcode $code captured.\nEnter product details manually.';
        _loading = false;
      });
      await Future.delayed(const Duration(seconds: 2));
      widget.onProductFound(name: code, category: null);
    }
  }

  Future<Map<String, String?>?> _lookupProduct(String barcode) async {
    final url = Uri.parse(
        'https://world.openfoodfacts.org/api/v2/product/$barcode.json?fields=product_name,categories_tags');
    final response = await http.get(url).timeout(const Duration(seconds: 8));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (data['status'] == 1 && data['product'] != null) {
        final product = data['product'] as Map<String, dynamic>;
        final name = product['product_name'] as String?;
        final catTags =
            (product['categories_tags'] as List?)?.cast<String>() ?? [];
        final category = _mapCategory(catTags);
        return {'name': name, 'category': category};
      }
    }
    return null;
  }

  String? _mapCategory(List<String> tags) {
    for (final tag in tags) {
      final t = tag.toLowerCase();
      if (t.contains('food') || t.contains('beverage') || t.contains('drink')) {
        return 'Food & Beverages';
      }
      if (t.contains('medicine') || t.contains('drug') || t.contains('pharmaceutical')) {
        return 'Medicines';
      }
      if (t.contains('cosmetic') || t.contains('makeup')) return 'Cosmetics';
      if (t.contains('supplement') || t.contains('vitamin')) return 'Supplements';
      if (t.contains('skin')) return 'Skincare';
      if (t.contains('pet')) return 'Pet Food';
      if (t.contains('baby')) return 'Baby Products';
    }
    return null;
  }

  void _resetScan() {
    setState(() {
      _scanned = false;
      _loading = false;
      _statusMessage = null;
    });
    _controller.start();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Camera preview
        MobileScanner(
          controller: _controller,
          onDetect: _handleBarcode,
        ),

        // Overlay
        CustomPaint(
          painter: _ScanOverlayPainter(),
          child: const SizedBox.expand(),
        ),

        // Instructions / status
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black.withValues(alpha: 0.8), Colors.transparent],
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_loading)
                  const CircularProgressIndicator(color: Colors.white),
                if (_statusMessage != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _statusMessage!,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 14, height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                ] else
                  const Text(
                    'Point camera at a barcode or QR code',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                if (_scanned && !_loading) ...[
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _resetScan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.textDark,
                    ),
                    child: const Text('Scan Again'),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Torch toggle
        Positioned(
          top: 16,
          right: 16,
          child: IconButton(
            onPressed: () => _controller.toggleTorch(),
            icon: const Icon(Icons.flash_on_rounded, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: Colors.black38,
            ),
          ),
        ),
      ],
    );
  }
}

class _ScanOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const double boxSize = 260;
    final cx = size.width / 2;
    final cy = size.height / 2 - 40;
    final rect = Rect.fromCenter(
        center: Offset(cx, cy), width: boxSize, height: boxSize * 0.6);

    final bgPaint = Paint()..color = Colors.black.withValues(alpha: 0.5);
    final clearPaint = Paint()..blendMode = BlendMode.clear;
    final cornerPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(Offset.zero & size, bgPaint);
    canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)), clearPaint);
    canvas.restore();

    // Corners
    const len = 20.0;
    final corners = [
      [rect.topLeft, Offset(rect.left + len, rect.top), Offset(rect.left, rect.top + len)],
      [rect.topRight, Offset(rect.right - len, rect.top), Offset(rect.right, rect.top + len)],
      [rect.bottomLeft, Offset(rect.left + len, rect.bottom), Offset(rect.left, rect.bottom - len)],
      [rect.bottomRight, Offset(rect.right - len, rect.bottom), Offset(rect.right, rect.bottom - len)],
    ];
    for (final c in corners) {
      canvas.drawLine(c[0], c[1], cornerPaint);
      canvas.drawLine(c[0], c[2], cornerPaint);
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
