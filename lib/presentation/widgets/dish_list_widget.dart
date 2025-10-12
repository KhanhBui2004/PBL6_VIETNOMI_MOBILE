import 'package:flutter/material.dart';
import '../../models/dish_model.dart';

class DishListWidget extends StatelessWidget {
  final List<DishModel> dishes;
  final List<String> detectedIngredients;

  const DishListWidget({
    super.key,
    required this.dishes,
    required this.detectedIngredients,
  });

  @override
  Widget build(BuildContext context) {
    if (dishes.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.restaurant_menu,
                size: 48,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 8),
              Text(
                detectedIngredients.isEmpty
                    ? 'Point camera at ingredients to see dish suggestions'
                    : 'No dishes found with detected ingredients',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 16,
                ),
                textAlign: TextAlign.center,
              ),
              if (detectedIngredients.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Detected: ${detectedIngredients.join(", ")}',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: dishes.length,
      itemBuilder: (context, index) {
        final dish = dishes[index];
        final matchPercentage = dish.getMatchPercentage(detectedIngredients);
        
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        dish.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getMatchColor(matchPercentage),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${matchPercentage.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                if (dish.description != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    dish.description!,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: dish.ingredientsList.map((ingredient) {
                    final isDetected = detectedIngredients.any((detected) =>
                        detected.toLowerCase().contains(ingredient.toLowerCase()) ||
                        ingredient.toLowerCase().contains(detected.toLowerCase()));
                    
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isDetected ? Colors.green[100] : Colors.grey[200],
                        border: Border.all(
                          color: isDetected ? Colors.green : Colors.grey[400]!,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        ingredient,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDetected ? Colors.green[800] : Colors.grey[700],
                          fontWeight: isDetected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getMatchColor(double percentage) {
    if (percentage >= 80) return Colors.green;
    if (percentage >= 60) return Colors.orange;
    if (percentage >= 40) return Colors.amber;
    return Colors.red;
  }
}