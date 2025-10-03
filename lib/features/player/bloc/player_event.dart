import 'package:equatable/equatable.dart';
import '../../../shared/models/models.dart';

abstract class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object?> get props => [];
}

class InitializePlayer extends PlayerEvent {
  const InitializePlayer();
}

class PlaySong extends PlayerEvent {
  final Song song;
  final List<Song>? playlist;

  const PlaySong(this.song, {this.playlist});

  @override
  List<Object?> get props => [song, playlist];
}

class PlayPlaylist extends PlayerEvent {
  final List<Song> playlist;
  final int initialIndex;

  const PlayPlaylist(this.playlist, {this.initialIndex = 0});

  @override
  List<Object?> get props => [playlist, initialIndex];
}

class TogglePlayPause extends PlayerEvent {
  const TogglePlayPause();
}

class PlayPressed extends PlayerEvent {
  const PlayPressed();
}

class PausePressed extends PlayerEvent {
  const PausePressed();
}

class NextSong extends PlayerEvent {
  const NextSong();
}

class PreviousSong extends PlayerEvent {
  const PreviousSong();
}

class SeekTo extends PlayerEvent {
  final Duration position;

  const SeekTo(this.position);

  @override
  List<Object?> get props => [position];
}

class ToggleRepeat extends PlayerEvent {
  const ToggleRepeat();
}

class ToggleShuffle extends PlayerEvent {
  const ToggleShuffle();
}

class SetVolume extends PlayerEvent {
  final double volume;

  const SetVolume(this.volume);

  @override
  List<Object?> get props => [volume];
}

class AddToQueue extends PlayerEvent {
  final Song song;

  const AddToQueue(this.song);

  @override
  List<Object?> get props => [song];
}

class RemoveFromQueue extends PlayerEvent {
  final int index;

  const RemoveFromQueue(this.index);

  @override
  List<Object?> get props => [index];
}

class ClearQueue extends PlayerEvent {
  const ClearQueue();
}
