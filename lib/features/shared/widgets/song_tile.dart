import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../shared/models/models.dart';
import '../../../core/theme/app_theme.dart';
import '../../player/bloc/player_bloc.dart';
import '../../player/bloc/player_event.dart';

class SongTile extends StatelessWidget {
  final Song song;
  final List<Song>? playlist;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showAlbumArt;
  final bool showDuration;

  const SongTile({
    super.key,
    required this.song,
    this.playlist,
    this.onTap,
    this.trailing,
    this.showAlbumArt = true,
    this.showDuration = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ??
          () {
            context.read<PlayerBloc>().add(
                  PlaySong(song, playlist: playlist),
                );
          },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            // Album Art
            if (showAlbumArt) ...[
              _buildAlbumArt(context),
              const SizedBox(width: 12),
            ],

            // Song Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          song.artist,
                          style: Theme.of(context).textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (showDuration) ...[
                        const SizedBox(width: 8),
                        Text(
                          song.formattedDuration,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Trailing Widget
            if (trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ] else ...[
              const SizedBox(width: 12),
              _buildMoreButton(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAlbumArt(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: AppTheme.primaryGradient,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: song.albumArtPath != null
            ? Image.asset(
                song.albumArtPath!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _buildPlaceholderIcon(),
              )
            : _buildPlaceholderIcon(),
      ),
    );
  }

  Widget _buildPlaceholderIcon() {
    return const Center(
      child: Icon(
        Icons.music_note,
        color: Colors.white,
        size: 28,
      ),
    );
  }

  Widget _buildMoreButton(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.more_vert),
      onPressed: () {
        _showSongOptions(context);
      },
    );
  }

  void _showSongOptions(BuildContext context) {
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
              leading: const Icon(Icons.play_arrow),
              title: const Text('Play'),
              onTap: () {
                Navigator.pop(context);
                context.read<PlayerBloc>().add(
                      PlaySong(song, playlist: playlist),
                    );
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_add),
              title: const Text('Add to Queue'),
              onTap: () {
                Navigator.pop(context);
                context.read<PlayerBloc>().add(AddToQueue(song));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Added "${song.title}" to queue'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.playlist_play),
              title: const Text('Add to Playlist'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement add to playlist
              },
            ),
            ListTile(
              leading: Icon(
                song.isFavorite ? Icons.favorite : Icons.favorite_border,
              ),
              title: Text(song.isFavorite ? 'Remove from Favorites' : 'Add to Favorites'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement toggle favorite
              },
            ),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(context);
                // TODO: Implement share
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Song Info'),
              onTap: () {
                Navigator.pop(context);
                _showSongInfo(context);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showSongInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Song Information'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _InfoRow(label: 'Title', value: song.title),
              _InfoRow(label: 'Artist', value: song.artist),
              _InfoRow(label: 'Album', value: song.album),
              if (song.genre != null) _InfoRow(label: 'Genre', value: song.genre!),
              if (song.year != null) _InfoRow(label: 'Year', value: song.year.toString()),
              _InfoRow(label: 'Duration', value: song.formattedDuration),
              if (song.size != null)
                _InfoRow(
                  label: 'File Size',
                  value: '${(song.size! / 1024 / 1024).toStringAsFixed(2)} MB',
                ),
              _InfoRow(label: 'Format', value: song.fileExtension.toUpperCase()),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
