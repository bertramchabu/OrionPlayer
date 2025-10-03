import 'dart:io';
import 'package:flutter_media_metadata/flutter_media_metadata.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../shared/models/models.dart';
import '../database/database_helper.dart';

class FileScannerService {
  static final FileScannerService instance = FileScannerService._init();
  final DatabaseHelper _db = DatabaseHelper.instance;

  FileScannerService._init();

  // Supported audio formats
  final List<String> _supportedFormats = [
    'mp3',
    'm4a',
    'aac',
    'wav',
    'flac',
    'ogg',
    'opus',
    'wma',
  ];

  Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      final androidVersion = await _getAndroidVersion();

      if (androidVersion >= 33) {
        // Android 13+ (API 33+) - Request READ_MEDIA_AUDIO
        final status = await Permission.audio.request();
        return status.isGranted;
      } else {
        // Android 12 and below - Request READ_EXTERNAL_STORAGE
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    } else if (Platform.isIOS) {
      // iOS doesn't need special permissions for app documents
      return true;
    }
    return false;
  }

  Future<int> _getAndroidVersion() async {
    // In a real app, you'd use device_info_plus package
    // For simplicity, assuming Android 13+
    return 33;
  }

  Future<List<Song>> scanForAudioFiles() async {
    final hasPermission = await requestPermissions();
    if (!hasPermission) {
      throw Exception('Storage permission denied');
    }

    final songs = <Song>[];
    final directories = await _getAudioDirectories();

    for (final directory in directories) {
      if (await directory.exists()) {
        await _scanDirectory(directory, songs);
      }
    }

    // Save songs to database
    if (songs.isNotEmpty) {
      await _db.insertSongs(songs);
    }

    return songs;
  }

  Future<List<Directory>> _getAudioDirectories() async {
    final directories = <Directory>[];

    if (Platform.isAndroid) {
      // Common music directories on Android
      directories.addAll([
        Directory('/storage/emulated/0/Music'),
        Directory('/storage/emulated/0/Download'),
        Directory('/storage/emulated/0/Podcasts'),
        Directory('/storage/emulated/0/Audiobooks'),
      ]);

      // Add external storage directories
      final externalDirs = await getExternalStorageDirectories();
      if (externalDirs != null) {
        directories.addAll(externalDirs);
      }
    } else if (Platform.isIOS) {
      // iOS app documents directory
      final appDocDir = await getApplicationDocumentsDirectory();
      directories.add(Directory('${appDocDir.path}/Music'));
    }

    return directories;
  }

  Future<void> _scanDirectory(Directory directory, List<Song> songs) async {
    try {
      await for (final entity in directory.list(recursive: true)) {
        if (entity is File && _isAudioFile(entity.path)) {
          final song = await _createSongFromFile(entity);
          if (song != null) {
            songs.add(song);
          }
        }
      }
    } catch (e) {
      print('Error scanning directory ${directory.path}: $e');
    }
  }

  bool _isAudioFile(String path) {
    final extension = path.split('.').last.toLowerCase();
    return _supportedFormats.contains(extension);
  }

  Future<Song?> _createSongFromFile(File file) async {
    try {
      final metadata = await MetadataRetriever.fromFile(file);
      final stats = await file.stat();

      // Generate unique ID from file path
      final id = file.path.hashCode.toString();

      return Song(
        id: id,
        title: metadata.trackName?.isNotEmpty == true
            ? metadata.trackName!
            : _getFileNameWithoutExtension(file.path),
        artist: metadata.trackArtistNames?.isNotEmpty == true
            ? metadata.trackArtistNames!.first
            : 'Unknown Artist',
        album: metadata.albumName?.isNotEmpty == true
            ? metadata.albumName!
            : 'Unknown Album',
        duration: metadata.trackDuration ?? 0,
        filePath: file.path,
        albumArtPath: null, // Album art is Uint8List, not a path - would need to be saved as file
        genre: metadata.genre,
        year: metadata.year,
        trackNumber: metadata.trackNumber,
        size: stats.size,
        dateAdded: stats.modified,
        dateModified: stats.modified,
        isFavorite: false,
        playCount: 0,
      );
    } catch (e) {
      print('Error creating song from file ${file.path}: $e');
      return null;
    }
  }

  String _getFileNameWithoutExtension(String path) {
    return path.split('/').last.split('.').first;
  }

  Future<void> rescanLibrary() async {
    // Clear existing songs and rescan
    await _db.clearAllData();
    await scanForAudioFiles();
  }

  Future<Song?> addSingleFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists() || !_isAudioFile(filePath)) {
      return null;
    }

    final song = await _createSongFromFile(file);
    if (song != null) {
      await _db.insertSong(song);
    }
    return song;
  }

  Future<List<Album>> getAlbums() async {
    final songs = await _db.getAllSongs();
    final albumsMap = <String, List<Song>>{};

    for (final song in songs) {
      final key = '${song.album}_${song.artist}';
      albumsMap.putIfAbsent(key, () => []).add(song);
    }

    final albums = <Album>[];
    for (final entry in albumsMap.entries) {
      final songs = entry.value;
      if (songs.isNotEmpty) {
        albums.add(Album.fromSongs(
          albumName: songs.first.album,
          artistName: songs.first.artist,
          songs: songs,
          coverImagePath: songs.first.albumArtPath,
          year: songs.first.year,
          genre: songs.first.genre,
        ));
      }
    }

    albums.sort((a, b) => a.name.compareTo(b.name));
    return albums;
  }

  Future<Map<String, List<Song>>> getArtistsWithSongs() async {
    final songs = await _db.getAllSongs();
    final artistsMap = <String, List<Song>>{};

    for (final song in songs) {
      artistsMap.putIfAbsent(song.artist, () => []).add(song);
    }

    return artistsMap;
  }

  Future<Map<String, List<Song>>> getGenresWithSongs() async {
    final songs = await _db.getAllSongs();
    final genresMap = <String, List<Song>>{};

    for (final song in songs) {
      final genre = song.genre ?? 'Unknown';
      genresMap.putIfAbsent(genre, () => []).add(song);
    }

    return genresMap;
  }
}
