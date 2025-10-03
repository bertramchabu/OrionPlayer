import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/services/audio_service.dart';
import '../bloc/player_bloc.dart';
import '../bloc/player_event.dart';
import '../bloc/player_state.dart';

class NowPlayingScreen extends StatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  State<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends State<NowPlayingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () => _showOptions(context),
          ),
        ],
      ),
      body: BlocBuilder<PlayerBloc, PlayerState>(
        builder: (context, state) {
          if (state is! PlayerLoaded || state.currentSong == null) {
            return _buildEmptyState(context);
          }

          final song = state.currentSong!;

          return Stack(
            children: [
              // Background with album art blur
              _buildBlurredBackground(song.albumArtPath),

              // Content
              SafeArea(
                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    // Album Art
                    Expanded(
                      flex: 3,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40),
                        child: _buildAlbumArt(song.albumArtPath, state.isPlaying),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Song Info
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            // Title and Artist
                            Text(
                              song.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              song.artist,
                              style: Theme.of(context).textTheme.titleMedium,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 24),

                            // Progress Bar
                            _buildProgressBar(context, state),

                            const SizedBox(height: 24),

                            // Controls
                            _buildControls(context, state),

                            const SizedBox(height: 16),

                            // Secondary Controls
                            _buildSecondaryControls(context, state),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBlurredBackground(String? albumArtPath) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.darkBackgroundGradient,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (albumArtPath != null)
            Image.asset(
              albumArtPath,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
            child: Container(
              color: Colors.black.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlbumArt(String? albumArtPath, bool isPlaying) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        if (!isPlaying) {
          _animationController.stop();
        } else {
          if (!_animationController.isAnimating) {
            _animationController.repeat();
          }
        }

        return Transform.rotate(
          angle: isPlaying ? _animationController.value * 2 * 3.14159 : 0,
          child: child,
        );
      },
      child: Hero(
        tag: 'album_art',
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppTheme.primaryGradient,
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withValues(alpha: 0.4),
                blurRadius: 40,
                spreadRadius: 10,
              ),
            ],
          ),
          child: ClipOval(
            child: albumArtPath != null
                ? Image.asset(
                    albumArtPath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildPlaceholder(),
                  )
                : _buildPlaceholder(),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return const Center(
      child: Icon(
        Icons.music_note,
        size: 120,
        color: Colors.white,
      ),
    );
  }

  Widget _buildProgressBar(BuildContext context, PlayerLoaded state) {
    final progress = state.duration.inSeconds > 0
        ? state.position.inSeconds / state.duration.inSeconds
        : 0.0;

    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
          ),
          child: Slider(
            value: progress.clamp(0.0, 1.0),
            onChanged: (value) {
              final position = Duration(
                milliseconds: (value * state.duration.inMilliseconds).toInt(),
              );
              context.read<PlayerBloc>().add(SeekTo(position));
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatDuration(state.position),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                _formatDuration(state.duration),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildControls(BuildContext context, PlayerLoaded state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Shuffle
        IconButton(
          icon: Icon(
            Icons.shuffle,
            color: state.shuffleMode
                ? AppTheme.primaryColor
                : Colors.white.withValues(alpha: 0.6),
          ),
          iconSize: 28,
          onPressed: () {
            context.read<PlayerBloc>().add(const ToggleShuffle());
          },
        ),

        // Previous
        IconButton(
          icon: const Icon(Icons.skip_previous),
          iconSize: 40,
          onPressed: () {
            context.read<PlayerBloc>().add(const PreviousSong());
          },
        ),

        // Play/Pause
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryColor.withValues(alpha: 0.4),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(
              state.isPlaying ? Icons.pause : Icons.play_arrow,
              color: Colors.white,
            ),
            iconSize: 40,
            onPressed: () {
              context.read<PlayerBloc>().add(const TogglePlayPause());
            },
          ),
        ),

        // Next
        IconButton(
          icon: const Icon(Icons.skip_next),
          iconSize: 40,
          onPressed: () {
            context.read<PlayerBloc>().add(const NextSong());
          },
        ),

        // Repeat
        IconButton(
          icon: Icon(
            state.repeatMode == RepeatMode.one
                ? Icons.repeat_one
                : Icons.repeat,
            color: state.repeatMode != RepeatMode.off
                ? AppTheme.primaryColor
                : Colors.white.withValues(alpha: 0.6),
          ),
          iconSize: 28,
          onPressed: () {
            context.read<PlayerBloc>().add(const ToggleRepeat());
          },
        ),
      ],
    );
  }

  Widget _buildSecondaryControls(BuildContext context, PlayerLoaded state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          icon: Icon(
            state.currentSong?.isFavorite ?? false
                ? Icons.favorite
                : Icons.favorite_border,
            color: state.currentSong?.isFavorite ?? false
                ? AppTheme.secondaryColor
                : null,
          ),
          onPressed: () {
            // TODO: Toggle favorite
          },
        ),
        IconButton(
          icon: const Icon(Icons.queue_music),
          onPressed: () {
            _showQueue(context, state);
          },
        ),
        IconButton(
          icon: const Icon(Icons.share),
          onPressed: () {
            // TODO: Share song
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.music_off,
            size: 80,
            color: Theme.of(context).textTheme.bodySmall?.color,
          ),
          const SizedBox(height: 24),
          Text(
            'No song playing',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.playlist_add),
              title: const Text('Add to Playlist'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Add to playlist
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Share
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Song Info'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Show song info
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showQueue(BuildContext context, PlayerLoaded state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Queue',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () {
                        context.read<PlayerBloc>().add(const ClearQueue());
                        Navigator.pop(context);
                      },
                      child: const Text('Clear All'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: state.queue.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.queue_music, size: 48),
                            const SizedBox(height: 16),
                            Text(
                              'Queue is empty',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ],
                        ),
                      )
                    : ReorderableListView.builder(
                        itemCount: state.queue.length,
                        onReorder: (oldIndex, newIndex) {
                          // TODO: Implement queue reorder
                        },
                        itemBuilder: (context, index) {
                          final song = state.queue[index];
                          final isCurrentSong = index == state.currentIndex;

                          return ListTile(
                            key: ValueKey(song.id),
                            leading: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                gradient: isCurrentSong
                                    ? AppTheme.primaryGradient
                                    : null,
                                color: isCurrentSong
                                    ? null
                                    : Theme.of(context).colorScheme.surface,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: song.albumArtPath != null
                                    ? Image.asset(
                                        song.albumArtPath!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const Icon(Icons.music_note,
                                                size: 24),
                                      )
                                    : const Icon(Icons.music_note, size: 24),
                              ),
                            ),
                            title: Text(
                              song.title,
                              style: TextStyle(
                                fontWeight: isCurrentSong
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: isCurrentSong
                                    ? AppTheme.primaryColor
                                    : null,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              song.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                context.read<PlayerBloc>().add(
                                      RemoveFromQueue(index),
                                    );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
