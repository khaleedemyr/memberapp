class Banner {
  final int id;
  final String title;
  final String? image;
  final String? description;
  final int sortOrder;

  Banner({
    required this.id,
    required this.title,
    this.image,
    this.description,
    required this.sortOrder,
  });

  factory Banner.fromJson(Map<String, dynamic> json) {
    return Banner(
      id: json['id'] as int,
      title: json['title'].toString(),
      image: json['image'] as String?,
      description: json['description'] as String?,
      sortOrder: json['sort_order'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image': image,
      'description': description,
      'sort_order': sortOrder,
    };
  }
}

