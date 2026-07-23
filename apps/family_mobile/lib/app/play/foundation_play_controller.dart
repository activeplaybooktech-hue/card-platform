import 'package:ap_dynamic_player/ap_dynamic_player.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum FoundationPlayViewState { ready, playing, handoffRequired }

final NotifierProvider<FoundationPlayController, FoundationPlayViewState>
foundationPlayControllerProvider =
    NotifierProvider<FoundationPlayController, FoundationPlayViewState>(
      FoundationPlayController.new,
    );

final class FoundationPlayController extends Notifier<FoundationPlayViewState> {
  late final ApDynamicPlayer _player;

  @override
  FoundationPlayViewState build() {
    _player = FoundationDynamicPlayer();
    return FoundationPlayViewState.ready;
  }

  Future<void> startMoment() async {
    await _player.prepare();
    await _player.play();
    state = FoundationPlayViewState.playing;
    await _player.complete();
    state = FoundationPlayViewState.handoffRequired;
  }
}
