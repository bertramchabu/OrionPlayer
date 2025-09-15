import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'song.dart';

part 'playlist.g.dart';

@JsonSerializable()
class Playlist extends Equatable {
  const Playlist({
    required this.id,
    required this.name,
    required this.songs,
    this.description,
    this.coverImagePath,
    this.dateCreated,
    this.dateModified,
    this.isSystem = false,
  });

  final String id;
  final String name;
  final String? description;
  final List<Song> songs;
  final String? coverImagePath;
  final DateTime? dateCreated;
  final DateTime? dateModified;
  final bool isSystem; // For system playlists like Favorites, Recently Played, etc.

  // Factory constructor for JSON deserialization
  factory Playlist.fromJson(Map<String, dynamic> json) => _$PlaylistFromJson(json);

  // Method for JSON serialization
  Map<String, dynamic> toJson() => _$PlaylistToJson(this);

  // Helper methods
  int get songCount => songs.length;

  int get totalDuration => songs.fold(0, (sum, song) => sum + song.duration);

  String get formattedTotalDuration {
    final totalMinutes = totalDuration ~/ 60000;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  // Check if playlist contains a song
  bool containsSong(String songId) {
    return songs.any((song) => song.id == songId);
  }

  // Get song by ID
  Song? getSongById(String songId) {
    try {
      return songs.firstWhere((song) => song.id == songId);
    } catch (e) {
      return null;
    }
  }

  // Copy with method for immutability
  Playlist copyWith({
    String? id,
    String? name,
    String? description,
    List<Song>? songs,
    String? coverImagePath,
    DateTime? dateCreated,
    DateTime? dateModified,
    bool? isSystem,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      songs: songs ?? this.songs,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      dateCreated: dateCreated ?? this.dateCreated,
      dateModified: dateModified ?? this.dateModified,
      isSystem: isSystem ?? this.isSystem,
    );
  }

  // Add song to playlist
  Playlist addSong(Song song) {
    if (containsSong(song.id)) return this;
    
    final updatedSongs = List<Song>.from(songs)..add(song);
    return copyWith(
      songs: updatedSongs,
      dateModified: DateTime.now(),
    );
  }

  // Remove song from playlist
  Playlist removeSong(String songId) {
    final updatedSongs = songs.where((song) => song.id != songId).toList();
    return copyWith(
      songs: updatedSongs,
      dateModified: DateTime.now(),
    );
  }

  // Reorder songs in playlist
  Playlist reorderSongs(int oldIndex, int newIndex) {
    final updatedSongs = List<Song>.from(songs);
    final song = updatedSongs.removeAt(oldIndex);
    updatedSongs.insert(newIndex, song);
    
    return copyWith(
      songs: updatedSongs,
      dateModified: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        songs,
        coverImagePath,
        dateCreated,
        dateModified,
        isSystem,
      ];

  @override
  String toString() => 'Playlist(id: $id, name: $name, songCount: $songCount)';

  // System playlist factory constructors
  static Playlist favorites({List<Song> songs = const []}) {
    return Playlist(
      id: 'favorites',
      name: 'Favorites',
      songs: songs,
      isSystem: true,
      dateCreated: DateTime.now(),
    );
  }

  static Playlist recentlyPlayed({List<Song> songs = const []}) {
    return Playlist(
      id: 'recently_played',
      name: 'Recently Played',
      songs: songs,
      isSystem: true,
      dateCreated: DateTime.now(),
    );
  }

  static Playlist mostPlayed({List<Song> songs = const []}) {
    return Playlist(
      id: 'most_played',
      name: 'Most Played',
      songs: songs,
      isSystem: true,
      dateCreated: DateTime.now(),
    );
  }
}