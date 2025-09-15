import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'song.dart';

part 'album.g.dart';

@JsonSerializable()
class Album extends Equatable {
  const Album({
    required this.id,
    required this.name,
    required this.artist,
    required this.songs,
    this.coverImagePath,
    this.year,
    this.genre,
  });

  final String id;
  final String name;
  final String artist;
  final List<Song> songs;
  final String? coverImagePath;
  final int? year;
  final String? genre;

  // Factory constructor for JSON deserialization
  factory Album.fromJson(Map<String, dynamic> json) => _$AlbumFromJson(json);

  // Method for JSON serialization
  Map<String, dynamic> toJson() => _$AlbumToJson(this);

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

  // Get songs sorted by track number
  List<Song> get sortedSongs {
    final sortedList = List<Song>.from(songs);
    sortedList.sort((a, b) {
      final aTrack = a.trackNumber ?? 0;
      final bTrack = b.trackNumber ?? 0;
      if (aTrack == 0 && bTrack == 0) {
        return a.title.compareTo(b.title);
      }
      if (aTrack == 0) return 1;
      if (bTrack == 0) return -1;
      return aTrack.compareTo(bTrack);
    });
    return sortedList;
  }

  // Check if album contains a song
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
  Album copyWith({
    String? id,
    String? name,
    String? artist,
    List<Song>? songs,
    String? coverImagePath,
    int? year,
    String? genre,
  }) {
    return Album(
      id: id ?? this.id,
      name: name ?? this.name,
      artist: artist ?? this.artist,
      songs: songs ?? this.songs,
      coverImagePath: coverImagePath ?? this.coverImagePath,
      year: year ?? this.year,
      genre: genre ?? this.genre,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        artist,
        songs,
        coverImagePath,
        year,
        genre,
      ];

  @override
  String toString() => 'Album(id: $id, name: $name, artist: $artist, songCount: $songCount)';

  // Factory constructor to create album from songs
  static Album fromSongs({
    required String albumName,
    required String artistName,
    required List<Song> songs,
    String? coverImagePath,
    int? year,
    String? genre,
  }) {
    // Generate album ID from album name and artist
    final id = '${albumName.toLowerCase().replaceAll(' ', '_')}_${artistName.toLowerCase().replaceAll(' ', '_')}';
    
    return Album(
      id: id,
      name: albumName,
      artist: artistName,
      songs: songs,
      coverImagePath: coverImagePath,
      year: year,
      genre: genre,
    );
  }
}