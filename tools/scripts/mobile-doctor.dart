import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final File manifest = File('toolchain.json');
  if (!manifest.existsSync()) {
    stderr.writeln('Missing toolchain.json');
    exitCode = 1;
    return;
  }
  final Object? decoded = jsonDecode(await manifest.readAsString());
  if (decoded is! Map<String, Object?>) {
    stderr.writeln('Invalid toolchain.json');
    exitCode = 1;
    return;
  }

  final Map<String, Object?> toolchain = decoded;
  final List<(String, List<String>, String?)> checks =
      <(String, List<String>, String?)>[
        ('git', <String>['--version'], null),
        ('flutter', <String>['--version'], toolchain['flutter'] as String),
        ('dart', <String>['--version'], toolchain['dart'] as String),
        ('java', <String>['-version'], toolchain['java'] as String),
        ('adb', <String>['devices', '-l'], null),
      ];
  var failed = false;
  for (final (
        String executable,
        List<String> arguments,
        String? expectedVersion,
      )
      in checks) {
    try {
      final ProcessResult result = await Process.run(
        executable,
        arguments,
        runInShell: Platform.isWindows,
      ).timeout(const Duration(seconds: 30));
      final String output = '${result.stdout}\n${result.stderr}';
      final bool versionMatches =
          expectedVersion == null || output.contains(expectedVersion);
      final bool passed = result.exitCode == 0 && versionMatches;
      stdout.writeln(
        '$executable: ${passed ? 'OK' : 'FAILED'}'
        '${expectedVersion == null ? '' : ' (expected $expectedVersion)'}',
      );
      failed = failed || !passed;
    } catch (error) {
      stderr.writeln('$executable: FAILED ($error)');
      failed = true;
    }
  }

  for (final String path in <String>[
    'pubspec.yaml',
    'pubspec.lock',
    'apps/family_mobile/pubspec.yaml',
    'apps/family_mobile/lib/l10n/app_vi.arb',
    'apps/family_mobile/lib/l10n/app_en.arb',
    'design/tokens/active-playbook.tokens.json',
    'design/fonts/FONT_ASSET_REQUIRED.md',
    'design/fonts/FONT_LICENSES.md',
  ]) {
    final bool exists = File(path).existsSync();
    stdout.writeln('$path: ${exists ? 'OK' : 'MISSING'}');
    failed = failed || !exists;
  }

  final String workspace = await File('pubspec.yaml').readAsString();
  for (final String member in <String>[
    'apps/family_mobile',
    'packages/dart/ap_runtime_config',
    'packages/dart/ap_feature_flags',
    'packages/dart/ap_security',
  ]) {
    final bool registered = workspace.contains(member);
    stdout.writeln('workspace $member: ${registered ? 'OK' : 'MISSING'}');
    failed = failed || !registered;
  }
  exitCode = failed ? 1 : 0;
}
