class AlbumModel {
  final int id;
  final String titulo;
  final int artistaId;
  final String capaUrl;

  AlbumModel({
    required this.id,
    required this.titulo,
    required this.artistaId,
    required this.capaUrl,
  });

  factory AlbumModel.fromJson(Map<String, dynamic> json) {
    final idValue = json['id'];
    final id = idValue is int ? idValue : int.tryParse(idValue?.toString() ?? '') ?? 0;
    final tituloValue = json['titulo'] ?? json['Titulo'] ?? json['title'] ?? json['nome'];
    final titulo = tituloValue?.toString() ?? '';
    final artistaIdValue = json['artista_id'] ?? json['artistas_id'] ?? json['artist_id'];
    final artistaId = artistaIdValue is int ? artistaIdValue : int.tryParse(artistaIdValue?.toString() ?? '') ?? 0;
    final capaUrlValue = json['capa_url'] ?? json['cover_url'] ?? json['capa'];
    final capaUrl = capaUrlValue?.toString() ?? '';

    return AlbumModel(
      id: id,
      titulo: titulo,
      artistaId: artistaId,
      capaUrl: capaUrl,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titulo': titulo,
      'artista_id': artistaId,
      'capa_url': capaUrl,
    };
  }
}
