import 'package:ap_dynamic_player/ap_dynamic_player.dart';
import 'package:test/test.dart';

void main() {
  test('autoplay next is always disabled', () {
    expect(FoundationDynamicPlayer().autoplayNext, isFalse);
  });

  test('completion always enters mandatory handoff', () async {
    final FoundationDynamicPlayer player = FoundationDynamicPlayer();
    await player.prepare();
    await player.play();
    await player.complete();

    expect(player.state, ApDynamicPlayerState.handoffRequired);
  });
}
