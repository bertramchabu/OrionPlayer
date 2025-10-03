import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/audio_service.dart';
import 'player_event.dart';
import 'player_state.dart';

class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  final AudioService _audioService;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _durationSubscription;
  StreamSubscription? _playingSubscription;

  PlayerBloc({required AudioService audioService})
      : _audioService = audioService,
        super(const PlayerInitial()) {
    on<InitializePlayer>(_onInitializePlayer);
    on<PlaySong>(_onPlaySong);
    on<PlayPlaylist>(_onPlayPlaylist);
    on<TogglePlayPause>(_onTogglePlayPause);
    on<PlayPressed>(_onPlayPressed);
    on<PausePressed>(_onPausePressed);
    on<NextSong>(_onNextSong);
    on<PreviousSong>(_onPreviousSong);
    on<SeekTo>(_onSeekTo);
    on<ToggleRepeat>(_onToggleRepeat);
    on<ToggleShuffle>(_onToggleShuffle);
    on<SetVolume>(_onSetVolume);
    on<AddToQueue>(_onAddToQueue);
    on<RemoveFromQueue>(_onRemoveFromQueue);
    on<ClearQueue>(_onClearQueue);
  }

  Future<void> _onInitializePlayer(
    InitializePlayer event,
    Emitter<PlayerState> emit,
  ) async {
    _setupListeners();

    emit(PlayerLoaded(
      currentSong: _audioService.currentSong,
      queue: _audioService.playlist,
      currentIndex: _audioService.currentIndex,
      isPlaying: _audioService.isPlaying,
      position: _audioService.position,
      duration: _audioService.duration ?? Duration.zero,
      repeatMode: _audioService.repeatMode,
      shuffleMode: _audioService.shuffleMode,
      volume: 1.0,
    ));
  }

  void _setupListeners() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playingSubscription?.cancel();

    _positionSubscription = _audioService.positionStream.listen((position) {
      if (state is PlayerLoaded) {
        final currentState = state as PlayerLoaded;
        emit(currentState.copyWith(position: position));
      }
    });

    _durationSubscription = _audioService.durationStream.listen((duration) {
      if (state is PlayerLoaded && duration != null) {
        final currentState = state as PlayerLoaded;
        emit(currentState.copyWith(duration: duration));
      }
    });

    _playingSubscription = _audioService.playingStream.listen((isPlaying) {
      if (state is PlayerLoaded) {
        final currentState = state as PlayerLoaded;
        emit(currentState.copyWith(isPlaying: isPlaying));
      }
    });
  }

  Future<void> _onPlaySong(
    PlaySong event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      final playlist = event.playlist ?? [event.song];
      await _audioService.setPlaylist(playlist);
      await _audioService.play();

      if (state is PlayerLoaded) {
        final currentState = state as PlayerLoaded;
        emit(currentState.copyWith(
          currentSong: event.song,
          queue: playlist,
          currentIndex: 0,
          isPlaying: true,
        ));
      }
    } catch (e) {
      emit(PlayerError('Failed to play song: ${e.toString()}'));
    }
  }

  Future<void> _onPlayPlaylist(
    PlayPlaylist event,
    Emitter<PlayerState> emit,
  ) async {
    try {
      await _audioService.setPlaylist(
        event.playlist,
        initialIndex: event.initialIndex,
      );
      await _audioService.play();

      if (state is PlayerLoaded) {
        final currentState = state as PlayerLoaded;
        emit(currentState.copyWith(
          currentSong: event.playlist[event.initialIndex],
          queue: event.playlist,
          currentIndex: event.initialIndex,
          isPlaying: true,
        ));
      }
    } catch (e) {
      emit(PlayerError('Failed to play playlist: ${e.toString()}'));
    }
  }

  Future<void> _onTogglePlayPause(
    TogglePlayPause event,
    Emitter<PlayerState> emit,
  ) async {
    await _audioService.togglePlayPause();
  }

  Future<void> _onPlayPressed(
    PlayPressed event,
    Emitter<PlayerState> emit,
  ) async {
    await _audioService.play();
  }

  Future<void> _onPausePressed(
    PausePressed event,
    Emitter<PlayerState> emit,
  ) async {
    await _audioService.pause();
  }

  Future<void> _onNextSong(
    NextSong event,
    Emitter<PlayerState> emit,
  ) async {
    await _audioService.seekNext();

    if (state is PlayerLoaded) {
      final currentState = state as PlayerLoaded;
      emit(currentState.copyWith(
        currentSong: _audioService.currentSong,
        currentIndex: _audioService.currentIndex,
      ));
    }
  }

  Future<void> _onPreviousSong(
    PreviousSong event,
    Emitter<PlayerState> emit,
  ) async {
    await _audioService.seekPrevious();

    if (state is PlayerLoaded) {
      final currentState = state as PlayerLoaded;
      emit(currentState.copyWith(
        currentSong: _audioService.currentSong,
        currentIndex: _audioService.currentIndex,
      ));
    }
  }

  Future<void> _onSeekTo(
    SeekTo event,
    Emitter<PlayerState> emit,
  ) async {
    await _audioService.seek(event.position);
  }

  Future<void> _onToggleRepeat(
    ToggleRepeat event,
    Emitter<PlayerState> emit,
  ) async {
    _audioService.toggleRepeatMode();

    if (state is PlayerLoaded) {
      final currentState = state as PlayerLoaded;
      emit(currentState.copyWith(repeatMode: _audioService.repeatMode));
    }
  }

  Future<void> _onToggleShuffle(
    ToggleShuffle event,
    Emitter<PlayerState> emit,
  ) async {
    _audioService.toggleShuffle();

    if (state is PlayerLoaded) {
      final currentState = state as PlayerLoaded;
      emit(currentState.copyWith(shuffleMode: _audioService.shuffleMode));
    }
  }

  Future<void> _onSetVolume(
    SetVolume event,
    Emitter<PlayerState> emit,
  ) async {
    await _audioService.setVolume(event.volume);

    if (state is PlayerLoaded) {
      final currentState = state as PlayerLoaded;
      emit(currentState.copyWith(volume: event.volume));
    }
  }

  Future<void> _onAddToQueue(
    AddToQueue event,
    Emitter<PlayerState> emit,
  ) async {
    await _audioService.addToQueue(event.song);

    if (state is PlayerLoaded) {
      final currentState = state as PlayerLoaded;
      emit(currentState.copyWith(queue: _audioService.playlist));
    }
  }

  Future<void> _onRemoveFromQueue(
    RemoveFromQueue event,
    Emitter<PlayerState> emit,
  ) async {
    await _audioService.removeFromQueue(event.index);

    if (state is PlayerLoaded) {
      final currentState = state as PlayerLoaded;
      emit(currentState.copyWith(
        queue: _audioService.playlist,
        currentIndex: _audioService.currentIndex,
        currentSong: _audioService.currentSong,
      ));
    }
  }

  Future<void> _onClearQueue(
    ClearQueue event,
    Emitter<PlayerState> emit,
  ) async {
    _audioService.clearQueue();

    if (state is PlayerLoaded) {
      final currentState = state as PlayerLoaded;
      emit(currentState.copyWith(
        queue: [],
        currentIndex: -1,
        currentSong: null,
        isPlaying: false,
      ));
    }
  }

  @override
  Future<void> close() {
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _playingSubscription?.cancel();
    return super.close();
  }
}
