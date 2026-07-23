import 'dart:convert';
import 'dart:io';

import 'package:family_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Vietnamese and English catalogues have the same semantic keys', () {
    final Map<String, Object?> vi =
        jsonDecode(File('lib/l10n/app_vi.arb').readAsStringSync())
            as Map<String, Object?>;
    final Map<String, Object?> en =
        jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
            as Map<String, Object?>;
    final Set<String> viKeys = vi.keys
        .where((String key) => !key.startsWith('@'))
        .toSet();
    final Set<String> enKeys = en.keys
        .where((String key) => !key.startsWith('@'))
        .toSet();

    expect(enKeys, viKeys);
  });

  test('Vietnamese copy preserves diacritics and plural parameters', () async {
    final AppLocalizations copy = await AppLocalizations.delegate.load(
      const Locale('vi'),
    );

    expect(copy.vietnameseSampleBody, contains('hươu cao cổ'));
    expect(copy.vietnameseSampleBody, contains('kỳ diệu'));
    expect(copy.pluralCards(0), 'Chưa có thẻ');
    expect(copy.pluralCards(1), 'Có 1 thẻ');
    expect(copy.pluralCards(12), 'Có 12 thẻ');
  });

  testWidgets('Vietnamese long text remains available at 2x text scale', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('vi'),
        home: Builder(
          builder: (BuildContext context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(2)),
            child: Text(
              AppLocalizations.of(context).offlineWithoutCacheMessage,
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('không có kết nối mạng'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
