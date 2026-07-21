import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ownership_entitlement_visual_batch_a/main.dart';

const _viewports = <String, Size>{
  '390x844': Size(390, 844),
  '360x800': Size(360, 800),
  '430x932': Size(430, 932),
  '1024x1366': Size(1024, 1366),
};

Future<void> _loadSegoeUi() async {
  final textLoader = FontLoader('Segoe UI')
    ..addFont(rootBundle.load('.render-assets/segoeui.ttf'));
  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await Future.wait([textLoader.load(), iconLoader.load()]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'render deterministic Visual Batch A artboards',
    (tester) async {
      // ignore: avoid_print
      print('Renderer starting');
      if (Platform.environment['OE_SKIP_FONT'] != '1') {
        await _loadSegoeUi();
      }
      // ignore: avoid_print
      print('Font stage complete');
      final repositoryPath = Platform.environment['OE_REPO_ROOT'];
      if (repositoryPath == null || repositoryPath.isEmpty) {
        throw StateError('OE_REPO_ROOT is required for deterministic output.');
      }
      final repositoryRoot = Directory(repositoryPath);
      final screenFilter = Platform.environment['OE_SCREEN'];
      final stateFilter = Platform.environment['OE_STATE'];
      final viewportFilter = Platform.environment['OE_VIEWPORT'];
      final scenarios = batchAScenarios
          .where(
            (scenario) =>
                (screenFilter == null || scenario.screenId == screenFilter) &&
                (stateFilter == null || scenario.stateId == stateFilter),
          )
          .toList(growable: false);
      final viewports = _viewports.entries
          .where(
            (viewport) =>
                viewportFilter == null || viewport.key == viewportFilter,
          )
          .toList(growable: false);
      if (viewports.length != 1) {
        throw StateError('Exactly one OE_VIEWPORT is required per render run.');
      }
      if (scenarios.isEmpty) {
        throw StateError('The requested render filter has no scenario.');
      }
      final singleArtboard = Platform.environment['OE_SINGLE'] == '1';
      if (singleArtboard && scenarios.length != 1) {
        throw StateError(
          'OE_SINGLE requires exactly one screen/state scenario.',
        );
      }
      final viewport = viewports.single;
      final columns = scenarios.length < 8 ? scenarios.length : 8;
      final rows = (scenarios.length / columns).ceil();
      final sheetSize = Size(
        viewport.value.width * columns,
        viewport.value.height * rows,
      );
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = sheetSize;
      final sheetKey = GlobalKey();

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: sheetKey,
            child: SizedBox(
              width: sheetSize.width,
              height: sheetSize.height,
              child: Wrap(
                children: [
                  for (final scenario in scenarios)
                    SizedBox(
                      width: viewport.value.width,
                      height: viewport.value.height,
                      child: MaterialApp(
                        debugShowCheckedModeBanner: false,
                        home: BatchAScreen(scenario: scenario),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 120));
      final boundary =
          sheetKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final sheetDirectory = Directory(
        '${repositoryRoot.path}/prototypes/ownership-entitlement/build/render-sheets',
      )..createSync(recursive: true);
      final suffix = singleArtboard
          ? '-${scenarios.single.screenId}-${scenarios.single.stateId}'
          : '';
      final sheetFile = File(
        '${sheetDirectory.path}/${viewport.key}$suffix.png',
      );
      sheetFile.writeAsBytesSync(data!.buffer.asUint8List(), flush: true);
      // ignore: avoid_print
      print('Rendered sheet ${viewport.key}: ${scenarios.length} artboards');
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      // ignore: avoid_print
      print('Renderer complete');
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
