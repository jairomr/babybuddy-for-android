import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:babybuddy_mobile/features/session/qr_scanner_screen.dart';

void main() {
  testWidgets(
    'camera adapter ignores empty frames and exposes localized permission error',
    (tester) async {
      final found = <String>[];
      final scanner =
          QrScannerScreen.cameraSurface(found.add, 'Camera access required')
              as MobileScanner;
      scanner.onDetect!(
        BarcodeCapture(
          barcodes: [
            const Barcode(),
            const Barcode(rawValue: ''),
            const Barcode(rawValue: 'first'),
            const Barcode(rawValue: 'second'),
          ],
        ),
      );
      expect(found, ['first']);
      scanner.onDetect!(BarcodeCapture(barcodes: []));
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => scanner.errorBuilder!(
              context,
              MobileScannerException(
                errorCode: MobileScannerErrorCode.permissionDenied,
              ),
            ),
          ),
        ),
      );
      expect(find.text('Camera access required'), findsOneWidget);
    },
  );
}
