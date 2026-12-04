class City {
  final String id;
  final String name;
  final String zipCode;

  City({required this.id, required this.name, required this.zipCode});

  factory City.fromJson(Map<String, dynamic> json) {
    // Komerce API bisa pakai 'id', 'city_id', atau 'subdistrict_id'
    final id = (json['id'] ?? json['city_id'] ?? json['subdistrict_id'] ?? '').toString();
    final name = (json['name'] ?? json['city_name'] ?? json['subdistrict_name'] ?? '').toString();
    final zip = (json['zip_code'] ?? json['postal_code'] ?? '').toString();

    return City(id: id, name: name, zipCode: zip);
  }

  String get fullName => name;

  @override
  String toString() => name;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is City && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
