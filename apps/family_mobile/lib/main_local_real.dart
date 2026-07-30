import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:family_mobile/app/bootstrap/run_family_mobile.dart';

Future<void> main() async {
  await runFamilyMobile(
    ApFlavor.staging,
    runtimeConfigLoader: const ApCompileTimeConfigLoader(
      ApFlavor.staging,
      allowLoopbackHttp: true,
    ),
  );
}
