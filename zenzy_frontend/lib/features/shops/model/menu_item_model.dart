class MenuItemModel {
  final String name;
  final double price;
  final String? photoUrl;

  const MenuItemModel({
    required this.name,
    required this.price,
    this.photoUrl,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      photoUrl: json['photo_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'photo_url': photoUrl,
    };
  }
}