import 'package:flutter/material.dart';
import '../model/amiibo_model.dart';
import '../service/amiibo_service.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AmiiboService _service = AmiiboService();
  late Future<List<Amiibo>> _futureAmiibo;
  
  // 1. Variabel untuk menyimpan ID barang yang sudah di-love
  Set<String> _favoriteIds = {}; 

  @override
  void initState() {
    super.initState();
    _futureAmiibo = _service.fetchAmiiboList();
    _loadFavoriteIds(); // 2. Cek database lokal saat aplikasi dibuka
  }

  // Fungsi untuk memuat ID favorite dari local storage
  Future<void> _loadFavoriteIds() async {
    final favorites = await _service.getFavorites();
    if (mounted) {
      setState(() {
        // Kita ambil ID-nya saja agar mudah dicek nanti
        _favoriteIds = favorites.map((e) => e.id).toSet();
      });
    }
  }

  // 3. Logika Toggle (Tambah/Hapus)
  void _toggleFavorite(Amiibo amiibo) async {
    final isFavorite = _favoriteIds.contains(amiibo.id);

    if (isFavorite) {
      // Jika sudah ada, HAPUS
      await _service.removeFavorite(amiibo.id);
      setState(() {
        _favoriteIds.remove(amiibo.id);
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${amiibo.name} removed from favorites.')),
      );
    } else {
      // Jika belum ada, TAMBAH
      await _service.addFavorite(amiibo);
      setState(() {
        _favoriteIds.add(amiibo.id);
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${amiibo.name} added to favorites!')),
      );
    }
  }
  
  // Fungsi Refresh jika kembali dari halaman detail (opsional, biar sinkron)
  void _refreshFavorites() {
    _loadFavoriteIds();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nintendo Amiibo List')),
      body: FutureBuilder<List<Amiibo>>(
        future: _futureAmiibo,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No Data Found'));
          }

          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final amiibo = snapshot.data![index];
              
              // 4. Cek status apakah item ini ada di list favorite saya?
              final isFavorite = _favoriteIds.contains(amiibo.id);

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: ListTile(
                  leading: Image.network(
                    amiibo.image, 
                    width: 50, 
                    errorBuilder: (_,__,___)=> const Icon(Icons.error)
                  ),
                  title: Text(amiibo.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(amiibo.gameSeries),
                  trailing: IconButton(
                    // 5. Ubah Icon dan Warna berdasarkan status
                    icon: Icon(
                      isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: isFavorite ? Colors.red : null, // Merah jika favorite
                    ),
                    onPressed: () => _toggleFavorite(amiibo), // Panggil fungsi toggle
                  ),
                  onTap: () async {
                    // Navigasi ke detail, dan refresh favorite saat kembali
                    // (Siapa tahu user menghapus favorite dari dalam halaman detail)
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailScreen(amiibo: amiibo),
                      ),
                    );
                    _refreshFavorites(); 
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}