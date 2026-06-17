import 'package:logger/logger.dart';

/// Web stub. `tflite_flutter` requires `dart:ffi`, which is unavailable on
/// the web platform. The scanner UI guards against calling these methods,
/// but we still expose the same surface so the rest of the app can compile.

enum PlantModel {
  aiy('assets/models/aiy_vision_classifier_plants_V1_3.tflite', 'AIY Plants V1.3', 224),
  yolo('assets/models/plant_model.tflite', 'YOLOv8 (46 kelas)', 640);

  final String assetPath;
  final String displayName;
  final int inputSize;
  const PlantModel(this.assetPath, this.displayName, this.inputSize);
}

class MLService {
  static final MLService _instance = MLService._internal();
  factory MLService() => _instance;
  MLService._internal();

  final Logger _logger = Logger();
  PlantModel _currentModel = PlantModel.aiy;

  PlantModel get currentModel => _currentModel;

  Future<void> setModel(PlantModel model) async {
    _currentModel = model;
    _logger.i('MLService.setModel($model) ignored on web (dart:ffi unavailable)');
  }

  Future<void> initModel() async {
    _logger.i('MLService.initModel() skipped on web (dart:ffi unavailable)');
  }

  Future<Map<String, dynamic>?> predictPlant(Object imageFile) async {
    _logger.w('MLService.predictPlant() called on web — returning null');
    return null;
  }

  void dispose() {}
}
