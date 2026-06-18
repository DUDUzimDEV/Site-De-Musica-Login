import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/musica_model.dart';
import '../models/album_model.dart';
import '../models/artista_model.dart';

class ApiService {
  static const String baseUrl = 'https://x8ki-letl-twmt.n7.xano.io/api:3CRWfcmq';

  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  Uri _buildUri(String path, [Map<String, String>? queryParameters]) {
    return Uri.parse('$baseUrl$path').replace(queryParameters: queryParameters);
  }

  Future<List<MusicaModel>> fetchMusicas() async {
    final uri = _buildUri('/musicas');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded
          .map((json) => MusicaModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    throw Exception('Falha ao carregar músicas: $uri - status ${response.statusCode}');
  }

  Future<MusicaModel> fetchMusicaById(int id) async {
    final uri = _buildUri('/musicas/$id');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return MusicaModel.fromJson(decoded);
    }

    throw Exception('Falha ao carregar música $id: $uri - status ${response.statusCode}');
  }

  Future<List<AlbumModel>> fetchAlbuns() async {
    final uri = _buildUri('/albuns');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded
          .map((json) => AlbumModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    throw Exception('Falha ao carregar álbuns: $uri - status ${response.statusCode}');
  }

  Future<AlbumModel> fetchAlbumById(int id) async {
    final uri = _buildUri('/albuns/$id');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return AlbumModel.fromJson(decoded);
    }

    throw Exception('Falha ao carregar álbum $id: $uri - status ${response.statusCode}');
  }

  Future<List<ArtistaModel>> fetchArtistas() async {
    final uri = _buildUri('/artistas');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded
          .map((json) => ArtistaModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    throw Exception('Falha ao carregar artistas: $uri - status ${response.statusCode}');
  }

  Future<ArtistaModel> fetchArtistaById(int id) async {
    final uri = _buildUri('/artistas/$id');
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return ArtistaModel.fromJson(decoded);
    }

    throw Exception('Falha ao carregar artista $id: $uri - status ${response.statusCode}');
  }

  Future<ArtistaModel> createArtista(String nome) async {
    final uri = _buildUri('/artistas');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nome_artista': nome,
        'nome': nome,
        'name': nome,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final parsed = jsonDecode(response.body);
      final decoded = parsed is List ? parsed.first as Map<String, dynamic> : parsed as Map<String, dynamic>;
      return ArtistaModel.fromJson(decoded);
    }

    throw Exception('Falha ao criar artista: $uri - status ${response.statusCode}');
  }

  Future<AlbumModel> createAlbum({required String titulo, required int artistaId, required String capaUrl}) async {
    final uri = _buildUri('/albuns');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'Titulo': titulo,
        'titulo': titulo,
        'artistas_id': artistaId,
        'artista_id': artistaId,
        'name': titulo,
        'capa_url': capaUrl,
        'cover_url': capaUrl,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final parsed = jsonDecode(response.body);
      final decoded = parsed is List ? parsed.first as Map<String, dynamic> : parsed as Map<String, dynamic>;
      return AlbumModel.fromJson(decoded);
    }

    throw Exception('Falha ao criar álbum: $uri - status ${response.statusCode}');
  }

  Future<MusicaModel> createMusica({
    required String titulo,
    required int albumId,
    required int artistaId,
    required String arquivoAudio,
    required String duracao,
  }) async {
    final uri = _buildUri('/musicas');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'Titulo': titulo,
        'titulo': titulo,
        'title': titulo,
        'albuns_id': albumId,
        'album_id': albumId,
        'artistas_id': artistaId,
        'artista_id': artistaId,
        'arquivo_audio': arquivoAudio,
        'audio_file': arquivoAudio,
        'Duracao': duracao,
        'duracao': duracao,
        'duration': duracao,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final parsed = jsonDecode(response.body);
      final decoded = parsed is List ? parsed.first as Map<String, dynamic> : parsed as Map<String, dynamic>;
      return MusicaModel.fromJson(decoded);
    }

    throw Exception('Falha ao criar música: $uri - status ${response.statusCode}');
  }

  Future<List<MusicaModel>> fetchMusicasPorAlbum(int albumId) async {
    final uri = _buildUri('/musicas', {'album_id': albumId.toString()});
    final response = await _client.get(uri);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body) as List<dynamic>;
      return decoded
          .map((json) => MusicaModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }

    throw Exception('Falha ao carregar músicas do álbum $albumId: $uri - status ${response.statusCode}');
  }
}
