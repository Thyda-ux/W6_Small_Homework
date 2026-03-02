import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/songs/song_repository.dart';
import '../../../model/songs/song.dart';
import '../../states/player_state.dart';
import '../../states/settings_state.dart';
import '../../theme/theme.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Read repositories and states
    final songRepository = context.read<SongRepository>();
    final songs = songRepository.fetchSongs();

    // Watch states for updates
    final playerState = context.watch<PlayerState>();
    final settingsState = context.watch<AppSettingsState>();

    return Container(
      color: settingsState.backgroundColor, // Use theme background
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 16),
          Text(
            "Library",
            style: AppTextStyles.heading.copyWith(
              color: settingsState.themeColor, // Theme-colored text
            ),
          ),

          const SizedBox(height: 50),

          // Show loading state if needed
          if (settingsState.isLoading)
            const Center(child: CircularProgressIndicator())
          // Show error if any
          else if (settingsState.error != null)
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error: ${settingsState.error}',
                    style: const TextStyle(color: Colors.red),
                  ),
                  ElevatedButton(
                    onPressed: () => settingsState.reload(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          // Show songs
          else
            Expanded(
              child: ListView.builder(
                itemCount: songs.length,
                itemBuilder: (context, index) => SongTile(
                  song: songs[index],
                  isPlaying: playerState.currentSong == songs[index],
                  onTap: () {
                    playerState.start(songs[index]);
                  },
                  themeColor: settingsState.themeColor,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class SongTile extends StatelessWidget {
  const SongTile({
    super.key,
    required this.song,
    required this.isPlaying,
    required this.onTap,
    required this.themeColor,
  });

  final Song song;
  final bool isPlaying;
  final VoidCallback onTap;
  final Color themeColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      title: Text(song.title),
      trailing: Text(
        isPlaying ? "Playing" : "",
        style: TextStyle(color: themeColor), // Use theme color
      ),
    );
  }
}
