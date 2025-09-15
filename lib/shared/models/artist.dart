import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import 'song.dart';
import 'album.dart';

part 'artist.g.dart';

@JsonSerializable()
class Artist extends Equatable {
  const Artist({
    required this.id,
    required this.name,
    required this.songs,
    this.imageUrl,
    this.bio,
    this.genre,
  });

  final String id;
  final String name;
  final List<Song> songs;
  final String? imageUrl;
  final String? bio;
  final String? genre;

  // Factory constructor for JSON deserialization
  factory Artist.fromJson(Map<String, dynamic> json) => _$ArtistFromJson(json);

  // Method for JSON serialization
  Map<String, dynamic> toJson() => _$ArtistToJson(this);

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

  // Get albums by this artist
  List<Album> get albums {
    final albumMap = <String, List<Song>>{};
    
    // Group songs by album
    for (final song in songs) {
      final albumKey = song.album;
      if (albumMap.containsKey(albumKey)) {
        albumMap[albumKey]!.add(song);
      } else {
        albumMap[albumKey] = [song];
      }
    }

    // Create Album objects
    return albumMap.entries.map((entry) {
      final albumName = entry.key;
      final albumSongs = entry.value;
      
      return Album.fromSongs(
        albumName: albumName,
        artistName: name,
        songs: albumSongs,
        year: albumSongs.first.year,
        genre: albumSongs.first.genre,
        coverImagePath: albumSongs.first.albumArtPath,
      );
    }).toList();
  }

  int get albumCount => albums.length;

  // Get popular songs (most played)
  List<Song> get popularSongs {
    final sortedSongs = List<Song>.from(songs);
    sortedSongs.sort((a, b) => b.playCount.compareTo(a.playCount));
    return sortedSongs.take(10).toList();
  }

  // Check if artist has a song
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
  Artist copyWith({
    String? id,
    String? name,
    List<Song>? songs,
    String? imageUrl,
    String? bio,
    String? genre,
  }) {
    return Artist(
      id: id ?? this.id,
      name: name ?? this.name,
      songs: songs ?? this.songs,
      imageUrl: imageUrl ?? this.imageUrl,
      bio: bio ?? this.bio,
      genre: genre ?? this.genre,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        songs,
        imageUrl,
        bio,
        genre,
      ];

  @override
  String toString() => 'Artist(id: $id, name: $name, songCount: $songCount, albumCount: $albumCount)';

  // Factory constructor to create artist from songs
  static Artist fromSongs({
    required String artistName,
    required List<Song> songs,
    String? imageUrl,
    String? bio,
    String? genre,
  }) {
    // Generate artist ID from name
    final id = artistName.toLowerCase().replaceAll(' ', '_');
    
    return Artist(
      id: id,
      name: artistName,
      songs: songs,
      imageUrl: imageUrl,
      bio: bio,
      genre: genre,
    );
  }
}