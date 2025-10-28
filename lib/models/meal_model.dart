class Meal {
  final String title;
  final String? imageUrl;
  final String? description;
  final String? url;

  Meal({
    required this.title,
    this.imageUrl,
    this.description,
    this.url,
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    return Meal(
      title: json['title'] ?? 'Tanpa Judul',
      imageUrl: json['urlToImage'],
      description: json['description'],
      url: json['url'],
    );
  }
}
