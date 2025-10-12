class DishService {
  // Mapping từ ingredient tiếng Anh (YOLO detect) sang tiếng Việt (API)
  static const Map<String, String> _ingredientMap = {
    "beef": "thịt bò",
    "bell_pepper": "ớt chuông", 
    "cabbage": "bắp cải",
    "carrot": "cà rốt",
    "cauliflower": "súp lơ",
    "chicken": "thịt gà",
    "cucumber": "dưa leo",
    "egg": "trứng",
    "fish": "cá",
    "garlic": "tỏi",
    "ginger": "gừng",
    "kumquat": "quất",
    "lemon": "chanh",
    "onion": "hành tây",
    "pork": "thịt heo",
    "potato": "khoai tây",
    "shrimp": "tôm",
    "small_pepper": "ớt",
    "tofu": "đậu phụ",
    "tomato": "cà chua"
  };

  /// Convert ingredient từ tiếng Anh sang tiếng Việt
  static String convertIngredientToVietnamese(String englishIngredient) {
    // Normalize input (lowercase, trim)
    final normalized = englishIngredient.toLowerCase().trim();
    
    // Return Vietnamese equivalent or original if not found
    return _ingredientMap[normalized] ?? englishIngredient;
  }

  /// Convert danh sách ingredients từ tiếng Anh sang tiếng Việt
  static List<String> convertIngredientsToVietnamese(List<String> englishIngredients) {
    return englishIngredients
        .map((ingredient) => convertIngredientToVietnamese(ingredient))
        .toList();
  }

  /// Normalizes ingredient names for better matching
  static String normalizeIngredientName(String ingredientName) {
    final normalized = ingredientName.toLowerCase().trim();
    
    // First try to convert to Vietnamese using our ingredient map
    final vietnameseIngredient = _ingredientMap[normalized];
    if (vietnameseIngredient != null) {
      return vietnameseIngredient;
    }
    
    // Fallback: Map common YOLO detection names to ingredient names
    final ingredientMappings = {
      'person': '',
      'bicycle': '',
      'car': '',
      'motorcycle': '',
      'airplane': '',
      'bus': '',
      'train': '',
      'truck': '',
      'boat': '',
      'traffic light': '',
      'fire hydrant': '',
      'stop sign': '',
      'parking meter': '',
      'bench': '',
      'bird': 'chicken',
      'cat': '',
      'dog': '',
      'horse': '',
      'sheep': '',
      'cow': 'beef',
      'elephant': '',
      'bear': '',
      'zebra': '',
      'giraffe': '',
      'backpack': '',
      'umbrella': '',
      'handbag': '',
      'tie': '',
      'suitcase': '',
      'frisbee': '',
      'skis': '',
      'snowboard': '',
      'sports ball': '',
      'kite': '',
      'baseball bat': '',
      'baseball glove': '',
      'skateboard': '',
      'surfboard': '',
      'tennis racket': '',
      'bottle': '',
      'wine glass': '',
      'cup': '',
      'fork': '',
      'knife': '',
      'spoon': '',
      'bowl': '',
      'banana': 'banana',
      'apple': 'apple',
      'sandwich': 'bread',
      'orange': 'orange',
      'broccoli': 'broccoli',
      'carrot': 'carrot',
      'hot dog': 'sausage',
      'pizza': 'cheese',
      'donut': '',
      'cake': '',
    };

    return ingredientMappings[normalized] ?? normalized;
  }
}