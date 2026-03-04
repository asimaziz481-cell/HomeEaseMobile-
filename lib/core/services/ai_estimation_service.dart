import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:homeease/core/utils/app_constants.dart';

class AIEstimationService {
  static Interpreter? _interpreter;
  static List<String>? _labels;
  static bool _initialized = false;

  // Initialize the AI model
  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      await _loadModel();
      await _loadLabels();
      _initialized = true;
    } catch (e) {
      throw Exception('Failed to initialize AI estimation service: $e');
    }
  }

  // Load TensorFlow Lite model
  static Future<void> _loadModel() async {
    try {
      // Load model from assets
      final modelPath = AppConstants.estimationModelPath;
      _interpreter = await Interpreter.fromAsset(modelPath);
      
      print('AI model loaded successfully');
    } catch (e) {
      throw Exception('Failed to load AI model: $e');
    }
  }

  // Load model labels
  static Future<void> _loadLabels() async {
    try {
      final labelsPath = AppConstants.estimationLabelsPath;
      final labelsData = await rootBundle.loadString(labelsPath);
      _labels = labelsData.split('\n').where((label) => label.isNotEmpty).toList();
      
      print('Labels loaded successfully: ${_labels?.length} labels');
    } catch (e) {
      throw Exception('Failed to load labels: $e');
    }
  }

  // Estimate cost for packers and movers
  static Future<Map<String, dynamic>> estimatePackersMoversCost({
    required int distanceInKm,
    required int numberOfRooms,
    required List<String> items,
    required String movingType, // local, interstate, international
    required bool isPackingRequired,
    required bool isUnpackingRequired,
  }) async {
    try {
      await initialize();
      
      // Prepare input features
      final inputFeatures = _preparePackersMoversFeatures(
        distanceInKm: distanceInKm,
        numberOfRooms: numberOfRooms,
        items: items,
        movingType: movingType,
        isPackingRequired: isPackingRequired,
        isUnpackingRequired: isUnpackingRequired,
      );

      // Run prediction
      final prediction = await _runPrediction(inputFeatures);
      
      // Calculate base cost
      double baseCost = _calculatePackersMoversBaseCost(
        distanceInKm: distanceInKm,
        numberOfRooms: numberOfRooms,
        movingType: movingType,
      );

      // Apply AI prediction multiplier
      double aiMultiplier = prediction['cost_multiplier'] ?? 1.0;
      double estimatedCost = baseCost * aiMultiplier;

      // Add additional costs
      if (isPackingRequired) estimatedCost += baseCost * 0.15;
      if (isUnpackingRequired) estimatedCost += baseCost * 0.15;

      return {
        'estimatedCost': estimatedCost,
        'confidence': prediction['confidence'] ?? 0.8,
        'breakdown': {
          'baseCost': baseCost,
          'packingCost': isPackingRequired ? baseCost * 0.15 : 0,
          'unpackingCost': isUnpackingRequired ? baseCost * 0.15 : 0,
          'distanceCost': distanceInKm * 50, // 50 per km
          'roomCost': numberOfRooms * 2000, // 2000 per room
        },
        'factors': prediction['factors'] ?? [],
      };
    } catch (e) {
      print('Error estimating packers movers cost: $e');
      return _getFallbackEstimation('packers_movers');
    }
  }

  // Estimate cost for mechanics
  static Future<Map<String, dynamic>> estimateMechanicsCost({
    required String vehicleType,
    required String issueType,
    required String severity, // minor, moderate, major
    required bool isEmergency,
    required int distanceToWorkshop,
  }) async {
    try {
      await initialize();
      
      // Prepare input features
      final inputFeatures = _prepareMechanicsFeatures(
        vehicleType: vehicleType,
        issueType: issueType,
        severity: severity,
        isEmergency: isEmergency,
        distanceToWorkshop: distanceToWorkshop,
      );

      // Run prediction
      final prediction = await _runPrediction(inputFeatures);
      
      // Calculate base cost
      double baseCost = _calculateMechanicsBaseCost(
        vehicleType: vehicleType,
        issueType: issueType,
        severity: severity,
      );

      // Apply AI prediction multiplier
      double aiMultiplier = prediction['cost_multiplier'] ?? 1.0;
      double estimatedCost = baseCost * aiMultiplier;

      // Add emergency and distance costs
      if (isEmergency) estimatedCost += 500;
      estimatedCost += distanceToWorkshop * 10; // 10 per km

      return {
        'estimatedCost': estimatedCost,
        'confidence': prediction['confidence'] ?? 0.8,
        'breakdown': {
          'baseCost': baseCost,
          'emergencyCost': isEmergency ? 500 : 0,
          'distanceCost': distanceToWorkshop * 10,
          'laborCost': baseCost * 0.6,
          'partsCost': baseCost * 0.4,
        },
        'estimatedTime': prediction['estimated_time'] ?? '2-4 hours',
      };
    } catch (e) {
      print('Error estimating mechanics cost: $e');
      return _getFallbackEstimation('mechanics');
    }
  }

  // Estimate cost for electricians
  static Future<Map<String, dynamic>> estimateElectriciansCost({
    required List<String> services,
    required int numberOfPoints,
    required String complexity, // simple, moderate, complex
    required bool isEmergency,
    required int distanceToLocation,
  }) async {
    try {
      await initialize();
      
      // Prepare input features
      final inputFeatures = _prepareElectriciansFeatures(
        services: services,
        numberOfPoints: numberOfPoints,
        complexity: complexity,
        isEmergency: isEmergency,
        distanceToLocation: distanceToLocation,
      );

      // Run prediction
      final prediction = await _runPrediction(inputFeatures);
      
      // Calculate base cost
      double baseCost = _calculateElectriciansBaseCost(
        services: services,
        numberOfPoints: numberOfPoints,
        complexity: complexity,
      );

      // Apply AI prediction multiplier
      double aiMultiplier = prediction['cost_multiplier'] ?? 1.0;
      double estimatedCost = baseCost * aiMultiplier;

      // Add emergency and distance costs
      if (isEmergency) estimatedCost += 300;
      estimatedCost += distanceToLocation * 5; // 5 per km

      return {
        'estimatedCost': estimatedCost,
        'confidence': prediction['confidence'] ?? 0.8,
        'breakdown': {
          'baseCost': baseCost,
          'emergencyCost': isEmergency ? 300 : 0,
          'distanceCost': distanceToLocation * 5,
          'laborCost': baseCost * 0.7,
          'materialCost': baseCost * 0.3,
        },
        'estimatedTime': prediction['estimated_time'] ?? '1-3 hours',
      };
    } catch (e) {
      print('Error estimating electricians cost: $e');
      return _getFallbackEstimation('electricians');
    }
  }

  // Estimate cost for technicians
  static Future<Map<String, dynamic>> estimateTechniciansCost({
    required List<String> services,
    required String deviceType,
    required String issueType,
    required bool isOnSite,
    required int distanceToLocation,
  }) async {
    try {
      await initialize();
      
      // Prepare input features
      final inputFeatures = _prepareTechniciansFeatures(
        services: services,
        deviceType: deviceType,
        issueType: issueType,
        isOnSite: isOnSite,
        distanceToLocation: distanceToLocation,
      );

      // Run prediction
      final prediction = await _runPrediction(inputFeatures);
      
      // Calculate base cost
      double baseCost = _calculateTechniciansBaseCost(
        deviceType: deviceType,
        issueType: issueType,
        services: services,
      );

      // Apply AI prediction multiplier
      double aiMultiplier = prediction['cost_multiplier'] ?? 1.0;
      double estimatedCost = baseCost * aiMultiplier;

      // Add on-site and distance costs
      if (isOnSite) estimatedCost += 200;
      estimatedCost += distanceToLocation * 8; // 8 per km

      return {
        'estimatedCost': estimatedCost,
        'confidence': prediction['confidence'] ?? 0.8,
        'breakdown': {
          'baseCost': baseCost,
          'onSiteCost': isOnSite ? 200 : 0,
          'distanceCost': distanceToLocation * 8,
          'laborCost': baseCost * 0.6,
          'partsCost': baseCost * 0.4,
        },
        'estimatedTime': prediction['estimated_time'] ?? '1-2 hours',
      };
    } catch (e) {
      print('Error estimating technicians cost: $e');
      return _getFallbackEstimation('technicians');
    }
  }

  // Prepare input features for packers movers
  static List<double> _preparePackersMoversFeatures({
    required int distanceInKm,
    required int numberOfRooms,
    required List<String> items,
    required String movingType,
    required bool isPackingRequired,
    required bool isUnpackingRequired,
  }) {
    // Normalize features for AI model
    return [
      distanceInKm / 100.0, // Normalize distance
      numberOfRooms / 10.0, // Normalize rooms
      items.length / 50.0, // Normalize item count
      _getMovingTypeValue(movingType),
      isPackingRequired ? 1.0 : 0.0,
      isUnpackingRequired ? 1.0 : 0.0,
    ];
  }

  // Prepare input features for mechanics
  static List<double> _prepareMechanicsFeatures({
    required String vehicleType,
    required String issueType,
    required String severity,
    required bool isEmergency,
    required int distanceToWorkshop,
  }) {
    return [
      _getVehicleTypeValue(vehicleType),
      _getIssueTypeValue(issueType),
      _getSeverityValue(severity),
      isEmergency ? 1.0 : 0.0,
      distanceToWorkshop / 50.0, // Normalize distance
    ];
  }

  // Prepare input features for electricians
  static List<double> _prepareElectriciansFeatures({
    required List<String> services,
    required int numberOfPoints,
    required String complexity,
    required bool isEmergency,
    required int distanceToLocation,
  }) {
    return [
      services.length / 10.0, // Normalize service count
      numberOfPoints / 20.0, // Normalize points
      _getComplexityValue(complexity),
      isEmergency ? 1.0 : 0.0,
      distanceToLocation / 50.0, // Normalize distance
    ];
  }

  // Prepare input features for technicians
  static List<double> _prepareTechniciansFeatures({
    required List<String> services,
    required String deviceType,
    required String issueType,
    required bool isOnSite,
    required int distanceToLocation,
  }) {
    return [
      services.length / 10.0, // Normalize service count
      _getDeviceTypeValue(deviceType),
      _getIssueTypeValue(issueType),
      isOnSite ? 1.0 : 0.0,
      distanceToLocation / 50.0, // Normalize distance
    ];
  }

  // Run AI prediction
  static Future<Map<String, dynamic>> _runPrediction(List<double> inputFeatures) async {
    if (_interpreter == null) {
      throw Exception('AI model not initialized');
    }

    try {
      // Prepare input tensor
      final input = [inputFeatures];
      final inputTensor = Float32List.fromList(input.expand((x) => x).toList());
      
      // Prepare output tensor
      final output = List.filled(3, 0.0); // [cost_multiplier, confidence, estimated_time]
      final outputTensor = Float32List.fromList(output);

      // Run inference
      _interpreter!.run(inputTensor, outputTensor);

      return {
        'cost_multiplier': outputTensor[0],
        'confidence': outputTensor[1],
        'estimated_time': _formatEstimatedTime(outputTensor[2]),
        'factors': _getPredictionFactors(inputFeatures),
      };
    } catch (e) {
      print('Error running AI prediction: $e');
      return {
        'cost_multiplier': 1.0,
        'confidence': 0.5,
        'estimated_time': '2-4 hours',
        'factors': [],
      };
    }
  }

  // Calculate base cost for packers movers
  static double _calculatePackersMoversBaseCost({
    required int distanceInKm,
    required int numberOfRooms,
    required String movingType,
  }) {
    double baseCost = 0;
    
    // Base cost per room
    baseCost += numberOfRooms * 2000;
    
    // Distance cost
    baseCost += distanceInKm * 50;
    
    // Moving type multiplier
    switch (movingType) {
      case 'local':
        baseCost *= 1.0;
        break;
      case 'interstate':
        baseCost *= 1.5;
        break;
      case 'international':
        baseCost *= 2.0;
        break;
    }
    
    return baseCost;
  }

  // Calculate base cost for mechanics
  static double _calculateMechanicsBaseCost({
    required String vehicleType,
    required String issueType,
    required String severity,
  }) {
    double baseCost = 0;
    
    // Base cost by vehicle type
    switch (vehicleType) {
      case 'car':
        baseCost = 1000;
        break;
      case 'bike':
        baseCost = 500;
        break;
      case 'truck':
        baseCost = 2000;
        break;
      default:
        baseCost = 800;
    }
    
    // Severity multiplier
    switch (severity) {
      case 'minor':
        baseCost *= 0.5;
        break;
      case 'moderate':
        baseCost *= 1.0;
        break;
      case 'major':
        baseCost *= 2.0;
        break;
    }
    
    return baseCost;
  }

  // Calculate base cost for electricians
  static double _calculateElectriciansBaseCost({
    required List<String> services,
    required int numberOfPoints,
    required String complexity,
  }) {
    double baseCost = 0;
    
    // Base cost per point
    baseCost += numberOfPoints * 200;
    
    // Service complexity
    switch (complexity) {
      case 'simple':
        baseCost *= 1.0;
        break;
      case 'moderate':
        baseCost *= 1.5;
        break;
      case 'complex':
        baseCost *= 2.0;
        break;
    }
    
    return baseCost;
  }

  // Calculate base cost for technicians
  static double _calculateTechniciansBaseCost({
    required String deviceType,
    required String issueType,
    required List<String> services,
  }) {
    double baseCost = 0;
    
    // Base cost by device type
    switch (deviceType) {
      case 'ac':
        baseCost = 800;
        break;
      case 'refrigerator':
        baseCost = 600;
        break;
      case 'washing_machine':
        baseCost = 500;
        break;
      case 'tv':
        baseCost = 400;
        break;
      default:
        baseCost = 500;
    }
    
    return baseCost;
  }

  // Helper methods for feature encoding
  static double _getMovingTypeValue(String movingType) {
    switch (movingType) {
      case 'local': return 0.0;
      case 'interstate': return 0.5;
      case 'international': return 1.0;
      default: return 0.0;
    }
  }

  static double _getVehicleTypeValue(String vehicleType) {
    switch (vehicleType) {
      case 'bike': return 0.0;
      case 'car': return 0.5;
      case 'truck': return 1.0;
      default: return 0.5;
    }
  }

  static double _getIssueTypeValue(String issueType) {
    // Map issue types to numeric values
    final issueTypes = ['engine', 'brake', 'electrical', 'transmission', 'other'];
    return issueTypes.indexOf(issueType) / (issueTypes.length - 1);
  }

  static double _getSeverityValue(String severity) {
    switch (severity) {
      case 'minor': return 0.0;
      case 'moderate': return 0.5;
      case 'major': return 1.0;
      default: return 0.5;
    }
  }

  static double _getComplexityValue(String complexity) {
    switch (complexity) {
      case 'simple': return 0.0;
      case 'moderate': return 0.5;
      case 'complex': return 1.0;
      default: return 0.5;
    }
  }

  static double _getDeviceTypeValue(String deviceType) {
    final deviceTypes = ['ac', 'refrigerator', 'washing_machine', 'tv', 'other'];
    return deviceTypes.indexOf(deviceType) / (deviceTypes.length - 1);
  }

  // Format estimated time
  static String _formatEstimatedTime(double timeValue) {
    final hours = (timeValue * 6).round(); // Scale to 0-6 hours
    if (hours <= 1) return '30-60 minutes';
    if (hours <= 2) return '1-2 hours';
    if (hours <= 4) return '2-4 hours';
    return '4+ hours';
  }

  // Get prediction factors
  static List<String> _getPredictionFactors(List<double> inputFeatures) {
    final factors = <String>[];
    
    if (inputFeatures.length > 0 && inputFeatures[0] > 0.5) factors.add('Long distance');
    if (inputFeatures.length > 1 && inputFeatures[1] > 0.5) factors.add('Large volume');
    if (inputFeatures.length > 4 && inputFeatures[4] > 0.5) factors.add('Emergency service');
    
    return factors;
  }

  // Get fallback estimation when AI fails
  static Map<String, dynamic> _getFallbackEstimation(String serviceType) {
    switch (serviceType) {
      case 'packers_movers':
        return {
          'estimatedCost': 5000.0,
          'confidence': 0.5,
          'breakdown': {'baseCost': 5000.0},
          'estimatedTime': '4-6 hours',
        };
      case 'mechanics':
        return {
          'estimatedCost': 1500.0,
          'confidence': 0.5,
          'breakdown': {'baseCost': 1500.0},
          'estimatedTime': '2-4 hours',
        };
      case 'electricians':
        return {
          'estimatedCost': 800.0,
          'confidence': 0.5,
          'breakdown': {'baseCost': 800.0},
          'estimatedTime': '1-3 hours',
        };
      case 'technicians':
        return {
          'estimatedCost': 600.0,
          'confidence': 0.5,
          'breakdown': {'baseCost': 600.0},
          'estimatedTime': '1-2 hours',
        };
      default:
        return {
          'estimatedCost': 1000.0,
          'confidence': 0.5,
          'breakdown': {'baseCost': 1000.0},
          'estimatedTime': '2-4 hours',
        };
    }
  }

  // Dispose resources
  static void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _labels = null;
    _initialized = false;
  }
}
