import 'package:equatable/equatable.dart';

abstract class MusicLibraryEvent extends Equatable {
  const MusicLibraryEvent();

  @override
  List<Object?> get props => [];
}

class LoadLibrary extends MusicLibraryEvent {
  const LoadLibrary();
}

class ScanForAudioFiles extends MusicLibraryEvent {
  const ScanForAudioFiles();
}

class RefreshLibrary extends MusicLibraryEvent {
  const RefreshLibrary();
}

class AddSongToFavorites extends MusicLibraryEvent {
  final String songId;

  const AddSongToFavorites(this.songId);

  @override
  List<Object?> get props => [songId];
}

class RemoveSongFromFavorites extends MusicLibraryEvent {
  final String songId;

  const RemoveSongFromFavorites(this.songId);

  @override
  List<Object?> get props => [songId];
}

class SearchSongs extends MusicLibraryEvent {
  final String query;

  const SearchSongs(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterByGenre extends MusicLibraryEvent {
  final String? genre;

  const FilterByGenre(this.genre);

  @override
  List<Object?> get props => [genre];
}

class FilterByArtist extends MusicLibraryEvent {
  final String? artist;

  const FilterByArtist(this.artist);

  @override
  List<Object?> get props => [artist];
}

class SortSongs extends MusicLibraryEvent {
  final SongSortType sortType;

  const SortSongs(this.sortType);

  @override
  List<Object?> get props => [sortType];
}

enum SongSortType {
  titleAsc,
  titleDesc,
  artistAsc,
  artistDesc,
  albumAsc,
  albumDesc,
  dateAddedAsc,
  dateAddedDesc,
  durationAsc,
  durationDesc,
}
