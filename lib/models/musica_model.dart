class MusicaModel {
  final int id;
  final String titulo;
  final int albumId;
  final int artistaId;
  final String arquivoAudio;
  final String duracao;

  MusicaModel({
    required this.id,
    required this.titulo,
    required this.albumId,
    required this.artistaId,
    required this.arquivoAudio,
    required this.duracao,
  });

  factory MusicaModel.fromJson(Map<String, dynamic> json) {
    final idValue = json['id'];
    final id = idValue is int ? idValue : int.tryParse(idValue?.toString() ?? '') ?? 0;
    final tituloValue = json['titulo'] ?? json['Titulo'] ?? json['title'];
    final titulo = tituloValue?.toString() ?? '';
    final albumIdValue = json['album_id'] ?? json['albuns_id'] ?? json['albumos_id'];
    final albumId = albumIdValue is int ? albumIdValue : int.tryParse(albumIdValue?.toString() ?? '') ?? 0;
    final artistaIdValue = json['artista_id'] ?? json['artistas_id'];
    final artistaId = artistaIdValue is int ? artistaIdValue : int.tryParse(artistaIdValue?.toString() ?? '') ?? 0;
    final arquivoAudioValue = json['arquivo_audio'] ?? json['audio_file'] ?? json['audio'];
    final arquivoAudio = arquivoAudioValue?.toString() ?? '';
    final duracaoValue = json['duracao'] ?? json['Duracao'] ?? json['duration'];
    final duracao = duracaoValue?.toString() ?? '';

    return MusicaModel(
      id: id,
      titulo: titulo,
      albumId: albumId,
      artistaId: artistaId,
      arquivoAudio: arquivoAudio,
      duracao: duracao,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'album_id': albumId,
      'artista_id': artistaId,
      'arquivo_audio': arquivoAudio,
      'duracao': duracao,
    };
  }
}
