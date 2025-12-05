// lib/Screens/StatScreen.dart
import 'package:flutter/material.dart';
import 'package:mobile2025/Entites/User.dart';
import 'package:mobile2025/Services/database_helper.dart';
import 'package:mobile2025/Services/theme_service.dart';
import 'package:mobile2025/Entites/content.dart';

class StatScreen extends StatefulWidget {
  final User user;
  const StatScreen({super.key, required this.user});

  @override
  State<StatScreen> createState() => _StatScreenState();
}

class _StatScreenState extends State<StatScreen> {
  final _db = DatabaseHelper();

  int _statCount = 0;
  int _statViews = 0;
  int _statLikes = 0;
  bool _loading = true;

  // Données complètes pour les graphes
  List<Content> _contents = [];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final data = await _db.getPublicContents();
    final contents = data.map(Content.fromMap).toList();

    setState(() {
      _contents = contents;
      _statCount = contents.length;
      _statViews = contents.fold(0, (s, x) => s + x.views);
      _statLikes = contents.fold(0, (s, x) => s + x.likes);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Statistiques'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: const [ThemeToggleAction()],
      ),
      backgroundColor: const Color(0xFFF9F9FF),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Text(
                        'Statistiques des contenus',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildBarChart(
                      title: 'Top 5 par vues',
                      items: _topBy((c) => c.views, count: 5),
                      valueOf: (c) => c.views,
                      color: Colors.deepPurple,
                    ),
                    const SizedBox(height: 16),
                    _buildBarChart(
                      title: 'Top 5 par likes',
                      items: _topBy((c) => c.likes, count: 5),
                      valueOf: (c) => c.likes,
                      color: Colors.pinkAccent,
                    ),
                    const SizedBox(height: 16),
                    _buildListStatsRow(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
    );
  }

  // --- Statistiques de contenu (totales) ---
  Widget _buildListStatsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(child: _buildMiniStat('Contenus', '$_statCount', Icons.library_music)),
          const SizedBox(width: 12),
          Expanded(child: _buildMiniStat('Vues', _formatNum(_statViews), Icons.visibility)),
          const SizedBox(width: 12),
          Expanded(child: _buildMiniStat('Likes', _formatNum(_statLikes), Icons.favorite)),
        ],
      ),
    );

  }

  // --- Helpers graphiques simples (barres) ---
  List<Content> _topBy(int Function(Content c) selector, {int count = 5}) {
    final list = List<Content>.from(_contents);
    list.sort((a, b) => selector(b).compareTo(selector(a)));
    return list.take(count).toList();
  }

  Widget _buildBarChart({
    required String title,
    required List<Content> items,
    required int Function(Content) valueOf,
    required Color color,
  }) {
    final maxVal = items.isEmpty ? 0 : items.map(valueOf).reduce((a, b) => a > b ? a : b);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          ...items.map((c) => _barItem(c.title, valueOf(c), maxVal, color)).toList(),
        ],
      ),
    );
  }

  Widget _barItem(String label, int value, int maxValue, Color color) {
    final ratio = maxValue == 0 ? 0.0 : value / maxValue;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[700])),
              ),
              const SizedBox(width: 8),
              Text(_formatNum(value), style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Container(height: 14, color: Colors.grey[200]),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: ratio.clamp(0.0, 1.0),
                  child: Container(height: 14, color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildMiniStat(String title, String value, IconData icon) {
    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.deepPurple, size: 20),
            const SizedBox(height: 4),
            Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  String _formatNum(int n) {
    if (n >= 1000000) return '${(n / 1000000).toStringAsFixed(1)}M';
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }
}

