import 'package:ap_foundation/ap_foundation.dart';
import 'package:family_mobile/features/household/data_transparency/domain/data_transparency.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final class DataTransparencyModel {
  const DataTransparencyModel({required this.screenState});

  factory DataTransparencyModel.initial() => const DataTransparencyModel(
    screenState: ApScreenInitial<DataTransparencyContent>(),
  );

  final ApScreenState<DataTransparencyContent> screenState;
}

final NotifierProvider<DataTransparencyController, DataTransparencyModel>
dataTransparencyControllerProvider =
    NotifierProvider<DataTransparencyController, DataTransparencyModel>(
      DataTransparencyController.new,
    );

final class DataTransparencyController extends Notifier<DataTransparencyModel> {
  @override
  DataTransparencyModel build() => DataTransparencyModel.initial();

  void begin() {
    state = DataTransparencyModel.initial();
  }

  void showReady() {
    state = const DataTransparencyModel(
      screenState: ApScreenContent<DataTransparencyContent>(
        DataTransparencyReady(),
      ),
    );
  }

  void showConfirmation() {
    state = const DataTransparencyModel(
      screenState: ApScreenContent<DataTransparencyContent>(
        DataTransparencyConfirmation(),
      ),
    );
  }

  void showUnavailable() {
    state = const DataTransparencyModel(
      screenState: ApScreenBlockingError<DataTransparencyContent>(
        ApFailure(
          code: ApErrorCode.unavailable,
          message: 'data-transparency-detailed-choices-unavailable',
        ),
      ),
    );
  }

  void retry() {
    state = DataTransparencyModel.initial();
  }
}
