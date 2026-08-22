class Vehicle {
  final int id;
  final String title;
  final double price;
  final int year;
  final int mileage;
  final String category;
  final String fuel;
  final String? description;
  final String? options;
  final List<String> imagesUrl;

  Vehicle({
    required this.id,
    required this.title,
    required this.price,
    required this.year,
    required this.mileage,
    required this.category,
    required this.fuel,
    this.description,
    this.options,
    required this.imagesUrl,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    List<String> loadedImages = [];

    if (json['vehicule_images'] != null &&
        (json['vehicule_images'] as List).isNotEmpty) {
      for (var img in json['vehicule_images']) {
        if (img['image_name'] != null) {
          loadedImages.add(
            'http://vparrotwebapp.technidan.com/images/vehicules/${img['image_name']}',
          );
        }
      }
    }

    return Vehicle(
      id: json['id'],
      title: json['titre'],
      price: (json['prix'] as num).toDouble(),
      year: json['annee'],
      mileage: json['kilometrage'],
      category: json['categorie']['libelle'],
      fuel: json['carburant']['libelle'],
      description: json['description'],
      options: json['options'],
      imagesUrl: loadedImages,
    );
  }
}
