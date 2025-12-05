import 'package:flutter/material.dart';

import 'package:mobile2025/Entites/content.dart';
import 'package:mobile2025/Services/database_helper.dart';
import 'package:mobile2025/Services/youtube_music_service.dart';
import 'package:mobile2025/Screens/discover/youtube_player_page.dart';

class DiscoverMusicScreen extends StatefulWidget {
  final String userId;

  const DiscoverMusicScreen({super.key, required this.userId});

  @override
  State<DiscoverMusicScreen> createState() => _DiscoverMusicScreenState();
}

class _DiscoverMusicScreenState extends State<DiscoverMusicScreen> {
  final YoutubeMusicService _service = YoutubeMusicService();
  final TextEditingController _searchController = TextEditingController();
  final DatabaseHelper _db = DatabaseHelper();

  List<YoutubeTrack> _tracks = <YoutubeTrack>[];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPopular();
  }

  Future<void> _loadPopular() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final List<YoutubeTrack> results = await _service.fetchPopular();
      setState(() {
        _tracks = results;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  Future<void> _search() async {
    final String query = _searchController.text;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final List<YoutubeTrack> results = await _service.search(query);
      setState(() {
        _tracks = results;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addToFavorites(YoutubeTrack track) async {
    try {
      // 1) Créer/mettre à jour un Content local pour cette vidéo YouTube
      final content = Content(
        id: 'yt_${track.id}',
        type: 'audio',
        title: track.title,
        url: 'https://www.youtube.com/watch?v=${track.id}',
        coverUrl: track.thumbnailUrl,
        tags: const ['YouTube'],
      );

      await _db.addContent(content.toMap());

      // 2) Lier ce contenu aux favoris de l'utilisateur courant
      final added = await _db.toggleFavorite(widget.userId, content.id, 'Mes Favoris');

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            added ? 'Ajouté à "Mes Favoris"' : 'Retiré de "Mes Favoris"',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la mise à jour des favoris : $e')),
      );
    }
  }

  Future<void> _openReviewsForTrack(YoutubeTrack track) async {
    // S'assurer qu'un Content existe pour cette vidéo YouTube
    final content = Content(
      id: 'yt_${track.id}',
      type: 'audio',
      title: track.title,
      url: 'https://www.youtube.com/watch?v=${track.id}',
      coverUrl: track.thumbnailUrl,
      tags: const ['YouTube'],
    );
    await _db.addContent(content.toMap());

    final initialReviews = await _db.getContentReviews(content.id);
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
                    'Avis sur "${track.title}"',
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
                        await _db.setReaction(
                          widget.userId,
                          content.id,
                          5,
                          comment: text,
                        );
                        final updated = await _db.getContentReviews(content.id);
                        setModalState(() {
                          reviews = updated;
                          commentController.clear();
                        });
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Découvrir la musique YouTube'),
      ),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Rechercher une musique sur YouTube',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _search,
                ),
              ],
            ),
          ),
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text('Erreur : $_error'));
    }
    if (_tracks.isEmpty) {
      return const Center(child: Text('Aucune musique trouvée'));
    }
    return ListView.builder(
      itemCount: _tracks.length,
      itemBuilder: (BuildContext context, int index) {
        final YoutubeTrack track = _tracks[index];
        return ListTile(
          leading: Image.network(
            track.thumbnailUrl,
            width: 80,
            fit: BoxFit.cover,
          ),
          title: Text(
            track.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.comment, color: Colors.blueAccent),
                tooltip: 'Voir les avis',
                onPressed: () => _openReviewsForTrack(track),
              ),
              IconButton(
                icon: const Icon(Icons.favorite_border),
                onPressed: () => _addToFavorites(track),
              ),
            ],
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute<Widget>(
                builder: (_) => YoutubePlayerPage(videoId: track.id),
              ),
            );
          },
        );
      },
    );
  }
}

