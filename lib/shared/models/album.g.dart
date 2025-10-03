// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Album _$AlbumFromJson(Map<String, dynamic> json) => Album(
  id: json['id'] as String,
  name: json['name'] as String,
  artist: json['artist'] as String,
  songs: (json['songs'] as List<dynamic>)
      .map((e) => Song.fromJson(e as Map<String, dynamic>))
      .toList(),
  coverImagePath: json['coverImagePath'] as String?,
  year: (json['year'] as num?)?.toInt(),
  genre: json['genre'] as String?,
);

Map<String, dynamic> _$AlbumToJson(Album instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'artist': instance.artist,
  'songs': instance.songs,
  'coverImagePath': instance.coverImagePath,
  'year': instance.year,
  'genre': instance.genre,
};
