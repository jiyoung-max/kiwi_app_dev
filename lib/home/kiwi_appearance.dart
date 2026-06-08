import 'package:flutter/material.dart';
import 'equipped_hat_prefs.dart';
import 'store_item_assets.dart';

class KiwiAppearance {
  final String kiwiImage;
  final Color backgroundColor;

  const KiwiAppearance({
    required this.kiwiImage,
    required this.backgroundColor,
  });
}

Future<String> loadKiwiImagePath() async {
  final appearance = await loadKiwiAppearance();
  return appearance.kiwiImage;
}

Future<KiwiAppearance> loadKiwiAppearance() async {
  final equipped = await EquippedAppearancePrefs.load();
  final backgroundIndex = await EquippedAppearancePrefs.loadBackgroundIndex();
  return KiwiAppearance(
    kiwiImage: StoreItemAssets.equippedImageFor(equipped),
    backgroundColor: StoreItemAssets.backgroundColorFor(backgroundIndex),
  );
}
