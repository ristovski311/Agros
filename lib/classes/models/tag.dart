class Tag {
  int? id;
  String name;

  Tag({this.id, required this.name});

  static Tag fromJson(Map json, int? id) =>
      Tag(id: id ?? (json['id'] as num?)?.toInt(), name: '${json['name']}');

  Map<String, Object?> toJson() => {'name': name};
}
