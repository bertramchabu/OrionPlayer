import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'song.g.dart';

@JsonSerializable()
class Song extends Equatable {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.duration,
    required this.filePath,
    this.albumArtPath,
    this.genre,
    this.year,
    this.trackNumber,
    this.size,
    this.dateAdded,
    this.dateModified,
    this.isFavorite = false,
    this.playCount = 0,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final int duration; // Duration in milliseconds
  final String filePath;
  final String? albumArtPath;
  final String? genre;
  final int? year;
  final int? trackNumber;
  final int? size; // File size in bytes
  final DateTime? dateAdded;
  final DateTime? dateModified;
  final bool isFavorite;
  final int playCount;

  // Factory constructor for JSON deserialization
  factory Song.fromJson(Map<String, dynamic> json) => _$SongFromJson(json);

  // Method for JSON serialization
  Map<String, dynamic> toJson() => _$SongToJson(this);

  // Helper method to get formatted duration
  String get formattedDuration {
    final minutes = (duration ~/ 60000);
    final seconds = ((duration % 60000) ~/ 1000);
    return '${minutes.toString().padLeft(1, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // Helper method to get file extension
  String get fileExtension {
    return filePath.split('.').last.toLowerCase();
  }

  // Helper method to get file name without extension
  String get fileName {
    return filePath.split('/').last.split('.').first;
  }

  // Copy with method for immutability
  Song copyWith({
    String? id,
    String? title,
    String? artist,
    String? album,
    int? duration,
    String? filePath,
    String? albumArtPath,
    String? genre,
    int? year,
    int? trackNumber,
    int? size,
    DateTime? dateAdded,
    DateTime? dateModified,
    bool? isFavorite,
    int? playCount,
  }) {
    return Song(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      duration: duration ?? this.duration,
      filePath: filePath ?? this.filePath,
      albumArtPath: albumArtPath ?? this.albumArtPath,
      genre: genre ?? this.genre,
      year: year ?? this.year,
      trackNumber: trackNumber ?? this.trackNumber,
      size: size ?? this.size,
      dateAdded: dateAdded ?? this.dateAdded,
      dateModified: dateModified ?? this.dateModified,
      isFavorite: isFavorite ?? this.isFavorite,
      playCount: playCount ?? this.playCount,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        artist,
        album,
        duration,
        filePath,
        albumArtPath,
        genre,
        year,
        trackNumber,
        size,
        dateAdded,
        dateModified,
        isFavorite,
        playCount,
      ];

  @override
  String toString() => 'Song(id: $id, title: $title, artist: $artist, album: $album)';
}