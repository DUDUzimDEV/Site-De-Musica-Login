import 'package:flutter/material.dart';

class MusicaTile extends StatelessWidget {
  final String albumCoverUrl;
  final String titulo;
  final String subtitulo;
  final VoidCallback onPlay;

  const MusicaTile({
    super.key,
    required this.albumCoverUrl,
    required this.titulo,
    required this.subtitulo,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: albumCoverUrl.isNotEmpty
            ? Image.network(
                albumCoverUrl,
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 56,
                  height: 56,
                  color: Colors.grey[850],
                  child: const Icon(Icons.music_note, color: Colors.white54),
                ),
              )
            : Container(
                width: 56,
                height: 56,
                color: Colors.grey[850],
                child: const Icon(Icons.music_note, color: Colors.white54),
              ),
      ),
      title: Text(
        titulo,
        style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
      ),
      subtitle: Text(
        subtitulo,
        style: TextStyle(color: Colors.grey[400]),
      ),
      trailing: IconButton(
        icon: const Icon(Icons.play_circle_fill, color: Color(0xFF1DB954), size: 32),
        onPressed: onPlay,
      ),
    );
  }
}
