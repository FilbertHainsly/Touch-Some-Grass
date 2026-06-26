import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/shop_data.dart';

const String _kShopPrefix = 'tsg_shop_v1_';

class ShopProvider extends ChangeNotifier {
  String? _uid;

  List<String> _ownedPlants = [];
  List<String> _ownedFrames = [];
  List<String> _ownedTitles = [];
  String? _activeFrame;
  String? _activeTitle;

  bool _isLoading = false;

  List<String> get ownedPlants => _ownedPlants;
  List<String> get ownedFrames => _ownedFrames;
  List<String> get ownedTitles => _ownedTitles;
  String? get activeFrame => _activeFrame;
  String? get activeTitle => _activeTitle;
  bool get isLoading => _isLoading;

  void updateUid(String? newUid) {
    if (_uid != newUid) {
      _uid = newUid;
      _loadData();
    }
  }

  String get _key => _uid != null ? '$_kShopPrefix$_uid' : _kShopPrefix;

  Future<void> _loadData() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_key);
    
    if (jsonStr != null) {
      try {
        final data = jsonDecode(jsonStr) as Map<String, dynamic>;
        _ownedPlants = List<String>.from(data['ownedPlants'] ?? []);
        _ownedFrames = List<String>.from(data['ownedFrames'] ?? []);
        _ownedTitles = List<String>.from(data['ownedTitles'] ?? []);
        _activeFrame = data['activeFrame'] as String?;
        _activeTitle = data['activeTitle'] as String?;
      } catch (e) {
        debugPrint('Shop load error: $e');
      }
    } else {
      _ownedPlants = [];
      _ownedFrames = [];
      _ownedTitles = [];
      _activeFrame = null;
      _activeTitle = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'ownedPlants': _ownedPlants,
      'ownedFrames': _ownedFrames,
      'ownedTitles': _ownedTitles,
      'activeFrame': _activeFrame,
      'activeTitle': _activeTitle,
    };
    await prefs.setString(_key, jsonEncode(data));
    notifyListeners();
  }

  // ─── Gacha System ────────────────────────────────────────────────────────
  
  /// Performs a gacha pull and returns the pulled VirtualPlant.
  /// Cost deduction should be handled outside or via a dummy mechanism for now.
  Future<VirtualPlant> pullGacha() async {
    final totalDropRate = kGachaPool.fold(0.0, (sum, plant) => sum + plant.dropRate);
    final random = Random().nextDouble() * totalDropRate;
    
    double cumulative = 0.0;
    VirtualPlant? pulled;
    
    for (var plant in kGachaPool) {
      cumulative += plant.dropRate;
      if (random <= cumulative) {
        pulled = plant;
        break;
      }
    }
    
    // Fallback if rounding error
    pulled ??= kGachaPool.first;
    
    _ownedPlants.insert(0, pulled.id); // Add newest to front
    await _saveData();
    return pulled;
  }

  // ─── Cosmetics System ────────────────────────────────────────────────────

  bool hasCosmetic(String id, String type) {
    if (type == 'frame') return _ownedFrames.contains(id);
    if (type == 'title') return _ownedTitles.contains(id);
    return false;
  }

  Future<void> buyCosmetic(CosmeticItem item) async {
    if (item.type == 'frame' && !_ownedFrames.contains(item.id)) {
      _ownedFrames.add(item.id);
      _activeFrame = item.id; // Auto-equip
    } else if (item.type == 'title' && !_ownedTitles.contains(item.id)) {
      _ownedTitles.add(item.id);
      _activeTitle = item.id; // Auto-equip
    }
    await _saveData();
  }

  Future<void> equipCosmetic(String type, String id) async {
    if (type == 'frame') {
      _activeFrame = id;
    } else if (type == 'title') {
      _activeTitle = id;
    }
    await _saveData();
  }
  
  Future<void> unequipCosmetic(String type) async {
    if (type == 'frame') {
      _activeFrame = null;
    } else if (type == 'title') {
      _activeTitle = null;
    }
    await _saveData();
  }
}
