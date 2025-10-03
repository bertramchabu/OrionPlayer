// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playlist.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Playlist _$PlaylistFromJson(Map<String, dynamic> json) => Playlist(
  id: json['id'] as String,
  name: json['name'] as String,
  songs: (json['songs'] as List<dynamic>)
      .map((e) => Song.fromJson(e as Map<String, dynamic>))
      .toList(),
  description: json['description'] as String?,
  coverImagePath: json['coverImagePath'] as String?,
  dateCreated: json['dateCreated'] == null
      ? null
      : DateTime.parse(json['dateCreated'] as String),
  dateModified: json['dateModified'] == null
      ? null
      : DateTime.parse(json['dateModified'] as String),
  isSystem: json['isSystem'] as bool? ?? false,
);

Map<String, dynamic> _$PlaylistToJson(Playlist instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'songs': instance.songs,
  'coverImagePath': instance.coverImagePath,
  'dateCreated': instance.dateCreated?.toIso8601String(),
  'dateModified': instance.dateModified?.toIso8601String(),
  'isSystem': instance.isSystem,
};
