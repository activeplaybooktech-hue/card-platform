import 'package:ap_scanner/ap_scanner.dart';
import 'package:test/test.dart';

void main() {
  test('mock scanner emits only supplied synthetic fixtures', () async {
    const CardRecognitionResult fixture = CardRecognitionResult(
      publicIdentifier: 'SYNTHETIC-PUBLIC-ID',
      confidence: 1,
    );
    final ScannerController controller = ScannerController(
      const MockCardScanner(<CardRecognitionResult>[fixture]),
    )..permissionState = ScannerPermissionState.granted;

    await expectLater(controller.start(), emits(fixture));
  });
}
