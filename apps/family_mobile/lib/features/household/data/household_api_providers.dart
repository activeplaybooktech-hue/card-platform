import 'package:ap_networking/ap_networking.dart';
import 'package:ap_runtime_config/ap_runtime_config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final Provider<ApRuntimeConfigLoader> householdRuntimeConfigLoaderProvider =
    Provider<ApRuntimeConfigLoader>(
      (Ref ref) => const ApCompileTimeConfigLoader(ApFlavor.prod),
    );

/// Authenticated-session composition seam shared by Household commands.
///
/// The production Identity boundary must override this provider with the
/// current opaque credential. Commands fail closed before transport otherwise.
final Provider<ApBearerTokenProvider> householdBearerTokenProvider =
    Provider<ApBearerTokenProvider>(
      (Ref ref) => const UnavailableApBearerTokenProvider(),
    );
