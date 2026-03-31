class PropertyModel {
  final String id;
  final String title;
  final String location;
  final String imageUrl;
  final double rating;
  final int reviews;
  final double price;
  final String distance;
  final String dates;
  final bool isSuperhost;
  final List<String> images;
  final String propertyType;
  final int guests;
  final int bedrooms;
  final int beds;
  final int bathrooms;
  final List<String> amenities;
  final String description;
  final String hostName;
  final String hostImage;
  final bool isFavorite;

  PropertyModel({
    required this.id,
    required this.title,
    required this.location,
    required this.imageUrl,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.distance,
    required this.dates,
    this.isSuperhost = false,
    required this.images,
    required this.propertyType,
    required this.guests,
    required this.bedrooms,
    required this.beds,
    required this.bathrooms,
    required this.amenities,
    required this.description,
    required this.hostName,
    required this.hostImage,
    this.isFavorite = false,
  });
}
