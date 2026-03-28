class Restaurant {
  final String id;
  final String name;
  final String location;
  final String hours;
  final String image;
  final double rating;

  Restaurant({
    required this.id,
    required this.name,
    required this.location,
    required this.hours,
    required this.image,
    required this.rating,
  });

  factory Restaurant.fromMap(Map<String, dynamic> map) {
    return Restaurant(
      id: map['id'],
      name: map['name'],
      location: map['location'],
      hours: map['hours'],
      image: map['image'],
      rating: (map['rating'] as num).toDouble(),
    );
  }
}
