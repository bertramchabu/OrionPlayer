import 'package:equatable/equatable.dart';
import 'song.dart';

enum PlaybackMode {
  sequential,
  repeat,
  repeatOne,
  shuffle,
}

enum PlayerStatus {
  stopped,
  playing,
  paused,
  buffering,
  loading,
  error,
}

class PlayerState extends Equatable {
  const PlayerState({
    this.currentSong,
    this.playlist = const [],
    this.currentIndex = 0,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.status = PlayerStatus.stopped,
    this.playbackMode = PlaybackMode.sequential,
    this.volume = 1.0,
    this.isBuffering = false,
    this.shuffledIndices = const [],
    this.shuffleIndex = 0,
  });

  final Song? currentSong;
  final List<Song> playlist;
  final int currentIndex;
  final Duration position;
  final Duration duration;
  final PlayerStatus status;
  final PlaybackMode playbackMode;
  final double volume;
  final bool isBuffering;
  final List<int> shuffledIndices; // For shuffle mode
  final int shuffleIndex; // Current position in shuffled indices

  // Computed properties
  bool get isPlaying => status == PlayerStatus.playing;
  bool get isPaused => status == PlayerStatus.paused;
  bool get isStopped => status == PlayerStatus.stopped;
  bool get hasNext => _hasNext();
  bool get hasPrevious => _hasPrevious();
  bool get isEmpty => playlist.isEmpty;
  bool get isNotEmpty => playlist.isNotEmpty;
  
  double get progress {
    if (duration == Duration.zero) return 0.0;
    return position.inMilliseconds / duration.inMilliseconds;
  }

  String get formattedPosition {
    final minutes = position.inMinutes;
    final seconds = position.inSeconds % 60;
    return '${minutes.toString().padLeft(1, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get formattedDuration {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(1, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Helper methods for navigation logic
  bool _hasNext() {
    if (isEmpty) return false;
    
    switch (playbackMode) {
      case PlaybackMode.repeat:
      case PlaybackMode.repeatOne:
        return true;
      case PlaybackMode.shuffle:
        return shuffleIndex < shuffledIndices.length - 1;
      case PlaybackMode.sequential:
        return currentIndex < playlist.length - 1;
    }
  }

  bool _hasPrevious() {
    if (isEmpty) return false;
    
    switch (playbackMode) {
      case PlaybackMode.repeat:
      case PlaybackMode.repeatOne:
        return true;
      case PlaybackMode.shuffle:
        return shuffleIndex > 0;
      case PlaybackMode.sequential:
        return currentIndex > 0;
    }
  }

  // Get next song index based on playback mode
  int? getNextIndex() {
    if (!hasNext) return null;

    switch (playbackMode) {
      case PlaybackMode.sequential:
        return currentIndex + 1;
      case PlaybackMode.repeat:
        return currentIndex + 1 < playlist.length ? currentIndex + 1 : 0;
      case PlaybackMode.repeatOne:
        return currentIndex;
      case PlaybackMode.shuffle:
        return shuffledIndices[shuffleIndex + 1];
    }
  }

  // Get previous song index based on playback mode
  int? getPreviousIndex() {
    if (!hasPrevious) return null;

    switch (playbackMode) {
      case PlaybackMode.sequential:
        return currentIndex - 1;
      case PlaybackMode.repeat:
        return currentIndex - 1 >= 0 ? currentIndex - 1 : playlist.length - 1;
      case PlaybackMode.repeatOne:
        return currentIndex;
      case PlaybackMode.shuffle:
        return shuffledIndices[shuffleIndex - 1];
    }
  }

  // Copy with method
  PlayerState copyWith({
    Song? currentSong,
    List<Song>? playlist,
    int? currentIndex,
    Duration? position,
    Duration? duration,
    PlayerStatus? status,
    PlaybackMode? playbackMode,
    double? volume,
    bool? isBuffering,
    List<int>? shuffledIndices,
    int? shuffleIndex,
  }) {
    return PlayerState(
      currentSong: currentSong ?? this.currentSong,
      playlist: playlist ?? this.playlist,
      currentIndex: currentIndex ?? this.currentIndex,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      status: status ?? this.status,
      playbackMode: playbackMode ?? this.playbackMode,
      volume: volume ?? this.volume,
      isBuffering: isBuffering ?? this.isBuffering,
      shuffledIndices: shuffledIndices ?? this.shuffledIndices,
      shuffleIndex: shuffleIndex ?? this.shuffleIndex,
    );
  }

  @override
  List<Object?> get props => [
        currentSong,
        playlist,
        currentIndex,
        position,
        duration,
        status,
        playbackMode,
        volume,
        isBuffering,
        shuffledIndices,
        shuffleIndex,
      ];

  @override
  String toString() => 'PlayerState('
      'song: ${currentSong?.title}, '
      'status: $status, '
      'position: $formattedPosition, '
      'duration: $formattedDuration, '
      'mode: $playbackMode'
      ')';
}