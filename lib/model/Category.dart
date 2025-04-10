class Category {
  final int id;
  final String name;

  Category({required this.id, required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    if (json.containsKey('id') && json.containsKey('name')) {
      return Category(id: json['id'] as int, name: json['name'] as String);
    } else {
      throw ArgumentError('Invalid JSON data for Category');
    }
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name};
  }

  Category copyWith({int? id, String? name}) {
    return Category(id: id ?? this.id, name: name ?? this.name);
  }
}
