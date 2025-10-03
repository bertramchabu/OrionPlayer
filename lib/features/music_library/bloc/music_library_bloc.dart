import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/services/file_scanner_service.dart';
import '../../../shared/models/models.dart';
import 'music_library_event.dart';
import 'music_library_state.dart';

class MusicLibraryBloc extends Bloc<MusicLibraryEvent, MusicLibraryState> {
  final DatabaseHelper _db;
  final FileScannerService _scanner;

  MusicLibraryBloc({
    required DatabaseHelper db,
    required FileScannerService scanner,
  })  : _db = db,
        _scanner = scanner,
        super(const MusicLibraryInitial()) {
    on<LoadLibrary>(_onLoadLibrary);
    on<ScanForAudioFiles>(_onScanForAudioFiles);
    on<RefreshLibrary>(_onRefreshLibrary);
    on<AddSongToFavorites>(_onAddSongToFavorites);
    on<RemoveSongFromFavorites>(_onRemoveSongFromFavorites);
    on<SearchSongs>(_onSearchSongs);
    on<FilterByGenre>(_onFilterByGenre);
    on<FilterByArtist>(_onFilterByArtist);
    on<SortSongs>(_onSortSongs);
  }

  Future<void> _onLoadLibrary(
    LoadLibrary event,
    Emitter<MusicLibraryState> emit,
  ) async {
    emit(const MusicLibraryLoading());

    try {
      final allSongs = await _db.getAllSongs();

      if (allSongs.isEmpty) {
        // No songs found, trigger scan
        add(const ScanForAudioFiles());
        return;
      }

      await _emitLoadedState(emit, allSongs: allSongs);
    } catch (e) {
      emit(MusicLibraryError('Failed to load library: ${e.toString()}'));
    }
  }

  Future<void> _onScanForAudioFiles(
    ScanForAudioFiles event,
    Emitter<MusicLibraryState> emit,
  ) async {
    emit(const MusicLibraryScanning(0));

    try {
      final scannedSongs = await _scanner.scanForAudioFiles();

      if (scannedSongs.isEmpty) {
        emit(const MusicLibraryError(
            'No audio files found. Please add music to your device.'));
        return;
      }

      final allSongs = await _db.getAllSongs();
      await _emitLoadedState(emit, allSongs: allSongs);
    } catch (e) {
      emit(MusicLibraryError('Failed to scan files: ${e.toString()}'));
    }
  }

  Future<void> _onRefreshLibrary(
    RefreshLibrary event,
    Emitter<MusicLibraryState> emit,
  ) async {
    emit(const MusicLibraryLoading());

    try {
      await _scanner.rescanLibrary();
      final allSongs = await _db.getAllSongs();
      await _emitLoadedState(emit, allSongs: allSongs);
    } catch (e) {
      emit(MusicLibraryError('Failed to refresh library: ${e.toString()}'));
    }
  }

  Future<void> _onAddSongToFavorites(
    AddSongToFavorites event,
    Emitter<MusicLibraryState> emit,
  ) async {
    if (state is! MusicLibraryLoaded) return;

    try {
      await _db.toggleFavorite(event.songId);
      final currentState = state as MusicLibraryLoaded;

      // Refresh favorites
      final favorites = await _db.getFavoriteSongs();

      emit(currentState.copyWith(favorites: favorites));
    } catch (e) {
      // Silently fail or show error
    }
  }

  Future<void> _onRemoveSongFromFavorites(
    RemoveSongFromFavorites event,
    Emitter<MusicLibraryState> emit,
  ) async {
    if (state is! MusicLibraryLoaded) return;

    try {
      await _db.toggleFavorite(event.songId);
      final currentState = state as MusicLibraryLoaded;

      // Refresh favorites
      final favorites = await _db.getFavoriteSongs();

      emit(currentState.copyWith(favorites: favorites));
    } catch (e) {
      // Silently fail or show error
    }
  }

  Future<void> _onSearchSongs(
    SearchSongs event,
    Emitter<MusicLibraryState> emit,
  ) async {
    if (state is! MusicLibraryLoaded) return;

    final currentState = state as MusicLibraryLoaded;
    final query = event.query.toLowerCase();

    if (query.isEmpty) {
      emit(currentState.copyWith(
        displayedSongs: _applySorting(currentState.allSongs, currentState.sortType),
        searchQuery: null,
      ));
      return;
    }

    final filteredSongs = currentState.allSongs.where((song) {
      return song.title.toLowerCase().contains(query) ||
          song.artist.toLowerCase().contains(query) ||
          song.album.toLowerCase().contains(query);
    }).toList();

    emit(currentState.copyWith(
      displayedSongs: _applySorting(filteredSongs, currentState.sortType),
      searchQuery: query,
    ));
  }

  Future<void> _onFilterByGenre(
    FilterByGenre event,
    Emitter<MusicLibraryState> emit,
  ) async {
    if (state is! MusicLibraryLoaded) return;

    final currentState = state as MusicLibraryLoaded;

    if (event.genre == null) {
      emit(currentState.copyWith(
        displayedSongs: _applySorting(currentState.allSongs, currentState.sortType),
        selectedGenre: null,
      ));
      return;
    }

    final filteredSongs = currentState.genresMap[event.genre] ?? [];

    emit(currentState.copyWith(
      displayedSongs: _applySorting(filteredSongs, currentState.sortType),
      selectedGenre: event.genre,
    ));
  }

  Future<void> _onFilterByArtist(
    FilterByArtist event,
    Emitter<MusicLibraryState> emit,
  ) async {
    if (state is! MusicLibraryLoaded) return;

    final currentState = state as MusicLibraryLoaded;

    if (event.artist == null) {
      emit(currentState.copyWith(
        displayedSongs: _applySorting(currentState.allSongs, currentState.sortType),
        selectedArtist: null,
      ));
      return;
    }

    final filteredSongs = currentState.artistsMap[event.artist] ?? [];

    emit(currentState.copyWith(
      displayedSongs: _applySorting(filteredSongs, currentState.sortType),
      selectedArtist: event.artist,
    ));
  }

  Future<void> _onSortSongs(
    SortSongs event,
    Emitter<MusicLibraryState> emit,
  ) async {
    if (state is! MusicLibraryLoaded) return;

    final currentState = state as MusicLibraryLoaded;

    emit(currentState.copyWith(
      displayedSongs: _applySorting(currentState.displayedSongs, event.sortType),
      sortType: event.sortType,
    ));
  }

  Future<void> _emitLoadedState(
    Emitter<MusicLibraryState> emit, {
    required List<Song> allSongs,
  }) async {
    final albums = await _scanner.getAlbums();
    final recentlyAdded = await _db.getRecentlyAddedSongs();
    final favorites = await _db.getFavoriteSongs();
    final recentlyPlayed = await _db.getRecentlyPlayedSongs();
    final topPlayedWeekly = await _db.getTopPlayedSongsWeekly();
    final artistsMap = await _scanner.getArtistsWithSongs();
    final genresMap = await _scanner.getGenresWithSongs();

    emit(MusicLibraryLoaded(
      allSongs: allSongs,
      displayedSongs: _applySorting(allSongs, SongSortType.titleAsc),
      albums: albums,
      recentlyAdded: recentlyAdded,
      favorites: favorites,
      recentlyPlayed: recentlyPlayed,
      topPlayedWeekly: topPlayedWeekly,
      artistsMap: artistsMap,
      genresMap: genresMap,
    ));
  }

  List<Song> _applySorting(List<Song> songs, SongSortType sortType) {
    final sortedSongs = List<Song>.from(songs);

    switch (sortType) {
      case SongSortType.titleAsc:
        sortedSongs.sort((a, b) => a.title.compareTo(b.title));
        break;
      case SongSortType.titleDesc:
        sortedSongs.sort((a, b) => b.title.compareTo(a.title));
        break;
      case SongSortType.artistAsc:
        sortedSongs.sort((a, b) => a.artist.compareTo(b.artist));
        break;
      case SongSortType.artistDesc:
        sortedSongs.sort((a, b) => b.artist.compareTo(a.artist));
        break;
      case SongSortType.albumAsc:
        sortedSongs.sort((a, b) => a.album.compareTo(b.album));
        break;
      case SongSortType.albumDesc:
        sortedSongs.sort((a, b) => b.album.compareTo(a.album));
        break;
      case SongSortType.dateAddedAsc:
        sortedSongs.sort((a, b) {
          if (a.dateAdded == null) return 1;
          if (b.dateAdded == null) return -1;
          return a.dateAdded!.compareTo(b.dateAdded!);
        });
        break;
      case SongSortType.dateAddedDesc:
        sortedSongs.sort((a, b) {
          if (a.dateAdded == null) return 1;
          if (b.dateAdded == null) return -1;
          return b.dateAdded!.compareTo(a.dateAdded!);
        });
        break;
      case SongSortType.durationAsc:
        sortedSongs.sort((a, b) => a.duration.compareTo(b.duration));
        break;
      case SongSortType.durationDesc:
        sortedSongs.sort((a, b) => b.duration.compareTo(a.duration));
        break;
    }

    return sortedSongs;
  }
}
