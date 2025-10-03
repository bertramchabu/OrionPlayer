import 'package:equatable/equatable.dart';
import '../../../shared/models/models.dart';
import 'music_library_event.dart';

abstract class MusicLibraryState extends Equatable {
  const MusicLibraryState();

  @override
  List<Object?> get props => [];
}

class MusicLibraryInitial extends MusicLibraryState {
  const MusicLibraryInitial();
}

class MusicLibraryLoading extends MusicLibraryState {
  const MusicLibraryLoading();
}

class MusicLibraryScanning extends MusicLibraryState {
  final int scannedCount;

  const MusicLibraryScanning(this.scannedCount);

  @override
  List<Object?> get props => [scannedCount];
}

class MusicLibraryLoaded extends MusicLibraryState {
  final List<Song> allSongs;
  final List<Song> displayedSongs;
  final List<Album> albums;
  final List<Song> recentlyAdded;
  final List<Song> favorites;
  final List<Song> recentlyPlayed;
  final List<Song> topPlayedWeekly;
  final Map<String, List<Song>> artistsMap;
  final Map<String, List<Song>> genresMap;
  final String? searchQuery;
  final String? selectedGenre;
  final String? selectedArtist;
  final SongSortType sortType;

  const MusicLibraryLoaded({
    required this.allSongs,
    required this.displayedSongs,
    required this.albums,
    required this.recentlyAdded,
    required this.favorites,
    required this.recentlyPlayed,
    required this.topPlayedWeekly,
    required this.artistsMap,
    required this.genresMap,
    this.searchQuery,
    this.selectedGenre,
    this.selectedArtist,
    this.sortType = SongSortType.titleAsc,
  });

  MusicLibraryLoaded copyWith({
    List<Song>? allSongs,
    List<Song>? displayedSongs,
    List<Album>? albums,
    List<Song>? recentlyAdded,
    List<Song>? favorites,
    List<Song>? recentlyPlayed,
    List<Song>? topPlayedWeekly,
    Map<String, List<Song>>? artistsMap,
    Map<String, List<Song>>? genresMap,
    String? searchQuery,
    String? selectedGenre,
    String? selectedArtist,
    SongSortType? sortType,
  }) {
    return MusicLibraryLoaded(
      allSongs: allSongs ?? this.allSongs,
      displayedSongs: displayedSongs ?? this.displayedSongs,
      albums: albums ?? this.albums,
      recentlyAdded: recentlyAdded ?? this.recentlyAdded,
      favorites: favorites ?? this.favorites,
      recentlyPlayed: recentlyPlayed ?? this.recentlyPlayed,
      topPlayedWeekly: topPlayedWeekly ?? this.topPlayedWeekly,
      artistsMap: artistsMap ?? this.artistsMap,
      genresMap: genresMap ?? this.genresMap,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedGenre: selectedGenre ?? this.selectedGenre,
      selectedArtist: selectedArtist ?? this.selectedArtist,
      sortType: sortType ?? this.sortType,
    );
  }

  @override
  List<Object?> get props => [
        allSongs,
        displayedSongs,
        albums,
        recentlyAdded,
        favorites,
        recentlyPlayed,
        topPlayedWeekly,
        artistsMap,
        genresMap,
        searchQuery,
        selectedGenre,
        selectedArtist,
        sortType,
      ];
}

class MusicLibraryError extends MusicLibraryState {
  final String message;

  const MusicLibraryError(this.message);

  @override
  List<Object?> get props => [message];
}
