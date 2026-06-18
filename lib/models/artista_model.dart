class ArtistaModel {
  final int id;
  final String nome;

  ArtistaModel({
    required this.id,
    required this.nome,
  });

  factory ArtistaModel.fromJson(Map<String, dynamic> json) {
    final idValue = json['id'];
    final id = idValue is int ? idValue : int.tryParse(idValue?.toString() ?? '') ?? 0;
    final nomeValue = json['nome'] ?? json['nome_artista'] ?? json['name'];
    final nome = nomeValue?.toString() ?? '';

    return ArtistaModel(
      id: id,
      nome: nome,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nome': nome,
    };
  }
}
