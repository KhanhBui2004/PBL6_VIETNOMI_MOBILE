class Detail {
  final int id;
  final String dishName;
  final String description;
  final String type;
  final String servingSize;
  final String cookingTime;
  final String ingredients;
  final String cookingMethod;
  final int calo;
  final int fat;
  final int fiber;
  final int sugar;
  final int protein;
  final String imgUrl;
  final DateTime createAt;
  final DateTime updateAt;
  final DateTime? deleteAt;

  Detail({
    required this.id,
    required this.dishName,
    required this.description,
    required this.type,
    required this.servingSize,
    required this.cookingTime,
    required this.ingredients,
    required this.cookingMethod,
    required this.calo,
    required this.fat,
    required this.fiber,
    required this.sugar,
    required this.protein,
    required this.imgUrl,
    required this.createAt,
    required this.updateAt,
    this.deleteAt,
  });

  factory Detail.fromJson(Map<String, dynamic> json) => Detail(
    id: json['id'] ?? 0,
    dishName: json['dishName'] ?? '',
    description: json['description'] ?? '',
    type: json['type'] ?? '',
    servingSize: json['servingSize'] ?? '',
    cookingTime: json['cookingTime'] ?? '',
    ingredients: json['ingredients'] ?? '',
    cookingMethod: json['cookingMethod'] ?? '',
    calo: json['calo'] ?? 0,
    fat: json['fat'] ?? 0,
    fiber: json['fiber'] ?? 0,
    sugar: json['sugar'] ?? 0,
    protein: json['protein'] ?? 0,
    imgUrl: json['imgUrl'] ?? '',
    createAt: DateTime.tryParse(json['createAt'] ?? '') ?? DateTime.now(),
    updateAt: DateTime.tryParse(json['updateAt'] ?? '') ?? DateTime.now(),
    deleteAt: json['deleteAt'] != null
        ? DateTime.tryParse(json['deleteAt'])
        : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'dishName': dishName,
    'description': description,
    'type': type,
    'servingSize': servingSize,
    'cookingTime': cookingTime,
    'ingredients': ingredients,
    'cookingMethod': cookingMethod,
    'calo': calo,
    'fat': fat,
    'fiber': fiber,
    'sugar': sugar,
    'protein': protein,
    'imgUrl': imgUrl,
    'createAt': createAt.toIso8601String(),
    'updateAt': updateAt.toIso8601String(),
    'deleteAt': deleteAt?.toIso8601String(),
  };
}
