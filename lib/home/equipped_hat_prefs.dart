import 'package:shared_preferences/shared_preferences.dart';
import 'store_item_assets.dart';

class EquippedAppearancePrefs {
  static const String _typeKey = 'equipped_item_type';
  static const String _indexKey = 'equipped_item_index';
  static const String _backgroundKey = 'equipped_background_index';
  static const String _legacyKey = 'equipped_hat_index';

  static Future<void> save(EquippedSelection selection) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_legacyKey);

    if (selection.isNone) {
      await prefs.remove(_typeKey);
      await prefs.remove(_indexKey);
      return;
    }

    await prefs.setString(_typeKey, selection.type!.name);
    await prefs.setInt(_indexKey, selection.index);
  }

  static Future<void> saveBackground(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_backgroundKey, index);
  }

  static Future<void> clear() async {
    await save(const EquippedSelection.none());
    await saveBackground(0);
  }

  static Future<EquippedSelection?> load() async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.containsKey(_typeKey)) {
      final typeName = prefs.getString(_typeKey);
      final index = prefs.getInt(_indexKey);
      if (typeName == null || index == null) return null;
      if (typeName == StoreItemType.hat.name) return EquippedSelection.hat(index);
      if (typeName == StoreItemType.accessory.name) return EquippedSelection.accessory(index);
      return null;
    }

    if (!prefs.containsKey(_legacyKey)) return null;
    final legacy = prefs.getInt(_legacyKey);
    if (legacy == null || legacy < 0) return null;
    if (legacy == 0) return const EquippedSelection.hat(0);
    if (legacy == 1) return const EquippedSelection.accessory(0);
    if (legacy == 2) return const EquippedSelection.accessory(1);
    return null;
  }

  static Future<int> loadBackgroundIndex() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_backgroundKey) ?? 0;
  }
}
