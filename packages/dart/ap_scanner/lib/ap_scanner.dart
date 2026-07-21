import 'package:ap_foundation/ap_foundation.dart';

enum ScannerPermissionState { unknown, required, granted, denied }

final class CardRecognitionResult {
  const CardRecognitionResult({
    required this.publicIdentifier,
    required this.confidence,
  });

  final String publicIdentifier;
  final double confidence;
}

abstract interface class CardScanner {
  Stream<CardRecognitionResult> scan();
  Future<void> stop();
}

final class ScannerController {
  ScannerController(this.scanner);

  final CardScanner scanner;
  ScannerPermissionState permissionState = ScannerPermissionState.unknown;

  Stream<CardRecognitionResult> start() {
    if (permissionState != ScannerPermissionState.granted) {
      return Stream<CardRecognitionResult>.error(
        const ApFailure(
          code: ApErrorCode.authorization,
          message: 'Scanner permission is required.',
        ),
      );
    }
    return scanner.scan();
  }
}

final class MockCardScanner implements CardScanner {
  const MockCardScanner(this.fixtures);

  final List<CardRecognitionResult> fixtures;

  @override
  Stream<CardRecognitionResult> scan() =>
      Stream<CardRecognitionResult>.fromIterable(fixtures);

  @override
  Future<void> stop() async {}
}
