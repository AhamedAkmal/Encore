class CategoryModel {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final String? iconName;
  final String? colorCode;
  final String createdAt;
  final String updatedAt;

  const CategoryModel({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    this.iconName,
    this.colorCode,
    required this.createdAt,
    required this.updatedAt,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      iconName: json['icon_name'] as String?,
      colorCode: json['color_code'] as String?,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'iconName': iconName,
      'colorCode': colorCode,
    };
  }

  CategoryModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    String? iconName,
    String? colorCode,
    String? createdAt,
    String? updatedAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      colorCode: colorCode ?? this.colorCode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}