class Place {
  const Place({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
  });

  final int id;
  final String name;
  final String imageUrl;
  final double rating;

  factory Place.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final imageUrl = json['imageUrl'];
    final rating = json['rating'];
    if (id is! int ||
        name is! String ||
        name.trim().isEmpty ||
        imageUrl is! String ||
        imageUrl.trim().isEmpty ||
        rating is! num ||
        !rating.isFinite ||
        rating < 0 ||
        rating > 5) {
      throw const FormatException('Invalid destination data.');
    }
    return Place(
      id: id,
      name: name,
      imageUrl: imageUrl,
      rating: rating.toDouble(),
    );
  }
}
