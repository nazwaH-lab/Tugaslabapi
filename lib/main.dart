import 'package:flutter/material.dart';
import 'package:tugas4/API/api_service.dart';
import 'package:tugas4/models/meal_model.dart';

void main() {
  runApp(const MealApp());
}

class MealApp extends StatelessWidget {
  const MealApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "📰 Beita Hot!",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const MealHomePage(),
    );
  }
}

class MealHomePage extends StatefulWidget {
  const MealHomePage({super.key});

  @override
  State<MealHomePage> createState() => _MealHomePageState();
}

class _MealHomePageState extends State<MealHomePage> {
  late Future<List<Meal>> _mealsFuture;
  final ScrollController _scrollController = ScrollController();
  bool _showBackToTopButton = false;

  @override
  void initState() {
    super.initState();
    _mealsFuture = ApiService().fetchMeals();

    // Pantau scroll agar tombol "kembali ke atas" muncul atau hilang
    _scrollController.addListener(() {
      if (_scrollController.offset >= 400 && !_showBackToTopButton) {
        setState(() => _showBackToTopButton = true);
      } else if (_scrollController.offset < 400 && _showBackToTopButton) {
        setState(() => _showBackToTopButton = false);
      }
    });
  }

  // 🔄 Tarik ke bawah atau tekan tombol reload
  Future<void> _refreshMeals() async {
  setState(() {
    _mealsFuture = ApiService().fetchMeals();
  });

  // Pastikan tombol disembunyikan setelah refresh
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) {
      setState(() => _showBackToTopButton = false);
    }
  });
}


  // ⬆️ Scroll kembali ke atas
 // ⬆️ Scroll kembali ke atas
void _scrollToTop() async {
  await _scrollController.animateTo(
    0,
    duration: const Duration(milliseconds: 500),
    curve: Curves.easeInOut,
  );

  // Setelah animasi selesai, sembunyikan tombol
  if (mounted) {
    setState(() => _showBackToTopButton = false);
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 186, 62, 151),
      appBar: AppBar(
       backgroundColor: const Color.fromARGB(255, 82, 130, 197),
        title: const Text("📰 Carita Anyar Yeuh", style: TextStyle(color: Colors.white),),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            color: const Color.fromARGB(255, 255, 255, 255),
            tooltip: "Muat Ulang Berita",
            onPressed: _refreshMeals,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshMeals,
        child: FutureBuilder<List<Meal>>(
          future: _mealsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Terjadi kesalahan: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              );
            } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
              final meals = snapshot.data!;
              return ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: meals.length,
                itemBuilder: (context, index) {
                  final meal = meals[index];
                  return Card(
                    margin: const EdgeInsets.all(12),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (meal.imageUrl != null)
                            Image.network(
                              meal.imageUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.broken_image, size: 100),
                            )
                          else
                            const SizedBox(
                              height: 100,
                              child: Center(child: Text("Gambar tidak tersedia")),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            meal.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 6),
                          if (meal.description != null)
                            Text(
                              meal.description!,
                              style: const TextStyle(fontSize: 14),
                            ),
                          if (meal.url != null)
                            TextButton(
                              onPressed: () {
                                // TODO: tambahkan url_launcher untuk buka link berita
                              },
                              child: const Text("Baca Selengkapnya"),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            } else {
              return const Center(child: Text('Tidak Ada Berita'));
            }
          },
        ),
      ),
      floatingActionButton: _showBackToTopButton
          ? FloatingActionButton(
              onPressed: _scrollToTop,
              child: const Icon(Icons.arrow_upward),
            )
          : null,
    );
  }
}
