import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../music_library/bloc/music_library_bloc.dart';
import '../../music_library/bloc/music_library_state.dart';
import '../../shared/widgets/song_tile.dart';
import '../../../shared/models/models.dart';

class SongsScreen extends StatefulWidget {
  const SongsScreen({super.key});

  @override
  State<SongsScreen> createState() => _SongsScreenState();
}

class _SongsScreenState extends State<SongsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  SongSortType _sortType = SongSortType.titleAsc;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<MusicLibraryBloc, MusicLibraryState>(
          builder: (context, state) {
            if (state is MusicLibraryLoading || state is MusicLibraryInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is MusicLibraryError) {
              return _buildErrorView(context, state);
            }

            if (state is MusicLibraryLoaded) {
              return _buildLoadedView(context, state);
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildErrorView(BuildContext context, MusicLibraryError state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              state.message,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadedView(BuildContext context, MusicLibraryLoaded state) {
    final filteredSongs = _filterAndSortSongs(state.allSongs);

    return CustomScrollView(
      slivers: [
        // App Bar with Search
        SliverAppBar(
          floating: true,
          pinned: true,
          expandedHeight: 120,
          flexibleSpace: FlexibleSpaceBar(
            background: Container(
              decoration: const BoxDecoration(
                gradient: AppTheme.darkBackgroundGradient,
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'All Songs',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      Text(
                        '${filteredSongs.length} songs',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),

        // Search Bar
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search songs, artists, albums...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.toLowerCase();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 12),
                PopupMenuButton<SongSortType>(
                  icon: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.sort),
                  ),
                  onSelected: (SongSortType type) {
                    setState(() {
                      _sortType = type;
                    });
                  },
                  itemBuilder: (BuildContext context) => [
                    _buildSortMenuItem(
                      'Title (A-Z)',
                      SongSortType.titleAsc,
                      Icons.sort_by_alpha,
                    ),
                    _buildSortMenuItem(
                      'Title (Z-A)',
                      SongSortType.titleDesc,
                      Icons.sort_by_alpha,
                    ),
                    _buildSortMenuItem(
                      'Artist (A-Z)',
                      SongSortType.artistAsc,
                      Icons.person,
                    ),
                    _buildSortMenuItem(
                      'Artist (Z-A)',
                      SongSortType.artistDesc,
                      Icons.person,
                    ),
                    _buildSortMenuItem(
                      'Recently Added',
                      SongSortType.dateAdded,
                      Icons.access_time,
                    ),
                    _buildSortMenuItem(
                      'Most Played',
                      SongSortType.playCount,
                      Icons.trending_up,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Songs List
        if (filteredSongs.isEmpty)
          SliverFillRemaining(
            child: _buildEmptyState(context),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final song = filteredSongs[index];
                return SongTile(
                  song: song,
                  playlist: filteredSongs,
                  showAlbumArt: true,
                  showDuration: true,
                );
              },
              childCount: filteredSongs.length,
            ),
          ),

        // Bottom padding for mini player
        const SliverToBoxAdapter(
          child: SizedBox(height: 100),
        ),
      ],
    );
  }

  PopupMenuItem<SongSortType> _buildSortMenuItem(
    String title,
    SongSortType type,
    IconData icon,
  ) {
    return PopupMenuItem<SongSortType>(
      value: type,
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: _sortType == type ? AppTheme.primaryColor : null,
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              color: _sortType == type ? AppTheme.primaryColor : null,
              fontWeight: _sortType == type ? FontWeight.bold : null,
            ),
          ),
          if (_sortType == type) ...[
            const Spacer(),
            const Icon(
              Icons.check,
              size: 20,
              color: AppTheme.primaryColor,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.music_off,
            size: 64,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isNotEmpty
                ? 'No songs found for "$_searchQuery"'
                : 'No songs in your library',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty
                ? 'Try a different search term'
                : 'Add some music to get started',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  List<Song> _filterAndSortSongs(List<Song> songs) {
    var filtered = songs;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = songs.where((song) {
        return song.title.toLowerCase().contains(_searchQuery) ||
            song.artist.toLowerCase().contains(_searchQuery) ||
            song.album.toLowerCase().contains(_searchQuery) ||
            (song.genre?.toLowerCase().contains(_searchQuery) ?? false);
      }).toList();
    }

    // Apply sorting
    switch (_sortType) {
      case SongSortType.titleAsc:
        filtered.sort((a, b) => a.title.compareTo(b.title));
        break;
      case SongSortType.titleDesc:
        filtered.sort((a, b) => b.title.compareTo(a.title));
        break;
      case SongSortType.artistAsc:
        filtered.sort((a, b) => a.artist.compareTo(b.artist));
        break;
      case SongSortType.artistDesc:
        filtered.sort((a, b) => b.artist.compareTo(a.artist));
        break;
      case SongSortType.dateAdded:
        filtered.sort((a, b) {
          if (a.dateAdded == null && b.dateAdded == null) return 0;
          if (a.dateAdded == null) return 1;
          if (b.dateAdded == null) return -1;
          return b.dateAdded!.compareTo(a.dateAdded!);
        });
        break;
      case SongSortType.playCount:
        filtered.sort((a, b) => b.playCount.compareTo(a.playCount));
        break;
    }

    return filtered;
  }
}

// Sort types enum
enum SongSortType {
  titleAsc,
  titleDesc,
  artistAsc,
  artistDesc,
  dateAdded,
  playCount,
}
