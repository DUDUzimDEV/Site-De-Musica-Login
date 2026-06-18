import 'package:flutter/material.dart';
import '../models/musica_model.dart';

class PlayerBottomBar extends StatelessWidget {
  final MusicaModel? musicaAtual;
  final String? artistaNome;
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final VoidCallback onNext;
  final VoidCallback onPrevious;

  const PlayerBottomBar({
    super.key,
    required this.musicaAtual,
    this.artistaNome,
    required this.isPlaying,
    required this.onPlayPause,
    required this.onNext,
    required this.onPrevious,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF16181E),
        border: Border(top: BorderSide(color: Colors.grey[800]!, width: 1)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: musicaAtual != null
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        musicaAtual!.titulo,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        artistaNome ?? 'Artista desconhecido',
                        style: TextStyle(color: Colors.grey[400], fontSize: 13),
                      ),
                    ],
                  )
                : Text(
                    'Nenhuma música selecionada',
                    style: TextStyle(color: Colors.grey[400], fontSize: 14),
                  ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: onPrevious,
                icon: const Icon(Icons.skip_previous, color: Colors.white),
              ),
              IconButton(
                onPressed: onPlayPause,
                icon: Icon(
                  isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                  color: const Color(0xFF1DB954),
                  size: 34,
                ),
              ),
              IconButton(
                onPressed: onNext,
                icon: const Icon(Icons.skip_next, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
