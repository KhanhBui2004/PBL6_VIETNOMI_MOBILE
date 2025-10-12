import 'dart:io';
import 'package:archive/archive.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/model_type.dart';
class ModelManager {
  static const MethodChannel _channel = MethodChannel(
    'yolo_single_image_channel',
  );

  final void Function(double progress)? onDownloadProgress;

  final void Function(String message)? onStatusUpdate;

  ModelManager({this.onDownloadProgress, this.onStatusUpdate});

  Future<String?> getModelPath(ModelType modelType) async {
    debugPrint('[ModelManager] Getting model path for: ${modelType.modelName}');
    if (Platform.isAndroid) {
      final result = await _getAndroidModelPath(modelType);
      debugPrint('[ModelManager] Android model path result: $result');
      return result;
    }
    return null;
  }

  Future<String?> _getAndroidModelPath(ModelType modelType) async {
    final bundledModelName = '${modelType.modelName}.tflite';
    final documentsDir = await getApplicationDocumentsDirectory();

    // Step 1: Check Android native assets first (most reliable)
    try {
      final result = await _channel.invokeMethod('checkModelExists', {
        'modelPath': bundledModelName,
      });

      if (result != null && result['exists'] == true) {
        debugPrint(
          'Found model in Android ${result['location']}: ${result['path']}',
        );
        // Return just the filename for assets, native code will load from assets
        if (result['location'] == 'assets') {
          debugPrint('Returning Android native asset path: $bundledModelName');
          return bundledModelName;
        }
        // Return full path for filesystem
        return result['path'] as String;
      }
    } catch (e) {
      debugPrint('Error checking Android native assets: $e');
    }

    // Step 2: Check local storage (previously downloaded)
    final modelFile = File(
      '${documentsDir.path}/${modelType.modelName}.tflite',
    );

    if (await modelFile.exists()) {
      debugPrint('Found downloaded model at: ${modelFile.path}');
      return modelFile.path;
    }

    // Step 3: Check Flutter assets with path resolution attempts
    final flutterAssetPath = 'assets/models/$bundledModelName';
    try {
      // Try to load the asset to check if it exists
      await rootBundle.load(flutterAssetPath);
      debugPrint('Found model in Flutter assets: $flutterAssetPath');
      
      // Try to find the correct Android asset path
      final resolvedPath = await _resolveAndroidAssetPath(bundledModelName);
      if (resolvedPath != null) {
        debugPrint('Successfully resolved Android asset path: $resolvedPath');
        return resolvedPath;
      } else {
        debugPrint('⚠️  Flutter asset exists but cannot be accessed by Android native code');
        debugPrint('   This suggests the asset may need to be manually copied to android/app/src/main/assets/');
      }
    } catch (e) {
      debugPrint('Model not found in Flutter assets: $flutterAssetPath');
    }

    debugPrint('All model loading attempts failed for ${modelType.modelName}');
    return null;
  }

  /// Validates that a model path will work with the native Android code
  /// 
  /// This helper method can be used to test different path formats
  /// before passing them to the native code.
  Future<bool> _validateAndroidModelPath(String modelPath) async {
    try {
      final result = await _channel.invokeMethod('checkModelExists', {
        'modelPath': modelPath,
      });
      return result != null && result['exists'] == true;
    } catch (e) {
      debugPrint('Error validating Android model path "$modelPath": $e');
      return false;
    }
  }

  /// Attempts to resolve the correct asset path for Android native code
  /// 
  /// This method tries different path variations to find one that works
  /// with the Android AssetManager.
  Future<String?> _resolveAndroidAssetPath(String modelName) async {
    final possiblePaths = [
      modelName,                          // e.g., "best_float32.tflite"
      'models/$modelName',               // e.g., "models/best_float32.tflite"
      'assets/models/$modelName', // Full Flutter asset path
    ];

    for (final path in possiblePaths) {
      debugPrint('Testing Android asset path: $path');
      if (await _validateAndroidModelPath(path)) {
        debugPrint('✅ Valid Android asset path found: $path');
        return path;
      }
    }

    debugPrint('❌ No valid Android asset path found for: $modelName');
    return null;
  }
}
