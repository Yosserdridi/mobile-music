// lib/Screens/favorites_page.dart
import 'package:flutter/material.dart';
import 'dart:io';

import '../Services/database_helper.dart';
import '../Entites/content.dart';
import '../Services/audio_player_service';

import 'package:mobile2025/Services/theme_service.dart';


class FavoritesPage extends StatefulWidget {
  final String userId;

  const FavoritesPage({super.key, required this.userId});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final AudioPlayerService _player = AudioPlayerService();

  Future<void> _openReviews(Content content) async {
    final initialReviews = await _dbHelper.getContentReviews(content.id);
    final TextEditingController commentController = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        var reviews = List<Map<String, dynamic>>.from(initialReviews);
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Avis sur "${content.title}"',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  if (reviews.isEmpty)
                    const Text('Aucun avis pour le moment'),
                  if (reviews.isNotEmpty)
                    SizedBox(
                      height: 200,
                      child: ListView.separated(
                        itemCount: reviews.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (_, index) {
                          final r = reviews[index];
                          final comment = (r['comment'] as String?) ?? '';
                          final rating = (r['rating'] as int?) ?? 0;
                          return ListTile(
                            leading: rating > 0
                                ? const Icon(Icons.star, color: Colors.amber, size: 20)
                                : null,
                            title: Text(
                              comment.isEmpty ? '(Sans commentaire)' : comment,
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: commentController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Votre avis (commentaire)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: () async {
                        final text = commentController.text.trim();
                        if (text.isEmpty) return;
                        await _dbHelper.setReaction(
                          widget.userId,
                          content.id,
                          5,
                          comment: text,
                        );
                        final updated = await _dbHelper.getContentReviews(content.id);
                        setModalState(() {
                          reviews = updated;
                          commentController.clear();
                        });
                        await _loadFavoritesData();
                      },
                      child: const Text('Publier'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }


  // Map<Content, String> : Contenu -> Nom de la Playlist
  Map<Content, String> _favoritesWithPlaylist = {};
  // Map<String, double> : ContentID -> Note Moyenne (pour les étoiles)
  Map<String, double> _averageRatings = {};
  // Collections intelligentes (comptages)
  Map<String, int> _genreCounts = {};
  Map<String, int> _artistCounts = {};
  Map<String, int> _durationCounts = {};

  // Filtre IA actif
  String? _smartType; // 'genre' | 'artist' | 'duration'
  String? _smartValue;


  List<String> _playlists = [];
  bool _isLoading = true;
  late String _currentUserId;
  String _selectedPlaylist = 'Mes Favoris';

  @override
  void initState() {
    super.initState();
    _currentUserId = widget.userId;
    _loadFavoritesData();
  }

  Future<void> _loadFavoritesData() async {
    setState(() => _isLoading = true);

    // 1. Récupère les favoris (JOIN)
    final favoriteMaps = await _dbHelper.getUserFavoritesDetails(_currentUserId);

    // 2. Récupère les noms de playlists
    final allPlaylists = await _dbHelper.getUserPlaylists(_currentUserId);

    Map<Content, String> tempFavorites = {};
    Map<String, double> tempRatings = {};

    // 4. Comptages pour Collections Intelligentes
    final genreRows = await _dbHelper.getFavoriteGenreCounts(_currentUserId);
    final artistRows = await _dbHelper.getFavoriteArtistCounts(_currentUserId);
    final bucketRows = await _dbHelper.getFavoriteDurationBuckets(_currentUserId);

    final Map<String, int> genreCounts = {
      for (final r in genreRows)
        (r['genre'] as String? ?? 'Inconnu'): (r['total'] as num?)?.toInt() ?? 0,
    };
    final Map<String, int> artistCounts = {
      for (final r in artistRows)
        (r['artist'] as String? ?? 'Inconnu'): (r['total'] as num?)?.toInt() ?? 0,
    };
    final Map<String, int> durationCounts = {
      for (final r in bucketRows)
        (r['bucket'] as String? ?? 'Inconnue'): (r['total'] as num?)?.toInt() ?? 0,
    };

    for (var map in favoriteMaps) {
      final content = Content.fromMap(map);
      final playlistName = map['playlist'] as String? ?? 'Mes Favoris';
      tempFavorites[content] = playlistName;

      // 3. Récupère la note moyenne (Module 4)
      final avgRating = await _dbHelper.getAverageRating(content.id);
      tempRatings[content.id] = avgRating;
    }

    setState(() {
      _favoritesWithPlaylist = tempFavorites;
      _averageRatings = tempRatings; // Stocke les notes

      // Mises à jour collections intelligentes
      _genreCounts = genreCounts;
      _artistCounts = artistCounts;
      _durationCounts = durationCounts;

      Set<String> uniquePlaylists = {'Mes Favoris'};
      uniquePlaylists.addAll(allPlaylists);
      _playlists = uniquePlaylists.toList();
      _isLoading = false;

      if (!_playlists.contains(_selectedPlaylist)) {
        _selectedPlaylist = 'Mes Favoris';
      }

      // Valider le filtre IA courant
      if (_smartType != null && _smartValue != null) {
        final bool valid =
            (_smartType == 'genre' && _genreCounts.containsKey(_smartValue)) ||
            (_smartType == 'artist' && _artistCounts.containsKey(_smartValue)) ||
            (_smartType == 'duration' && _durationCounts.containsKey(_smartValue));
        if (!valid) {
          _smartType = null;
          _smartValue = null;
        }
      }
    });
  }

  // ... (Les fonctions _showCreatePlaylistDialog, _showSnackbar, _toggleFavorite
  // restent identiques, elles utilisent déjà _currentUserId)
  Future<void> _showCreatePlaylistDialog() async {
    final TextEditingController controller = TextEditingController();
    final newPlaylistName = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Créer une nouvelle playlist'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Nom de la playlist'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) Navigator.pop(ctx, controller.text);
            },
            child: const Text('Créer'),
          ),
        ],
      ),
    );

    if (newPlaylistName != null && newPlaylistName.isNotEmpty) {
      // Crée la playlist en ajoutant un contenu factice (c1)
      // toggleFavorite retourne true si ajouté, false si retiré
      await _dbHelper.toggleFavorite(_currentUserId, 'c1', newPlaylistName);

      _showSnackbar('Playlist "$newPlaylistName" créée.');
      _selectedPlaylist = newPlaylistName;
      _loadFavoritesData();
    }
  }

  void _showSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
    }
  }

  Future<void> _toggleFavorite(Content content, String playlistName) async {
    final added = await _dbHelper.toggleFavorite(_currentUserId, content.id, playlistName);

    Map<String, dynamic>? rec;
    String msg = added
        ? '"${content.title}" ajouté dans "$playlistName".'
        : '"${content.title}" retiré de "$playlistName".';

    if (added) {
      rec = await _dbHelper.getQuickRecommendation(content.id, _currentUserId);
      if (rec != null) {
        final rTitle = rec['title'] as String? ?? 'un autre titre';
        final rArtist = rec['artist'] as String? ?? '';
        msg = 'Ajouté ! Vous aimerez peut-être aussi "$rTitle"${rArtist.isNotEmpty ? ' de $rArtist' : ''}.';
      }
    }

    if (!mounted) return;
    final snack = SnackBar(
      content: Text(msg),
      action: (rec != null)
          ? SnackBarAction(
              label: 'Voir',
              onPressed: () async {
                final rc = Content.fromMap(rec!);
                await _player.playContent(rc);
                final isFav = await _dbHelper.isFavorite(_currentUserId, rc.id);
                if (!mounted) return;
                await showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  builder: (_) {
                    return SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            ListTile(
                              leading: const Icon(Icons.music_note),
                              title: Text(rc.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Text(rc.artist ?? 'Inconnu'),
                            ),
                            const SizedBox(height: 8),
                            if (!isFav)
                              ElevatedButton.icon(
                                icon: const Icon(Icons.favorite_border),
                                label: const Text('Ajouter aux favoris'),
                                onPressed: () async {
                                  final added = await _dbHelper.toggleFavorite(_currentUserId, rc.id, 'Mes Favoris');
                                  if (!mounted) return;
                                  Navigator.of(context).pop();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(added ? 'Ajouté à "Mes Favoris"' : 'Déjà dans vos favoris')),
                                  );
                                  await _loadFavoritesData();
                                },
                              )
                            else
                              const Text('Déjà dans vos favoris', textAlign: TextAlign.center),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            )
          : null,
    );
    ScaffoldMessenger.of(context).showSnackBar(snack);

    await _loadFavoritesData();
  }

  @override
  Widget build(BuildContext context) {
    // Filtrer les contenus basés sur la playlist sélectionnée puis appliquer le filtre IA éventuel
    var filteredContents = _favoritesWithPlaylist.entries
        .where((entry) => entry.value == _selectedPlaylist)
        .map((entry) => entry.key)
        .toList();

    if (_smartType != null && _smartValue != null) {
      filteredContents = filteredContents.where((c) {
        switch (_smartType) {
          case 'genre':
            return (c.genre ?? '') == _smartValue;
          case 'artist':
            return (c.artist ?? '') == _smartValue;
          case 'duration':
            return _bucketForDuration(c.duration) == _smartValue;
          default:
            return true;
        }
      }).toList();
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Mes Favoris'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        centerTitle: false,
        actions: [
          // Bouton thème
          const ThemeToggleAction(),
          const SizedBox(width: 8),
          // Menu déroulant
          DropdownButton<String>(
            value: _selectedPlaylist,
            icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
            dropdownColor: Colors.deepPurple[700],
            style: const TextStyle(color: Colors.white),
            underline: Container(color: Colors.transparent),
            items: _playlists.map((String playlist) {
              return DropdownMenuItem<String>(
                value: playlist,
                child: Text(playlist, style: const TextStyle(color: Colors.white)),
              );
            }).toList(),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() { _selectedPlaylist = newValue; });
              }
            },
          ),
          // Bouton "Créer"
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreatePlaylistDialog,
            tooltip: 'Créer une playlist',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        color: const Color(0xFFF9F9FF), // Fond clair
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.deepPurple))
            : Column(
                children: [
                  _buildSmartCollections(),
                  Expanded(
                    child: filteredContents.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.music_off, size: 60, color: Colors.grey[400]),
                                const SizedBox(height: 10),
                                Text(
                                  'Aucun contenu dans "$_selectedPlaylist"${_smartType != null ? " (filtre $_smartType: $_smartValue)" : ""}',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: filteredContents.length,
                            itemBuilder: (context, index) {
                              final content = filteredContents[index];
                              final rating = _averageRatings[content.id] ?? 0.0;

                              return _buildContentTile(
                                content: content,
                                rating: rating, // Passe la note
                                onRemove: () => _toggleFavorite(content, _selectedPlaylist),
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }
  // Collections Intelligentes (UI)
  Widget _buildSmartCollections() {
    final bool hasAny =
        _genreCounts.isNotEmpty || _artistCounts.isNotEmpty || _durationCounts.isNotEmpty;
    if (!hasAny) return const SizedBox.shrink();

    List<Widget> buildChips(Map<String, int> counts, String type, Color color) {
      final entries = counts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      return entries.take(5).map((e) {
        final selected = _smartType == type && _smartValue == e.key;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4.0),
          child: ChoiceChip(
            label: Text('${e.key} (${e.value})'),
            selected: selected,
            onSelected: (sel) {
              setState(() {
                if (sel) {
                  _smartType = type;
                  _smartValue = e.key;
                } else {
                  _smartType = null;
                  _smartValue = null;
                }
              });
            },
            // ignore: deprecated_member_use
            selectedColor: color.withOpacity(0.25),
            backgroundColor: Colors.grey[200],
            labelStyle: const TextStyle(color: Colors.black87),
          ),
        );
      }).toList();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Row(
            children: [
              const Text(
                'Collections intelligentes',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              if (_smartType != null)
                TextButton.icon(
                  onPressed: () => setState(() { _smartType = null; _smartValue = null; }),
                  icon: const Icon(Icons.clear, size: 16),
                  label: const Text('Effacer le filtre'),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 46,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ...buildChips(_genreCounts, 'genre', Colors.deepPurple),
                ...buildChips(_artistCounts, 'artist', Colors.indigo),
                ...buildChips(_durationCounts, 'duration', Colors.teal),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _bucketForDuration(int? seconds) {
    if (seconds == null) return 'Inconnue';
    if (seconds < 180) return 'Courts (<3min)';
    if (seconds <= 300) return 'Moyens (3-5min)';
    return 'Longs (>5min)';
  }
  // Résout l'image de couverture à partir de l'URL (réseau / fichier / asset)
  ImageProvider? _resolveCoverImage(String? coverUrl) {
    if (coverUrl == null) return null;
    final v = coverUrl.trim();
    if (v.isEmpty) return null;
    if (v.startsWith('http://') || v.startsWith('https://')) {
      return NetworkImage(v);
    }
    // Fichier local
    try {
      final f = File(v);
      if (f.existsSync()) return FileImage(f);
    } catch (_) {}
    // Asset
    if (v.startsWith('assets/') || v.startsWith('lib/assets/')) {
      return AssetImage(v);
    }
    return null;
  }



  // WIDGET MODERNE (Style Clair + Étoiles)
  Widget _buildContentTile({
    required Content content,
    required double rating,
    required VoidCallback onRemove,
  }) {
    final imageProvider = _resolveCoverImage(content.coverUrl);
    return Card(

      margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 12.0),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Row(
          children: [
            // Image de couverture
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.deepPurple[100],
                image: imageProvider != null
                    ? DecorationImage(image: imageProvider, fit: BoxFit.cover)
                    : null,
              ),
              child: imageProvider == null
                  ? Icon(Icons.music_note, color: Colors.deepPurple[700])
                  : null,
            ),
            const SizedBox(width: 16),
            // Titre, Artiste, et Étoiles
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    content.title,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${content.type} • ${content.views} vues',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                  // Intégration des Étoiles (Module 4)
                  if (rating > 0)
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber[700], size: 16),
                        const SizedBox(width: 4),
                        Text(
                          rating.toStringAsFixed(1),
	                  style: TextStyle(color: Colors.grey[800], fontSize: 12, fontWeight: FontWeight.bold),
	                        ),
	                      ],
	                    ),
	                ],
	              ),
	            ),
	            // Boutons Avis + Supprimer
	            Row(
	              mainAxisSize: MainAxisSize.min,
	              children: [
	                IconButton(
	                  icon: const Icon(Icons.comment, color: Colors.blueAccent),
	                  tooltip: 'Voir les avis',
	                  onPressed: () => _openReviews(content),
	                ),
	                IconButton(
	                  icon: const Icon(Icons.delete, color: Colors.redAccent),
	                  onPressed: onRemove,
	                  tooltip: 'Retirer de la playlist',
	                ),
	              ],
	            ),
          ],
        ),
      ),
    );
  }
}