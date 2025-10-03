// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'song.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Song _$SongFromJson(Map<String, dynamic> json) => Song(
  id: json['id'] as String,
  title: json['title'] as String,
  artist: json['artist'] as String,
  album: json['album'] as String,
  duration: (json['duration'] as num).toInt(),
  filePath: json['filePath'] as String,
  albumArtPath: json['albumArtPath'] as String?,
  genre: json['genre'] as String?,
  year: (json['year'] as num?)?.toInt(),
  trackNumber: (json['trackNumber'] as num?)?.toInt(),
  size: (json['size'] as num?)?.toInt(),
  dateAdded: json['dateAdded'] == null
      ? null
      : DateTime.parse(json['dateAdded'] as String),
  dateModified: json['dateModified'] == null
      ? null
      : DateTime.parse(json['dateModified'] as String),
  isFavorite: json['isFavorite'] as bool? ?? false,
  playCount: (json['playCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$SongToJson(Song instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'artist': instance.artist,
  'album': instance.album,
  'duration': instance.duration,
  'filePath': instance.filePath,
  'albumArtPath': instance.albumArtPath,
  'genre': instance.genre,
  'year': instance.year,
  'trackNumber': instance.trackNumber,
  'size': instance.size,
  'dateAdded': instance.dateAdded?.toIso8601String(),
  'dateModified': instance.dateModified?.toIso8601String(),
  'isFavorite': instance.isFavorite,
  'playCount': instance.playCount,
};
