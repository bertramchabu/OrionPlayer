import 'dart:async';
import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';
import '../../shared/models/models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('orion_player.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final dbFilePath = path.join(dbPath, filePath);

    return await openDatabase(
      dbFilePath,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Songs table
    await db.execute('''
      CREATE TABLE songs (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        artist TEXT NOT NULL,
        album TEXT NOT NULL,
        duration INTEGER NOT NULL,
        filePath TEXT NOT NULL UNIQUE,
        albumArtPath TEXT,
        genre TEXT,
        year INTEGER,
        trackNumber INTEGER,
        size INTEGER,
        dateAdded TEXT,
        dateModified TEXT,
        isFavorite INTEGER NOT NULL DEFAULT 0,
        playCount INTEGER NOT NULL DEFAULT 0,
        lastPlayed TEXT
      )
    ''');

    // Playlists table
    await db.execute('''
      CREATE TABLE playlists (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        coverImagePath TEXT,
        dateCreated TEXT NOT NULL,
        dateModified TEXT,
        isSystem INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Playlist songs junction table
    await db.execute('''
      CREATE TABLE playlist_songs (
        playlistId TEXT NOT NULL,
        songId TEXT NOT NULL,
        position INTEGER NOT NULL,
        PRIMARY KEY (playlistId, songId),
        FOREIGN KEY (playlistId) REFERENCES playlists (id) ON DELETE CASCADE,
        FOREIGN KEY (songId) REFERENCES songs (id) ON DELETE CASCADE
      )
    ''');

    // Play history table for tracking weekly stats
    await db.execute('''
      CREATE TABLE play_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        songId TEXT NOT NULL,
        playedAt TEXT NOT NULL,
        FOREIGN KEY (songId) REFERENCES songs (id) ON DELETE CASCADE
      )
    ''');

    // Create indexes for better query performance
    await db.execute('CREATE INDEX idx_songs_dateAdded ON songs(dateAdded)');
    await db.execute('CREATE INDEX idx_songs_playCount ON songs(playCount)');
    await db.execute('CREATE INDEX idx_songs_lastPlayed ON songs(lastPlayed)');
    await db.execute('CREATE INDEX idx_play_history_playedAt ON play_history(playedAt)');
    await db.execute('CREATE INDEX idx_play_history_songId ON play_history(songId)');
  }

  // Song operations
  Future<void> insertSong(Song song) async {
    final db = await database;
    await db.insert(
      'songs',
      _songToMap(song),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> insertSongs(List<Song> songs) async {
    final db = await database;
    final batch = db.batch();
    for (final song in songs) {
      batch.insert(
        'songs',
        _songToMap(song),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<List<Song>> getAllSongs() async {
    final db = await database;
    final result = await db.query('songs', orderBy: 'title ASC');
    return result.map((map) => _songFromMap(map)).toList();
  }

  Future<Song?> getSongById(String id) async {
    final db = await database;
    final result = await db.query(
      'songs',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;
    return _songFromMap(result.first);
  }

  Future<List<Song>> getRecentlyAddedSongs({int limit = 20}) async {
    final db = await database;
    final result = await db.query(
      'songs',
      orderBy: 'dateAdded DESC',
      limit: limit,
    );
    return result.map((map) => _songFromMap(map)).toList();
  }

  Future<List<Song>> getFavoriteSongs() async {
    final db = await database;
    final result = await db.query(
      'songs',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'title ASC',
    );
    return result.map((map) => _songFromMap(map)).toList();
  }

  Future<List<Song>> getRecentlyPlayedSongs({int limit = 50}) async {
    final db = await database;
    final result = await db.query(
      'songs',
      where: 'lastPlayed IS NOT NULL',
      orderBy: 'lastPlayed DESC',
      limit: limit,
    );
    return result.map((map) => _songFromMap(map)).toList();
  }

  Future<List<Song>> getTopPlayedSongsWeekly({int limit = 100}) async {
    final db = await database;
    final oneWeekAgo = DateTime.now().subtract(const Duration(days: 7)).toIso8601String();

    final result = await db.rawQuery('''
      SELECT s.*, COUNT(ph.id) as weeklyPlays
      FROM songs s
      INNER JOIN play_history ph ON s.id = ph.songId
      WHERE ph.playedAt >= ?
      GROUP BY s.id
      ORDER BY weeklyPlays DESC, s.title ASC
      LIMIT ?
    ''', [oneWeekAgo, limit]);

    return result.map((map) => _songFromMap(map)).toList();
  }

  Future<void> updateSong(Song song) async {
    final db = await database;
    await db.update(
      'songs',
      _songToMap(song),
      where: 'id = ?',
      whereArgs: [song.id],
    );
  }

  Future<void> toggleFavorite(String songId) async {
    final db = await database;
    final song = await getSongById(songId);
    if (song == null) return;

    await db.update(
      'songs',
      {'isFavorite': song.isFavorite ? 0 : 1},
      where: 'id = ?',
      whereArgs: [songId],
    );
  }

  Future<void> recordSongPlay(String songId) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    // Update song play count and last played
    await db.rawUpdate('''
      UPDATE songs
      SET playCount = playCount + 1, lastPlayed = ?
      WHERE id = ?
    ''', [now, songId]);

    // Add to play history
    await db.insert('play_history', {
      'songId': songId,
      'playedAt': now,
    });
  }

  Future<void> deleteSong(String id) async {
    final db = await database;
    await db.delete(
      'songs',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Playlist operations
  Future<void> createPlaylist(Playlist playlist) async {
    final db = await database;
    await db.insert('playlists', _playlistToMap(playlist));

    // Insert playlist songs
    if (playlist.songs.isNotEmpty) {
      final batch = db.batch();
      for (var i = 0; i < playlist.songs.length; i++) {
        batch.insert('playlist_songs', {
          'playlistId': playlist.id,
          'songId': playlist.songs[i].id,
          'position': i,
        });
      }
      await batch.commit(noResult: true);
    }
  }

  Future<List<Playlist>> getAllPlaylists() async {
    final db = await database;
    final result = await db.query('playlists', orderBy: 'dateCreated DESC');

    final playlists = <Playlist>[];
    for (final map in result) {
      final songs = await _getPlaylistSongs(map['id'] as String);
      playlists.add(_playlistFromMap(map, songs));
    }
    return playlists;
  }

  Future<Playlist?> getPlaylistById(String id) async {
    final db = await database;
    final result = await db.query(
      'playlists',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isEmpty) return null;

    final songs = await _getPlaylistSongs(id);
    return _playlistFromMap(result.first, songs);
  }

  Future<List<Song>> _getPlaylistSongs(String playlistId) async {
    final db = await database;
    final result = await db.rawQuery('''
      SELECT s.* FROM songs s
      INNER JOIN playlist_songs ps ON s.id = ps.songId
      WHERE ps.playlistId = ?
      ORDER BY ps.position ASC
    ''', [playlistId]);

    return result.map((map) => _songFromMap(map)).toList();
  }

  Future<void> addSongToPlaylist(String playlistId, String songId) async {
    final db = await database;

    // Get current max position
    final result = await db.rawQuery('''
      SELECT MAX(position) as maxPos FROM playlist_songs
      WHERE playlistId = ?
    ''', [playlistId]);

    final maxPos = (result.first['maxPos'] as int?) ?? -1;

    await db.insert('playlist_songs', {
      'playlistId': playlistId,
      'songId': songId,
      'position': maxPos + 1,
    });

    // Update playlist modified date
    await db.update(
      'playlists',
      {'dateModified': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [playlistId],
    );
  }

  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    final db = await database;
    await db.delete(
      'playlist_songs',
      where: 'playlistId = ? AND songId = ?',
      whereArgs: [playlistId, songId],
    );

    // Update playlist modified date
    await db.update(
      'playlists',
      {'dateModified': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [playlistId],
    );
  }

  Future<void> deletePlaylist(String id) async {
    final db = await database;
    await db.delete(
      'playlists',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Helper methods
  Map<String, dynamic> _songToMap(Song song) {
    return {
      'id': song.id,
      'title': song.title,
      'artist': song.artist,
      'album': song.album,
      'duration': song.duration,
      'filePath': song.filePath,
      'albumArtPath': song.albumArtPath,
      'genre': song.genre,
      'year': song.year,
      'trackNumber': song.trackNumber,
      'size': song.size,
      'dateAdded': song.dateAdded?.toIso8601String(),
      'dateModified': song.dateModified?.toIso8601String(),
      'isFavorite': song.isFavorite ? 1 : 0,
      'playCount': song.playCount,
    };
  }

  Song _songFromMap(Map<String, dynamic> map) {
    return Song(
      id: map['id'] as String,
      title: map['title'] as String,
      artist: map['artist'] as String,
      album: map['album'] as String,
      duration: map['duration'] as int,
      filePath: map['filePath'] as String,
      albumArtPath: map['albumArtPath'] as String?,
      genre: map['genre'] as String?,
      year: map['year'] as int?,
      trackNumber: map['trackNumber'] as int?,
      size: map['size'] as int?,
      dateAdded: map['dateAdded'] != null
          ? DateTime.parse(map['dateAdded'] as String)
          : null,
      dateModified: map['dateModified'] != null
          ? DateTime.parse(map['dateModified'] as String)
          : null,
      isFavorite: (map['isFavorite'] as int) == 1,
      playCount: map['playCount'] as int,
    );
  }

  Map<String, dynamic> _playlistToMap(Playlist playlist) {
    return {
      'id': playlist.id,
      'name': playlist.name,
      'description': playlist.description,
      'coverImagePath': playlist.coverImagePath,
      'dateCreated': playlist.dateCreated?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'dateModified': playlist.dateModified?.toIso8601String(),
      'isSystem': playlist.isSystem ? 1 : 0,
    };
  }

  Playlist _playlistFromMap(Map<String, dynamic> map, List<Song> songs) {
    return Playlist(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      songs: songs,
      coverImagePath: map['coverImagePath'] as String?,
      dateCreated: map['dateCreated'] != null
          ? DateTime.parse(map['dateCreated'] as String)
          : null,
      dateModified: map['dateModified'] != null
          ? DateTime.parse(map['dateModified'] as String)
          : null,
      isSystem: (map['isSystem'] as int) == 1,
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('songs');
    await db.delete('playlists');
    await db.delete('playlist_songs');
    await db.delete('play_history');
  }
}
