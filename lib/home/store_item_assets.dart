import 'package:flutter/material.dart';

enum StoreItemType { hat, accessory, background }

class StoreItemConfig {
  final String name;
  final String shopImage;
  final String equippedImage;
  final StoreItemType type;

  const StoreItemConfig({
    required this.name,
    required this.shopImage,
    required this.equippedImage,
    required this.type,
  });
}

class BackgroundConfig {
  final String name;
  final Color color;
  final String? shopImage;

  const BackgroundConfig({
    required this.name,
    required this.color,
    this.shopImage,
  });
}

class EquippedSelection {
  final StoreItemType? type;
  final int index;

  const EquippedSelection.none() : type = null, index = -1;
  const EquippedSelection.hat(this.index) : type = StoreItemType.hat;
  const EquippedSelection.accessory(this.index) : type = StoreItemType.accessory;

  bool get isNone => type == null;
}

class StoreItemAssets {
  static const String baseKiwi = 'assets/images/kiwi.png';
  static const String defaultOptionName = '기본';

  static const List<StoreItemConfig> hats = [
    StoreItemConfig(
      name: '키위모자',
      shopImage: 'assets/images/item01.png',
      equippedImage: 'assets/images/hat01.png',
      type: StoreItemType.hat,
    ),
  ];

  static const List<StoreItemConfig> accessories = [
    StoreItemConfig(
      name: '뚫어뻥',
      shopImage: 'assets/images/acc01.png',
      equippedImage: 'assets/images/hat02.png',
      type: StoreItemType.accessory,
    ),
    StoreItemConfig(
      name: '문어',
      shopImage: 'assets/images/acc02.png',
      equippedImage: 'assets/images/hat03.png',
      type: StoreItemType.accessory,
    ),
  ];

  static const List<BackgroundConfig> backgrounds = [
    BackgroundConfig(name: '기본', color: Color(0xFFFFFFFF)),
    BackgroundConfig(name: '하늘', color: Color(0xFFE8F4FD)),
    BackgroundConfig(name: '민트', color: Color(0xFFE5F9F2)),
  ];

  static int get hatGridCount => 1 + hats.length;
  static int get accessoryGridCount => accessories.length;
  static int get backgroundGridCount => backgrounds.length;

  static bool isDefaultHatGridIndex(int gridIndex) => gridIndex == 0;
  static bool isDefaultBackgroundGridIndex(int gridIndex) => gridIndex == 0;

  static int? hatIndexFromGrid(int gridIndex) {
    if (gridIndex <= 0) return null;
    final hatIndex = gridIndex - 1;
    if (hatIndex >= hats.length) return null;
    return hatIndex;
  }

  static StoreItemConfig itemAt(StoreItemType type, int index) {
    if (type == StoreItemType.hat) {
      if (index < 0 || index >= hats.length) return hats.first;
      return hats[index];
    }
    if (index < 0 || index >= accessories.length) return accessories.first;
    return accessories[index];
  }

  static String shopImageForHatGrid(int gridIndex) {
    if (isDefaultHatGridIndex(gridIndex)) return baseKiwi;
    return hats[gridIndex - 1].shopImage;
  }

  static String displayNameForHatGrid(int gridIndex) {
    if (isDefaultHatGridIndex(gridIndex)) return defaultOptionName;
    return hats[gridIndex - 1].name;
  }

  static String shopImageForAccessoryGrid(int gridIndex) {
    return accessories[gridIndex].shopImage;
  }

  static String displayNameForAccessoryGrid(int gridIndex) {
    return accessories[gridIndex].name;
  }

  static String displayNameForBackgroundGrid(int gridIndex) {
    return backgrounds[gridIndex].name;
  }

  static Color backgroundColorFor(int index) {
    if (index < 0 || index >= backgrounds.length) return backgrounds.first.color;
    return backgrounds[index].color;
  }

  static String equippedImageFor(EquippedSelection? selection) {
    if (selection == null || selection.isNone) return baseKiwi;
    if (selection.type == StoreItemType.hat) {
      return itemAt(StoreItemType.hat, selection.index).equippedImage;
    }
    return itemAt(StoreItemType.accessory, selection.index).equippedImage;
  }

  static EquippedSelection? selectionFromEquippedItems(List<Map<String, dynamic>> equippedItems) {
    if (equippedItems.isEmpty) return null;

    for (final equipped in equippedItems) {
      final category = equipped['itemCategoryName']?.toString().toLowerCase() ?? '';
      final name = equipped['itemName']?.toString().toLowerCase() ?? equipped['name']?.toString().toLowerCase() ?? '';

      if (category.contains('악세') || category.contains('accessor')) {
        for (var i = 0; i < accessories.length; i++) {
          if (name.contains(accessories[i].name.toLowerCase())) {
            return EquippedSelection.accessory(i);
          }
        }
      }

      if (category.contains('모자') || category.contains('hat')) {
        for (var i = 0; i < hats.length; i++) {
          if (name.contains(hats[i].name.toLowerCase())) {
            return EquippedSelection.hat(i);
          }
        }
      }
    }

    return null;
  }

  static int? categoryIdFor(List<Map<String, dynamic>> categories, StoreItemType type) {
    for (final category in categories) {
      final name = category['name']?.toString().toLowerCase() ?? '';
      if (type == StoreItemType.hat && (name.contains('모자') || name.contains('hat'))) {
        return int.tryParse(category['itemCategoryId']?.toString() ?? '');
      }
      if (type == StoreItemType.accessory && (name.contains('악세') || name.contains('accessor'))) {
        return int.tryParse(category['itemCategoryId']?.toString() ?? '');
      }
      if (type == StoreItemType.background && (name.contains('배경') || name.contains('background'))) {
        return int.tryParse(category['itemCategoryId']?.toString() ?? '');
      }
    }
    return null;
  }

  static Map<String, dynamic>? findApiItemByName(
    List<Map<String, dynamic>> apiItems,
    String localName,
  ) {
    final target = localName.toLowerCase();
    for (final item in apiItems) {
      final name = item['itemName']?.toString().toLowerCase() ??
          item['name']?.toString().toLowerCase() ??
          '';
      if (name.contains(target) || target.contains(name)) {
        return item;
      }
    }
    return null;
  }

  static List<Map<String, dynamic>> localTabs() {
    return [
      {'name': '모자', '_type': StoreItemType.hat},
      {'name': '악세서리', '_type': StoreItemType.accessory},
      {'name': '배경', '_type': StoreItemType.background},
    ];
  }
}
