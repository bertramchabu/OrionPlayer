import 'dart:async';
import 'package:just_audio/just_audio.dart' hide PlayerState;
import 'package:just_audio_background/just_audio_background.dart';
import 'package:audio_session/audio_session.dart';
import '../../shared/models/models.dart';
import '../database/database_helper.dart';

enum RepeatMode { off, one, all }

class AudioService {
  static final AudioService instance = AudioService._init();

  final AudioPlayer _player = AudioPlayer();
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<Song> _playlist = [];
  int _currentIndex = -1;
  RepeatMode _repeatMode = RepeatMode.off;
  bool _shuffleMode = false;
  List<int> _shuffleIndices = [];

  AudioService._init();

  // Getters
  AudioPlayer get player => _player;
  List<Song> get playlist => _playlist;
  int get currentIndex => _currentIndex;
  Song? get currentSong =>
      _currentIndex >= 0 && _currentIndex < _playlist.length
          ? _playlist[_currentIndex]
          : null;
  RepeatMode get repeatMode => _repeatMode;
  bool get shuffleMode => _shuffleMode;

  // Streams
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<bool> get playingStream => _player.playingStream;
  Stream<ProcessingState> get processingStateStream =>
      _player.processingStateStream;

  // Current position and duration
  Duration get position => _player.position;
  Duration? get duration => _player.duration;
  bool get isPlaying => _player.playing;

  Future<void> init() async {
    // Initialize audio session
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    // Listen to processing state changes
    _player.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        _onSongCompleted();
      }
    });

    // Handle audio interruptions
    session.interruptionEventStream.listen((event) {
      if (event.begin) {
        switch (event.type) {
          case AudioInterruptionType.duck:
            _player.setVolume(0.5);
            break;
          case AudioInterruptionType.pause:
          case AudioInterruptionType.unknown:
            _player.pause();
            break;
        }
      } else {
        switch (event.type) {
          case AudioInterruptionType.duck:
            _player.setVolume(1.0);
            break;
          case AudioInterruptionType.pause:
            _player.play();
            break;
          case AudioInterruptionType.unknown:
            break;
        }
      }
    });

    session.becomingNoisyEventStream.listen((_) {
      _player.pause();
    });
  }

  Future<void> setPlaylist(List<Song> songs, {int initialIndex = 0}) async {
    _playlist = songs;
    _currentIndex = initialIndex;

    if (_shuffleMode) {
      _generateShuffleIndices();
    }

    if (_playlist.isNotEmpty) {
      await _loadSong(_currentIndex);
    }
  }

  Future<void> playSong(Song song) async {
    final index = _playlist.indexWhere((s) => s.id == song.id);
    if (index >= 0) {
      await playSongAt(index);
    } else {
      await setPlaylist([song], initialIndex: 0);
      await play();
    }
  }

  Future<void> playSongAt(int index) async {
    if (index < 0 || index >= _playlist.length) return;

    _currentIndex = index;
    await _loadSong(index);
    await play();
  }

  Future<void> _loadSong(int index) async {
    if (index < 0 || index >= _playlist.length) return;

    final song = _playlist[index];

    try {
      await _player.setAudioSource(
        AudioSource.file(
          song.filePath,
          tag: MediaItem(
            id: song.id,
            title: song.title,
            artist: song.artist,
            album: song.album,
            duration: Duration(milliseconds: song.duration),
            artUri: song.albumArtPath != null
                ? Uri.file(song.albumArtPath!)
                : null,
          ),
        ),
      );
    } catch (e) {
      // Handle error loading audio source
      print('Error loading song: $e');
    }
  }

  Future<void> play() async {
    await _player.play();

    // Record play in database
    if (currentSong != null) {
      await _db.recordSongPlay(currentSong!.id);
    }
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await pause();
    } else {
      await play();
    }
  }

  Future<void> seekNext() async {
    if (_playlist.isEmpty) return;

    int nextIndex;

    if (_shuffleMode) {
      final currentShuffleIndex = _shuffleIndices.indexOf(_currentIndex);
      if (currentShuffleIndex < _shuffleIndices.length - 1) {
        nextIndex = _shuffleIndices[currentShuffleIndex + 1];
      } else if (_repeatMode == RepeatMode.all) {
        nextIndex = _shuffleIndices[0];
      } else {
        return;
      }
    } else {
      if (_currentIndex < _playlist.length - 1) {
        nextIndex = _currentIndex + 1;
      } else if (_repeatMode == RepeatMode.all) {
        nextIndex = 0;
      } else {
        return;
      }
    }

    await playSongAt(nextIndex);
  }

  Future<void> seekPrevious() async {
    if (_playlist.isEmpty) return;

    // If we're more than 3 seconds into the song, restart it
    if (_player.position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }

    int previousIndex;

    if (_shuffleMode) {
      final currentShuffleIndex = _shuffleIndices.indexOf(_currentIndex);
      if (currentShuffleIndex > 0) {
        previousIndex = _shuffleIndices[currentShuffleIndex - 1];
      } else if (_repeatMode == RepeatMode.all) {
        previousIndex = _shuffleIndices[_shuffleIndices.length - 1];
      } else {
        return;
      }
    } else {
      if (_currentIndex > 0) {
        previousIndex = _currentIndex - 1;
      } else if (_repeatMode == RepeatMode.all) {
        previousIndex = _playlist.length - 1;
      } else {
        return;
      }
    }

    await playSongAt(previousIndex);
  }

  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  void setRepeatMode(RepeatMode mode) {
    _repeatMode = mode;
  }

  void toggleRepeatMode() {
    switch (_repeatMode) {
      case RepeatMode.off:
        _repeatMode = RepeatMode.all;
        break;
      case RepeatMode.all:
        _repeatMode = RepeatMode.one;
        break;
      case RepeatMode.one:
        _repeatMode = RepeatMode.off;
        break;
    }
  }

  void toggleShuffle() {
    _shuffleMode = !_shuffleMode;
    if (_shuffleMode) {
      _generateShuffleIndices();
    }
  }

  void _generateShuffleIndices() {
    _shuffleIndices = List.generate(_playlist.length, (index) => index);
    _shuffleIndices.shuffle();

    // Ensure current song stays at current position
    if (_currentIndex >= 0) {
      final currentShuffleIndex = _shuffleIndices.indexOf(_currentIndex);
      if (currentShuffleIndex != 0) {
        _shuffleIndices[currentShuffleIndex] = _shuffleIndices[0];
        _shuffleIndices[0] = _currentIndex;
      }
    }
  }

  Future<void> _onSongCompleted() async {
    if (_repeatMode == RepeatMode.one) {
      await seek(Duration.zero);
      await play();
    } else {
      await seekNext();
    }
  }

  Future<void> setVolume(double volume) async {
    await _player.setVolume(volume.clamp(0.0, 1.0));
  }

  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed.clamp(0.25, 2.0));
  }

  Future<void> addToQueue(Song song) async {
    _playlist.add(song);
    if (_shuffleMode) {
      _shuffleIndices.add(_playlist.length - 1);
    }
  }

  Future<void> removeFromQueue(int index) async {
    if (index < 0 || index >= _playlist.length) return;

    _playlist.removeAt(index);

    if (_shuffleMode) {
      _shuffleIndices.remove(index);
      // Update indices greater than removed index
      for (var i = 0; i < _shuffleIndices.length; i++) {
        if (_shuffleIndices[i] > index) {
          _shuffleIndices[i]--;
        }
      }
    }

    if (index == _currentIndex) {
      if (_playlist.isNotEmpty) {
        await playSongAt(_currentIndex.clamp(0, _playlist.length - 1));
      } else {
        _currentIndex = -1;
        await _player.stop();
      }
    } else if (index < _currentIndex) {
      _currentIndex--;
    }
  }

  void clearQueue() {
    _playlist.clear();
    _shuffleIndices.clear();
    _currentIndex = -1;
  }

  Future<void> dispose() async {
    await _player.dispose();
  }
}
