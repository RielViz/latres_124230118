import 'package:flutter/material.dart';
import '../model/amiibo_model.dart';
import '../service/amiibo_service.dart';

// Ubah menjadi StatefulWidget agar bisa update icon secara dinamis
class DetailScreen extends StatefulWidget {
  final Amiibo amiibo;
  const DetailScreen({super.key, required this.amiibo});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final AmiiboService _service = AmiiboService();
  
  // Status apakah item ini favorit atau tidak
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  // 1. Cek status awal saat halaman dibuka
  Future<void> _checkFavoriteStatus() async {
    final favorites = await _service.getFavorites();
    bool found = favorites.any((item) => item.id == widget.amiibo.id);
    
    if (mounted) {
      setState(() {
        _isFavorite = found;
      });
    }
  }

  // 2. Fungsi Toggle (Tambah/Hapus)
  void _toggleFavorite() async {
    if (_isFavorite) {
      await _service.removeFavorite(widget.amiibo.id);
      setState(() {
        _isFavorite = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.amiibo.name} removed from favorites.')),
      );
    } else {
      await _service.addFavorite(widget.amiibo);
      setState(() {
        _isFavorite = true;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.amiibo.name} added to favorites!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Amiibo Details'),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
            onPressed: _toggleFavorite, 
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Image.network(widget.amiibo.image, height: 200, errorBuilder: (_,__,___)=> const Icon(Icons.error, size: 50))),
            const SizedBox(height: 20),
            Text(widget.amiibo.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const Divider(),
            _buildRow('Amiibo Series', widget.amiibo.amiiboSeries),
            _buildRow('Character', widget.amiibo.character),
            _buildRow('Game Series', widget.amiibo.gameSeries),
            _buildRow('Type', widget.amiibo.type),
            _buildRow('Head', widget.amiibo.head),
            _buildRow('Tail', widget.amiibo.tail),
            const SizedBox(height: 20),
            const Text("Release Dates", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo)),
            const Divider(),
            if (widget.amiibo.release != null)
              ...widget.amiibo.release!.entries.map((e) => _buildRow(e.key, e.value.toString())),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(value),
        ],
      ),
    );
  }
}