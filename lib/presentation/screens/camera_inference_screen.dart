import 'package:flutter/material.dart';
import 'package:ultralytics_yolo/yolo_result.dart';
import 'package:ultralytics_yolo/yolo_view.dart';
import 'package:ultralytics_yolo/yolo_streaming_config.dart';
import '../../models/model_type.dart';
import '../../models/slider_type.dart';
import '../../models/dish_model.dart';
import '../../services/model_manager.dart';
import '../../services/dish_service.dart';
import '../../services/api_service.dart';
import '../widgets/dual_dish_list_widget.dart';
import 'package:pbl6_vietnomi_mobile/presentation/routes/app_routes.dart';

class CameraInferenceScreen extends StatefulWidget {
  const CameraInferenceScreen({super.key});

  @override
  State<CameraInferenceScreen> createState() => _CameraInferenceScreenState();
}

class _CameraInferenceScreenState extends State<CameraInferenceScreen> {
  int _detectionCount = 0;
  double _confidenceThreshold = 0.5;
  double _iouThreshold = 0.45;
  int _numItemsThreshold = 30;
  double _currentFps = 0.0;

  SliderType _activeSlider = SliderType.none;
  ModelType _selectedModel = ModelType.detect;
  bool _isModelLoading = false;
  String? _modelPath;
  String _loadingMessage = '';
  double _downloadProgress = 0.0;
  double _currentZoomLevel = 1.0;
  bool _isFrontCamera = false;

  final _yoloController = YOLOViewController();
  final _yoloViewKey = GlobalKey<YOLOViewState>();
  final bool _useController = true;

  late final ModelManager _modelManager;

  // Dish-related state
  List<String> _detectedIngredients = [];
  List<DishModel> _foodsWithIngredients = [];
  List<DishModel> _recommendationFoods = [];
  bool _isDishLoading = false;

  // Ingredient management with timeout
  final Map<String, DateTime> _ingredientLastSeen = {};
  final Duration _ingredientTimeout = const Duration(seconds: 5);

  // API debounce
  DateTime? _lastApiCall;
  final Duration _apiDebounceDelay = const Duration(seconds: 3);

  // Track previous ingredients to detect changes
  List<String> _previousIngredients = [];

  // User ID for API calls (you can make this configurable)
  static const int _userId = 1;

  @override
  void initState() {
    super.initState();

    // Initialize dish data - we don't need to store all dishes since DishService.getPartialMatches handles it

    // Initialize ModelManager
    _modelManager = ModelManager(
      onDownloadProgress: (progress) {
        if (mounted) {
          setState(() {
            _downloadProgress = progress;
          });
        }
      },
      onStatusUpdate: (message) {
        if (mounted) {
          setState(() {
            _loadingMessage = message;
          });
        }
      },
    );

    // Load initial model
    _loadModelForPlatform();

    // Set initial thresholds after frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_useController) {
        _yoloController.setThresholds(
          confidenceThreshold: _confidenceThreshold,
          iouThreshold: _iouThreshold,
          numItemsThreshold: _numItemsThreshold,
        );
      } else {
        _yoloViewKey.currentState?.setThresholds(
          confidenceThreshold: _confidenceThreshold,
          iouThreshold: _iouThreshold,
          numItemsThreshold: _numItemsThreshold,
        );
      }
    });
  }

  /// Called when new detection results are available
  ///
  /// Updates the UI with:
  /// - Number of detections
  /// - Debug information for first few detections
  /// - Updates detected ingredients and calls API for dish recommendations
  void _onDetectionResults(List<YOLOResult> results) {
    if (!mounted) return;

    final now = DateTime.now();

    // Extract ingredients from detection results với confidence > 0.7 và update last seen time
    final currentDetectedIngredients = <String>[];

    for (var result in results) {
      // Chỉ lấy những detection có confidence > 0.7
      if (result.confidence > 0.7) {
        final originalClassName = result.className;
        final normalizedIngredient = DishService.normalizeIngredientName(
          originalClassName,
        );

        // Debug logging để kiểm tra mapping
        if (normalizedIngredient.isNotEmpty &&
            normalizedIngredient != originalClassName) {
          debugPrint(
            'Ingredient mapped: $originalClassName -> $normalizedIngredient',
          );
        }

        if (normalizedIngredient.isNotEmpty) {
          currentDetectedIngredients.add(normalizedIngredient);
          _ingredientLastSeen[normalizedIngredient] = now;
        }
      }
    }

    // Remove ingredients that haven't been seen for more than 5 seconds
    _ingredientLastSeen.removeWhere((ingredient, lastSeen) {
      return now.difference(lastSeen) > _ingredientTimeout;
    });

    // Update detected ingredients to include all ingredients still within timeout
    final allActiveIngredients = _ingredientLastSeen.keys.toList();

    setState(() {
      _detectionCount = results.length;
      _detectedIngredients = allActiveIngredients;
    });

    // Check if ingredients have changed
    final ingredientsChanged = !_areListsEqual(
      allActiveIngredients,
      _previousIngredients,
    );

    // Call API only if ingredients changed and we have ingredients
    if (allActiveIngredients.isNotEmpty && ingredientsChanged) {
      // Optional debounce: only call if enough time has passed since last call
      final shouldCallApi =
          _lastApiCall == null ||
          now.difference(_lastApiCall!) > _apiDebounceDelay;

      if (shouldCallApi) {
        _lastApiCall = now;
        _previousIngredients = List<String>.from(allActiveIngredients);
        _fetchDishRecommendations(allActiveIngredients);
      }
    }

    // Update previous ingredients tracking when ingredients become empty
    if (allActiveIngredients.isEmpty && _previousIngredients.isNotEmpty) {
      _previousIngredients.clear();
      // Không clear dishes - giữ nguyên món ăn cũ khi không detect được nguyên liệu
    }

    // Debug first few detections
    for (var i = 0; i < results.length && i < 3; i++) {
      final r = results[i];
      debugPrint(
        'Detection $i: ${r.className} (${(r.confidence * 100).toStringAsFixed(1)}%) at ${r.boundingBox}',
      );
    }

    debugPrint('Detected ingredients: $_detectedIngredients');
  }

  /// Fetch dish recommendations from API
  Future<void> _fetchDishRecommendations(List<String> ingredients) async {
    if (_isDishLoading) return; // Prevent multiple simultaneous calls

    // Debug: log ingredients được gửi đến API
    debugPrint('Calling API with ingredients: $ingredients');

    setState(() {
      _isDishLoading = true;
    });

    try {
      final result = await ApiService.getRecommendationsByIngredients(
        userId: _userId,
        detectedIngredients: ingredients,
        topK: 5,
        alpha: 0.5,
      );

      if (mounted) {
        setState(() {
          _foodsWithIngredients = result['foods_with_ingredients'] ?? [];
          _recommendationFoods = result['recommendation_foods'] ?? [];
          _isDishLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching dish recommendations: $e');
      if (mounted) {
        setState(() {
          _isDishLoading = false;
          // Nếu lỗi 404 hoặc lỗi khác, giữ nguyên dữ liệu cũ
          // Không clear _foodsWithIngredients và _recommendationFoods
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.of(context).orientation;
    final isLandscape = orientation == Orientation.landscape;
    final screenHeight = MediaQuery.of(context).size.height;
    final cameraHeight = screenHeight * 0.33; // 33% cho camera (1/3 màn hình)

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushNamedAndRemoveUntil(
              context,
              AppRoutes.home,
              (route) => false,
            );
          },
        ),
      ),

      body: Column(
        children: [
          // Camera detection part (33% of screen - 1/3 màn hình)
          SizedBox(
            height: cameraHeight,
            child: Stack(
              children: [
                // YOLO View: must be at back
                if (_modelPath != null && !_isModelLoading) ...[
                  Builder(
                    builder: (context) {
                      debugPrint(
                        '[CameraInferenceScreen] Creating YOLOView with modelPath: $_modelPath',
                      );
                      return YOLOView(
                        key: _useController
                            ? const ValueKey('yolo_view_static')
                            : _yoloViewKey,
                        controller: _useController ? _yoloController : null,
                        modelPath: _modelPath!,
                        task: _selectedModel.task,
                        useGpu: false,
                        streamingConfig: const YOLOStreamingConfig.minimal(),
                        onResult: _onDetectionResults,
                        onPerformanceMetrics: (metrics) {
                          debugPrint(
                            'Performance Metrics - FPS: ${metrics.fps}, Processing: ${metrics.processingTimeMs}ms',
                          );
                          if (mounted) {
                            setState(() {
                              _currentFps = metrics.fps;
                            });
                          }
                        },
                        onZoomChanged: (zoomLevel) {
                          if (mounted) {
                            setState(() {
                              _currentZoomLevel = zoomLevel;
                            });
                          }
                        },
                      );
                    },
                  ),
                ] else if (_isModelLoading)
                  IgnorePointer(
                    child: Container(
                      color: Colors.black87,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Loading icon
                            Icon(
                              Icons.camera_alt,
                              size: 120,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                            const SizedBox(height: 32),
                            // Loading message
                            Text(
                              _loadingMessage,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            // Progress indicator
                            if (_downloadProgress > 0)
                              Column(
                                children: [
                                  SizedBox(
                                    width: 200,
                                    child: LinearProgressIndicator(
                                      value: _downloadProgress,
                                      backgroundColor: Colors.white24,
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                            Colors.white,
                                          ),
                                      minHeight: 4,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    '${(_downloadProgress * 100).toStringAsFixed(1)}%',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  const Center(
                    child: Text(
                      'No model loaded',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),

                // Top info pills (detection, FPS, and current threshold)
                Positioned(
                  top:
                      MediaQuery.of(context).padding.top +
                      (isLandscape ? 8 : 16),
                  left: isLandscape ? 8 : 16,
                  right: isLandscape ? 8 : 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Model selector
                      _buildModelSelector(),
                      SizedBox(height: isLandscape ? 8 : 12),
                      IgnorePointer(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'DETECTIONS: $_detectionCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              'FPS: ${_currentFps.toStringAsFixed(1)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_activeSlider == SliderType.confidence)
                        _buildTopPill(
                          'CONFIDENCE THRESHOLD: ${_confidenceThreshold.toStringAsFixed(2)}',
                        ),
                      if (_activeSlider == SliderType.iou)
                        _buildTopPill(
                          'IOU THRESHOLD: ${_iouThreshold.toStringAsFixed(2)}',
                        ),
                      if (_activeSlider == SliderType.numItems)
                        _buildTopPill('ITEMS MAX: $_numItemsThreshold'),
                    ],
                  ),
                ),

                // Control buttons
                Positioned(
                  bottom: isLandscape ? 16 : 32,
                  right: isLandscape ? 8 : 16,
                  child: Column(
                    children: [
                      if (!_isFrontCamera) ...[
                        _buildCircleButton(
                          '${_currentZoomLevel.toStringAsFixed(1)}x',
                          onPressed: () {
                            // Cycle through zoom levels: 0.5x -> 1.0x -> 3.0x -> 0.5x
                            double nextZoom;
                            if (_currentZoomLevel < 0.75) {
                              nextZoom = 1.0;
                            } else if (_currentZoomLevel < 2.0) {
                              nextZoom = 3.0;
                            } else {
                              nextZoom = 0.5;
                            }
                            _setZoomLevel(nextZoom);
                          },
                        ),
                        SizedBox(height: isLandscape ? 8 : 12),
                      ],
                      _buildIconButton(Icons.layers, () {
                        _toggleSlider(SliderType.numItems);
                      }),
                      SizedBox(height: isLandscape ? 8 : 12),
                      _buildIconButton(Icons.adjust, () {
                        _toggleSlider(SliderType.confidence);
                      }),
                      SizedBox(height: isLandscape ? 8 : 12),
                      _buildIconButton(Icons.tune, () {
                        _toggleSlider(SliderType.iou);
                      }),
                      SizedBox(height: isLandscape ? 16 : 40),
                    ],
                  ),
                ),

                // Bottom slider overlay
                if (_activeSlider != SliderType.none)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isLandscape ? 16 : 24,
                        vertical: isLandscape ? 8 : 12,
                      ),
                      color: Colors.black.withValues(alpha: 0.8),
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: Colors.yellow,
                          inactiveTrackColor: Colors.white.withValues(
                            alpha: 0.3,
                          ),
                          thumbColor: Colors.yellow,
                          overlayColor: Colors.yellow.withValues(alpha: 0.2),
                        ),
                        child: Slider(
                          value: _getSliderValue(),
                          min: _getSliderMin(),
                          max: _getSliderMax(),
                          divisions: _getSliderDivisions(),
                          label: _getSliderLabel(),
                          onChanged: (value) {
                            setState(() {
                              _updateSliderValue(value);
                            });
                          },
                        ),
                      ),
                    ),
                  ),

                // Camera flip top-left
                Positioned(
                  top:
                      MediaQuery.of(context).padding.top +
                      (isLandscape ? 8 : 16),
                  left: isLandscape ? 8 : 16,
                  child: CircleAvatar(
                    radius: isLandscape ? 20 : 24,
                    backgroundColor: Colors.black.withValues(alpha: 0.5),
                    child: IconButton(
                      icon: const Icon(
                        Icons.flip_camera_ios,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        setState(() {
                          _isFrontCamera = !_isFrontCamera;
                          // Reset zoom level when switching to front camera
                          if (_isFrontCamera) {
                            _currentZoomLevel = 1.0;
                          }
                        });
                        if (_useController) {
                          _yoloController.switchCamera();
                        } else {
                          _yoloViewKey.currentState?.switchCamera();
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Detected ingredients section
          if (_detectedIngredients.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                border: Border(
                  top: BorderSide(color: Colors.grey[300]!, width: 1),
                  bottom: BorderSide(color: Colors.grey[300]!, width: 1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.visibility, color: Colors.blue[700], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Nguyên liệu đã phát hiện',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _detectedIngredients.map((ingredient) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue[100],
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.blue[300]!),
                        ),
                        child: Text(
                          ingredient,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[800],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

          // Dish suggestions part (remaining space)
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                border: Border(
                  top: BorderSide(color: Colors.grey[300]!, width: 1),
                ),
              ),
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Icon(
                          Icons.restaurant_menu,
                          color: Colors.orange[700],
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Suggested Dishes',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const Spacer(),
                        if (_detectedIngredients.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green[100],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.green[300]!),
                            ),
                            child: Text(
                              '${_detectedIngredients.length} ingredients',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green[800],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Dish list
                  Expanded(
                    child: DualDishListWidget(
                      foodsWithIngredients: _foodsWithIngredients,
                      recommendationFoods: _recommendationFoods,
                      detectedIngredients: _detectedIngredients,
                      isLoading: _isDishLoading,
                      onDishTap: (id) => Navigator.pushNamed(
                        context,
                        AppRoutes.detail,
                        arguments: id,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a circular button with an icon or image
  ///
  /// [iconOrAsset] can be either an IconData or an asset path string
  /// [onPressed] is called when the button is tapped
  Widget _buildIconButton(dynamic iconOrAsset, VoidCallback onPressed) {
    return CircleAvatar(
      radius: 24,
      backgroundColor: Colors.black.withValues(alpha: 0.2),
      child: IconButton(
        icon: iconOrAsset is IconData
            ? Icon(iconOrAsset, color: Colors.white)
            : Image.asset(
                iconOrAsset,
                width: 24,
                height: 24,
                color: Colors.white,
              ),
        onPressed: onPressed,
      ),
    );
  }

  /// Builds a circular button with text
  ///
  /// [label] is the text to display in the button
  /// [onPressed] is called when the button is tapped
  Widget _buildCircleButton(String label, {required VoidCallback onPressed}) {
    return CircleAvatar(
      radius: 24,
      backgroundColor: Colors.black.withValues(alpha: 0.2),
      child: TextButton(
        onPressed: onPressed,
        child: Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ),
    );
  }

  /// Toggles the active slider type
  ///
  /// If the same slider type is selected again, it will be hidden.
  /// Otherwise, the new slider type will be shown.
  void _toggleSlider(SliderType type) {
    setState(() {
      _activeSlider = (_activeSlider == type) ? SliderType.none : type;
    });
  }

  /// Builds a pill-shaped container with text
  ///
  /// [label] is the text to display in the pill
  Widget _buildTopPill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Gets the current value for the active slider
  double _getSliderValue() {
    switch (_activeSlider) {
      case SliderType.numItems:
        return _numItemsThreshold.toDouble();
      case SliderType.confidence:
        return _confidenceThreshold;
      case SliderType.iou:
        return _iouThreshold;
      default:
        return 0;
    }
  }

  /// Gets the minimum value for the active slider
  double _getSliderMin() => _activeSlider == SliderType.numItems ? 5 : 0.1;

  /// Gets the maximum value for the active slider
  double _getSliderMax() => _activeSlider == SliderType.numItems ? 50 : 0.9;

  /// Gets the number of divisions for the active slider
  int _getSliderDivisions() => _activeSlider == SliderType.numItems ? 9 : 8;

  /// Gets the label text for the active slider
  String _getSliderLabel() {
    switch (_activeSlider) {
      case SliderType.numItems:
        return '$_numItemsThreshold';
      case SliderType.confidence:
        return _confidenceThreshold.toStringAsFixed(1);
      case SliderType.iou:
        return _iouThreshold.toStringAsFixed(1);
      default:
        return '';
    }
  }

  /// Updates the value of the active slider
  ///
  /// This method updates both the UI state and the YOLO view controller
  /// with the new threshold value.
  void _updateSliderValue(double value) {
    switch (_activeSlider) {
      case SliderType.numItems:
        _numItemsThreshold = value.toInt();
        if (_useController) {
          _yoloController.setNumItemsThreshold(_numItemsThreshold);
        } else {
          _yoloViewKey.currentState?.setNumItemsThreshold(_numItemsThreshold);
        }
        break;
      case SliderType.confidence:
        _confidenceThreshold = value;
        if (_useController) {
          _yoloController.setConfidenceThreshold(value);
        } else {
          _yoloViewKey.currentState?.setConfidenceThreshold(value);
        }
        break;
      case SliderType.iou:
        _iouThreshold = value;
        if (_useController) {
          _yoloController.setIoUThreshold(value);
        } else {
          _yoloViewKey.currentState?.setIoUThreshold(value);
        }
        break;
      default:
        break;
    }
  }

  /// Sets the camera zoom level
  ///
  /// Updates both the UI state and the YOLO view controller with the new zoom level.
  void _setZoomLevel(double zoomLevel) {
    setState(() {
      _currentZoomLevel = zoomLevel;
    });
    if (_useController) {
      _yoloController.setZoomLevel(zoomLevel);
    } else {
      _yoloViewKey.currentState?.setZoomLevel(zoomLevel);
    }
  }

  /// Builds the model selector widget
  ///
  /// Creates a row of buttons for selecting different YOLO model types.
  /// Each button shows the model type name and highlights the selected model.
  Widget _buildModelSelector() {
    return Container(
      height: 36,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: ModelType.values.map((model) {
          final isSelected = _selectedModel == model;
          return GestureDetector(
            onTap: () {
              if (!_isModelLoading && model != _selectedModel) {
                setState(() {
                  _selectedModel = model;
                });
                _loadModelForPlatform();
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                model.name.toUpperCase(),
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Future<void> _loadModelForPlatform() async {
    setState(() {
      _isModelLoading = true;
      _loadingMessage = 'Loading ${_selectedModel.modelName} model...';
      _downloadProgress = 0.0;
      // Reset metrics when switching models
      _detectionCount = 0;
      _currentFps = 0.0;
      // Reset dish-related data
      _detectedIngredients = [];
      _foodsWithIngredients = [];
      _recommendationFoods = [];
    });

    try {
      // Use ModelManager to get the model path
      // This will automatically download if not found locally
      final modelPath = await _modelManager.getModelPath(_selectedModel);
      debugPrint(
        '[CameraInferenceScreen] ModelManager returned path: $modelPath',
      );

      if (mounted) {
        setState(() {
          _modelPath = modelPath;
          _isModelLoading = false;
          _loadingMessage = '';
          _downloadProgress = 0.0;
        });

        debugPrint('[CameraInferenceScreen] Set _modelPath to: $_modelPath');

        if (modelPath == null) {
          // Model loading failed
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Model Not Available'),
              content: Text(
                'Failed to load ${_selectedModel.modelName} model. Please check your internet connection and try again.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('Error loading model: $e');
      if (mounted) {
        setState(() {
          _isModelLoading = false;
          _loadingMessage = 'Failed to load model';
          _downloadProgress = 0.0;
        });
        // Show error dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Model Loading Error'),
            content: Text(
              'Failed to load ${_selectedModel.modelName} model: ${e.toString()}',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  /// Helper method to compare two string lists for equality
  bool _areListsEqual(List<String> list1, List<String> list2) {
    if (list1.length != list2.length) return false;

    // Sort both lists to compare content regardless of order
    final sorted1 = List<String>.from(list1)..sort();
    final sorted2 = List<String>.from(list2)..sort();

    for (int i = 0; i < sorted1.length; i++) {
      if (sorted1[i] != sorted2[i]) return false;
    }

    return true;
  }
}
