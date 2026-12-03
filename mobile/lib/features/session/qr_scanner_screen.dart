import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../l10n/app_localizations.dart';

typedef ScanSurface =
    Widget Function(ValueChanged<String> onCode, String errorLabel);

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key, this.surface = cameraSurface});
  final ScanSurface surface;

  static Widget cameraSurface(ValueChanged<String> onCode, String errorLabel) =>
      MobileScanner(
        onDetect: (capture) {
          for (final barcode in capture.barcodes) {
            final value = barcode.rawValue;
            if (value != null && value.isNotEmpty) {
              onCode(value);
              break;
            }
          }
        },
        errorBuilder: (context, error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(errorLabel, textAlign: TextAlign.center),
          ),
        ),
      );

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  bool handled = false;
  void detected(String code) {
    if (handled || !mounted) return;
    handled = true;
    Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.scanConnectionQr)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(l.scanConnectionHint),
          ),
          Expanded(child: widget.surface(detected, l.cameraUnavailable)),
        ],
      ),
    );
  }
}
