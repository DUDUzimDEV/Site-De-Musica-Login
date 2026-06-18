import 'package:flutter/material.dart';
import '../models/album_model.dart';
import '../models/artista_model.dart';
import '../models/musica_model.dart';
import '../services/api_service.dart';
import '../widgets/musica_tile.dart';
import '../widgets/player_bottom_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _capaUrlController = TextEditingController();
  final TextEditingController _arquivoAudioController = TextEditingController();
  final TextEditingController _duracaoController = TextEditingController();
  final TextEditingController _novoArtistaNomeController = TextEditingController();
  final TextEditingController _novoAlbumTituloController = TextEditingController();
  final TextEditingController _novoAlbumCapaUrlController = TextEditingController();
  final TextEditingController _novoAlbumArtistaNomeController = TextEditingController();

  int? _selectedAlbumId;
  int? _selectedArtistaId;

  MusicaModel? _musicaAtual;
  bool _isPlaying = false;
  List<MusicaModel> _musicas = [];
  List<AlbumModel> _albuns = [];
  List<ArtistaModel> _artistas = [];
  late Future<void> _homeFuture;

  @override
  void initState() {
    super.initState();
    _homeFuture = _loadHomeData();
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _capaUrlController.dispose();
    _arquivoAudioController.dispose();
    _duracaoController.dispose();
    _novoArtistaNomeController.dispose();
    _novoAlbumTituloController.dispose();
    _novoAlbumCapaUrlController.dispose();
    _novoAlbumArtistaNomeController.dispose();
    super.dispose();
  }

  Future<void> _loadHomeData() async {
    final musicas = await _apiService.fetchMusicas();
    final albuns = await _apiService.fetchAlbuns();
    final artistas = await _apiService.fetchArtistas();

    setState(() {
      _musicas = musicas;
      _albuns = albuns;
      _artistas = artistas;
    });
  }

  void _tocarMusica(MusicaModel musica) {
    setState(() {
      _musicaAtual = musica;
      _isPlaying = true;
    });
  }

  void _togglePlayPause() {
    setState(() {
      _isPlaying = !_isPlaying;
    });
  }

  void _proximaMusica(List<MusicaModel> musicas) {
    if (_musicaAtual == null || musicas.isEmpty) return;
    final currentIndex = musicas.indexWhere((m) => m.id == _musicaAtual!.id);
    final nextIndex = (currentIndex + 1) % musicas.length;
    setState(() {
      _musicaAtual = musicas[nextIndex];
      _isPlaying = true;
    });
  }

  void _musicaAnterior(List<MusicaModel> musicas) {
    if (_musicaAtual == null || musicas.isEmpty) return;
    final currentIndex = musicas.indexWhere((m) => m.id == _musicaAtual!.id);
    final prevIndex = (currentIndex - 1 + musicas.length) % musicas.length;
    setState(() {
      _musicaAtual = musicas[prevIndex];
      _isPlaying = true;
    });
  }

  AlbumModel? _findAlbum(int albumId) {
    return _albuns.firstWhere(
      (album) => album.id == albumId,
      orElse: () => AlbumModel(id: 0, titulo: 'Álbum desconhecido', artistaId: 0, capaUrl: ''),
    );
  }

  ArtistaModel? _findArtista(int artistaId) {
    try {
      return _artistas.firstWhere((artista) => artista.id == artistaId);
    } catch (_) {
      return null;
    }
  }

  Future<void> _createMusica() async {
    final titulo = _tituloController.text.trim();
    final albumId = _selectedAlbumId;
    final artistaId = _selectedArtistaId;
    final arquivoAudio = _arquivoAudioController.text.trim();
    final duracao = _duracaoController.text.trim();

    if (titulo.isEmpty || albumId == null || artistaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha título, álbum e artista.')),
      );
      return;
    }

    try {
      final novaMusica = await _apiService.createMusica(
        titulo: titulo,
        albumId: albumId,
        artistaId: artistaId,
        arquivoAudio: arquivoAudio,
        duracao: duracao.isNotEmpty ? duracao : '00:00',
      );

      if (!mounted) return;

      setState(() {
        _musicas.insert(0, novaMusica);
        _musicaAtual = novaMusica;
        _isPlaying = false;
      });

      _tituloController.clear();
      _selectedAlbumId = null;
      _selectedArtistaId = null;
      _capaUrlController.clear();
      _arquivoAudioController.clear();
      _duracaoController.clear();
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar música: $e')),
      );
    }
  }

  void _showAddMusicSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF13151A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 24),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[700],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('Adicionar música manualmente', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    _buildTextField(_tituloController, 'Título da música'),
                    const SizedBox(height: 12),
                    _buildDropdown<int?>(
                      value: _selectedAlbumId,
                      label: 'Selecionar álbum',
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Selecione um álbum')),
                        ..._albuns.map((album) => DropdownMenuItem(value: album.id, child: Text(album.titulo))),
                      ],
                      onChanged: (value) {
                        setModalState(() => _selectedAlbumId = value);
                        setState(() => _selectedAlbumId = value);
                      },
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () async {
                          final novoAlbum = await _showAddAlbumSheet();
                          if (novoAlbum != null) {
                            setState(() {
                              if (!_albuns.any((album) => album.id == novoAlbum.id)) {
                                _albuns.add(novoAlbum);
                              }
                              _selectedAlbumId = novoAlbum.id;
                            });
                            setModalState(() {});
                          }
                        },
                        child: const Text('Criar novo álbum', style: TextStyle(color: Color(0xFF1DB954))),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildDropdown<int?>(
                      value: _selectedArtistaId,
                      label: 'Selecionar artista',
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Selecione um artista')),
                        ..._artistas.map((artista) => DropdownMenuItem(value: artista.id, child: Text(artista.nome))),
                      ],
                      onChanged: (value) {
                        setModalState(() => _selectedArtistaId = value);
                        setState(() => _selectedArtistaId = value);
                      },
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () async {
                          final novoArtista = await _showAddArtistSheet();
                          if (novoArtista != null) {
                            setState(() {
                              if (!_artistas.any((artista) => artista.id == novoArtista.id)) {
                                _artistas.add(novoArtista);
                              }
                              _selectedArtistaId = novoArtista.id;
                            });
                            setModalState(() {});
                          }
                        },
                        child: const Text('Criar novo artista', style: TextStyle(color: Color(0xFF1DB954))),
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildTextField(_capaUrlController, 'URL da capa (opcional)'),
                    _buildTextField(_arquivoAudioController, 'URL do áudio (opcional)'),
                    _buildTextField(_duracaoController, 'Duração (ex: 03:25)'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _createMusica,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: const Color(0xFF1DB954),
                      ),
                      child: const Text('Adicionar música'),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[400]),
          filled: true,
          fillColor: const Color(0xFF1B1E26),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required String label,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.grey[400]),
          filled: true,
          fillColor: const Color(0xFF1B1E26),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            iconEnabledColor: Colors.white,
            dropdownColor: const Color(0xFF13151A),
            items: items,
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Future<ArtistaModel?> _createArtista(String nome) async {
    try {
      final artista = await _apiService.createArtista(nome);
      if (!mounted) return null;
      _novoArtistaNomeController.clear();
      Navigator.of(context).pop(artista);
      return artista;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar artista: $e')),
      );
      return null;
    }
  }

  Future<ArtistaModel?> _showAddArtistSheet() async {
    return showModalBottomSheet<ArtistaModel?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF13151A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[700],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Criar novo artista', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _buildTextField(_novoArtistaNomeController, 'Nome do artista'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final nome = _novoArtistaNomeController.text.trim();
                    if (nome.isEmpty) return;
                    _createArtista(nome);
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: const Color(0xFF1DB954),
                  ),
                  child: const Text('Salvar artista'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<AlbumModel?> _createAlbum(String titulo, String capaUrl, String nomeArtista) async {
    try {
      ArtistaModel artista;
      var isNewArtista = false;

      if (_selectedArtistaId != null && _selectedArtistaId! > 0) {
        final existingArtista = _findArtista(_selectedArtistaId!);
        if (existingArtista != null) {
          artista = existingArtista;
        } else {
          artista = await _apiService.createArtista(nomeArtista);
          isNewArtista = true;
        }
      } else {
        artista = await _apiService.createArtista(nomeArtista);
        isNewArtista = true;
      }

      final album = await _apiService.createAlbum(
        titulo: titulo,
        artistaId: artista.id,
        capaUrl: capaUrl,
      );

      if (!mounted) return null;

      if (isNewArtista && !_artistas.any((item) => item.id == artista.id)) {
        setState(() {
          _artistas.add(artista);
          _selectedArtistaId = artista.id;
        });
      }

      _novoAlbumTituloController.clear();
      _novoAlbumCapaUrlController.clear();
      _novoAlbumArtistaNomeController.clear();
      Navigator.of(context).pop(album);
      return album;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao salvar álbum: $e')),
      );
      return null;
    }
  }

  Future<AlbumModel?> _showAddAlbumSheet() async {
    return showModalBottomSheet<AlbumModel?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF13151A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[700],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Criar novo álbum', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                _buildTextField(_novoAlbumTituloController, 'Título do álbum'),
                _buildTextField(_novoAlbumCapaUrlController, 'URL da capa (opcional)'),
                const SizedBox(height: 12),
                _buildDropdown<int?>(
                  value: _selectedArtistaId,
                  label: 'Selecionar artista do álbum',
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Selecione um artista')),
                    ..._artistas.map((artista) => DropdownMenuItem(value: artista.id, child: Text(artista.nome))),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedArtistaId = value);
                  },
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () async {
                      final novoArtista = await _showAddArtistSheet();
                      if (novoArtista != null) {
                        setState(() {
                          if (!_artistas.any((artista) => artista.id == novoArtista.id)) {
                            _artistas.add(novoArtista);
                          }
                          _selectedArtistaId = novoArtista.id;
                        });
                      }
                    },
                    child: const Text('Criar novo artista', style: TextStyle(color: Color(0xFF1DB954))),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final titulo = _novoAlbumTituloController.text.trim();
                    final artistaId = _selectedArtistaId;
                    final capaUrl = _novoAlbumCapaUrlController.text.trim();
                    if (titulo.isEmpty || artistaId == null) {
                      return;
                    }
                    final artistaNome = _findArtista(artistaId)?.nome ?? '';
                    _createAlbum(titulo, capaUrl, artistaNome);
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: const Color(0xFF1DB954),
                  ),
                  child: const Text('Salvar álbum'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Site Musica'),
        centerTitle: true,
        backgroundColor: const Color(0xFF121418),
      ),
      body: FutureBuilder<void>(
        future: _homeFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Erro ao carregar a lista de músicas.',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      snapshot.error.toString(),
                      style: TextStyle(color: Colors.grey[400]),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {});
                      },
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (_musicas.isEmpty) {
            return const Center(
              child: Text(
                'Nenhuma música disponível no momento.',
                style: TextStyle(color: Colors.white70),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.only(bottom: 120, top: 8),
            itemCount: _musicas.length,
            separatorBuilder: (context, index) => const Divider(color: Colors.grey, height: 1),
            itemBuilder: (context, index) {
              final musica = _musicas[index];
              final album = _findAlbum(musica.albumId);
              final artista = _findArtista(musica.artistaId);
              return MusicaTile(
                albumCoverUrl: album?.capaUrl ?? '',
                titulo: musica.titulo,
                subtitulo: 'Álbum: ${album?.titulo ?? 'Desconhecido'} • ${artista?.nome ?? 'Artista desconhecido'}',
                onPlay: () => _tocarMusica(musica),
              );
            },
          );
        },
      ),
      bottomNavigationBar: PlayerBottomBar(
        musicaAtual: _musicaAtual,
        artistaNome: _musicaAtual != null ? _findArtista(_musicaAtual!.artistaId)?.nome : null,
        isPlaying: _isPlaying,
        onPlayPause: _togglePlayPause,
        onNext: () => _proximaMusica(_musicas),
        onPrevious: () => _musicaAnterior(_musicas),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddMusicSheet,
        backgroundColor: const Color(0xFF1DB954),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
