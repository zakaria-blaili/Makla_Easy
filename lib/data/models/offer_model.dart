class Offer {
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final String image;
  final double price;
  final int quantity;

  Offer({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.image,
    required this.price,
    this.quantity = 1,
  });

  Offer copyWith({int? quantity}) {
    return Offer(
      id: id,
      restaurantId: restaurantId,
      name: name,
      description: description,
      image: image,
      price: price,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'restaurantId': restaurantId,
      'name': name,
      'description': description,
      'image': image,
      'price': price,
      'quantity': quantity,
    };
  }

  factory Offer.fromMap(Map<String, dynamic> map) {
    return Offer(
      id: map['id'],
      restaurantId: map['restaurantId'],
      name: map['name'],
      description: map['description'],
      image: map['image'],
      price: (map['price'] as num).toDouble(),
      quantity: map['quantity'] ?? 1,
    );
  }
}
