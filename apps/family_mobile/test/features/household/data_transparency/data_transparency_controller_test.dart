import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/data_transparency/application/data_transparency_controller.dart';
import 'package:family_mobile/features/household/data_transparency/domain/data_transparency.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('starts with a side-effect-free explanation state', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(dataTransparencyControllerProvider).screenState,
      isA<ApScreenInitial<DataTransparencyContent>>(),
    );
  });

  test(
    'opening choices first shows confirmation without recording consent',
    () {
      final ProviderContainer container = ProviderContainer();
      addTearDown(container.dispose);
      final DataTransparencyController controller = container.read(
        dataTransparencyControllerProvider.notifier,
      );

      controller.showConfirmation();

      final ApScreenState<DataTransparencyContent> state = container
          .read(dataTransparencyControllerProvider)
          .screenState;
      expect(state, isA<ApScreenContent<DataTransparencyContent>>());
      expect(
        (state as ApScreenContent<DataTransparencyContent>).value,
        isA<DataTransparencyConfirmation>(),
      );
    },
  );

  test('approved content can be shown without adding a write boundary', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final DataTransparencyController controller = container.read(
      dataTransparencyControllerProvider.notifier,
    );

    controller.showReady();

    final ApScreenState<DataTransparencyContent> state = container
        .read(dataTransparencyControllerProvider)
        .screenState;
    expect(
      (state as ApScreenContent<DataTransparencyContent>).value,
      isA<DataTransparencyReady>(),
    );
  });

  test('missing detailed choices fail closed until OD-043 is resolved', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final DataTransparencyController controller = container.read(
      dataTransparencyControllerProvider.notifier,
    );

    controller.showUnavailable();

    expect(
      container.read(dataTransparencyControllerProvider).screenState,
      isA<ApScreenBlockingError<DataTransparencyContent>>(),
    );
  });

  test('retry and begin return to the deterministic opening state', () {
    final ProviderContainer container = ProviderContainer();
    addTearDown(container.dispose);
    final DataTransparencyController controller = container.read(
      dataTransparencyControllerProvider.notifier,
    )..showUnavailable();

    controller.retry();
    expect(
      container.read(dataTransparencyControllerProvider).screenState,
      isA<ApScreenInitial<DataTransparencyContent>>(),
    );

    controller.showConfirmation();
    controller.begin();
    expect(
      container.read(dataTransparencyControllerProvider).screenState,
      isA<ApScreenInitial<DataTransparencyContent>>(),
    );
  });
}
