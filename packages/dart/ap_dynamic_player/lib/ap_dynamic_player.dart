enum ApDynamicPlayerState {
  idle,
  preparing,
  ready,
  playing,
  paused,
  completed,
  failed,
  fallbackActive,
  handoffRequired,
}

abstract interface class ApDynamicPlayer {
  ApDynamicPlayerState get state;
  bool get autoplayNext;
  Future<void> prepare();
  Future<void> play();
  Future<void> pause();
  Future<void> complete();
}

final class FoundationDynamicPlayer implements ApDynamicPlayer {
  ApDynamicPlayerState _state = ApDynamicPlayerState.idle;

  @override
  ApDynamicPlayerState get state => _state;

  @override
  bool get autoplayNext => false;

  @override
  Future<void> prepare() async {
    _state = ApDynamicPlayerState.preparing;
    _state = ApDynamicPlayerState.ready;
  }

  @override
  Future<void> play() async {
    if (_state != ApDynamicPlayerState.ready &&
        _state != ApDynamicPlayerState.paused) {
      throw StateError('Player must be ready or paused before play.');
    }
    _state = ApDynamicPlayerState.playing;
  }

  @override
  Future<void> pause() async {
    if (_state != ApDynamicPlayerState.playing) {
      throw StateError('Only a playing experience can be paused.');
    }
    _state = ApDynamicPlayerState.paused;
  }

  @override
  Future<void> complete() async {
    if (_state != ApDynamicPlayerState.playing) {
      throw StateError('Only a playing experience can complete.');
    }
    _state = ApDynamicPlayerState.completed;
    _state = ApDynamicPlayerState.handoffRequired;
  }
}
