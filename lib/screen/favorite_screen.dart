import 'package:flutter/material.dart';
import '../model/amiibo_model.dart';
import '../service/amiibo_service.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final AmiiboService _service = AmiiboService();
  List<Amiibo> _favorites = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Fungsi refresh data saat halaman dibuka
  Future<void> _loadData() async {
    final data = await _service.getFavorites();
    setState(() {
      _favorites = data;
    });
  }

  void _removeItem(int index) async {
    final item = _favorites[index];
    await _service.removeFavorite(item.id);
    
    setState(() {
      _favorites.removeAt(index);
    });

    if (mounted) {
      // Soal 4c.4: Snackbar saat dihapus
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${item.name} removed from favorites.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      // Jika kosong tampilkan pesan
      body: _favorites.isEmpty 
          ? const Center(child: Text("No favorites yet"))
          : ListView.builder(
              itemCount: _favorites.length,
              itemBuilder: (context, index) {
                final item = _favorites[index];
                return Dismissible(
                  key: Key(item.id), // Kunci unik untuk animasi hapus
                  direction: DismissDirection.horizontal,
                  background: Container(
                    color: Colors.red, 
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (direction) {
                    _removeItem(index);
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: ListTile(
                      leading: Image.network(item.image, width: 50),
                      title: Text(item.name),
                      subtitle: Text(item.amiiboSeries),
                    ),
                  ),
                );
              },
            ),
    );
  }
}