import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../music_library/bloc/music_library_bloc.dart';
import '../../music_library/bloc/music_library_state.dart';
import '../../music_library/bloc/music_library_event.dart';
import '../widgets/recently_added_section.dart';
import '../widgets/top_played_section.dart';
import '../widgets/quick_access_section.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<MusicLibraryBloc, MusicLibraryState>(
          builder: (context, state) {
            if (state is MusicLibraryLoading || state is MusicLibraryInitial) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is MusicLibraryScanning) {
              return _buildScanningView(context, state);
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

  Widget _buildScanningView(BuildContext context, MusicLibraryScanning state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 24),
          Text(
            'Scanning for music...',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            '${state.scannedCount} files found',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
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
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                context.read<MusicLibraryBloc>().add(const ScanForAudioFiles());
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadedView(BuildContext context, MusicLibraryLoaded state) {
    return CustomScrollView(
      slivers: [
        // App Bar
        SliverAppBar(
          floating: true,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Orion Player',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              Text(
                '${state.allSongs.length} songs in library',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                // TODO: Navigate to search screen
              },
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                context.read<MusicLibraryBloc>().add(const RefreshLibrary());
              },
            ),
          ],
        ),

        // Content
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              // Quick Access
              QuickAccessSection(
                favoritesCount: state.favorites.length,
                recentlyPlayedCount: state.recentlyPlayed.length,
                topPlayedCount: state.topPlayedWeekly.length,
              ),

              const SizedBox(height: 24),

              // Recently Added
              if (state.recentlyAdded.isNotEmpty) ...[
                RecentlyAddedSection(songs: state.recentlyAdded),
                const SizedBox(height: 24),
              ],

              // Top Played This Week
              if (state.topPlayedWeekly.isNotEmpty) ...[
                TopPlayedSection(songs: state.topPlayedWeekly),
                const SizedBox(height: 24),
              ],

              const SizedBox(height: 100), // Bottom padding for mini player
            ],
          ),
        ),
      ],
    );
  }
}
