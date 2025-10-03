import 'package:equatable/equatable.dart';
import '../../../shared/models/models.dart';
import '../../../core/services/audio_service.dart';

abstract class PlayerState extends Equatable {
  const PlayerState();

  @override
  List<Object?> get props => [];
}

class PlayerInitial extends PlayerState {
  const PlayerInitial();
}

class PlayerLoaded extends PlayerState {
  final Song? currentSong;
  final List<Song> queue;
  final int currentIndex;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final RepeatMode repeatMode;
  final bool shuffleMode;
  final double volume;

  const PlayerLoaded({
    this.currentSong,
    required this.queue,
    required this.currentIndex,
    required this.isPlaying,
    required this.position,
    required this.duration,
    required this.repeatMode,
    required this.shuffleMode,
    required this.volume,
  });

  PlayerLoaded copyWith({
    Song? currentSong,
    List<Song>? queue,
    int? currentIndex,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    RepeatMode? repeatMode,
    bool? shuffleMode,
    double? volume,
  }) {
    return PlayerLoaded(
      currentSong: currentSong ?? this.currentSong,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      repeatMode: repeatMode ?? this.repeatMode,
      shuffleMode: shuffleMode ?? this.shuffleMode,
      volume: volume ?? this.volume,
    );
  }

  @override
  List<Object?> get props => [
        currentSong,
        queue,
        currentIndex,
        isPlaying,
        position,
        duration,
        repeatMode,
        shuffleMode,
        volume,
      ];
}

class PlayerError extends PlayerState {
  final String message;

  const PlayerError(this.message);

  @override
  List<Object?> get props => [message];
}
