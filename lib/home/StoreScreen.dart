import 'package:flutter/material.dart';
import '../api/api_service.dart';
import '../theme/kiwi_theme.dart';
import 'equipped_hat_prefs.dart';
import 'store_item_assets.dart';

class StoreScreen extends StatefulWidget {
  final int currentPoints;

  const StoreScreen({
    super.key,
    required this.currentPoints,
  });

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  List<Map<String, dynamic>> _items = [];
  int _points = 0;
  int? _hatCategoryId;
  int? _accessoryCategoryId;
  int? _backgroundCategoryId;
  EquippedSelection? _equipped;
  int _backgroundIndex = 0;
  String _previewKiwiImage = StoreItemAssets.baseKiwi;
  Color _previewBackground = StoreItemAssets.backgrounds.first.color;
  bool _isLoading = true;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _points = widget.currentPoints;
    _loadStore();
  }

  Future<void> _loadStore() async {
    setState(() => _isLoading = true);
    final user = await ApiService().getMyInfo();
    final categories = await ApiService().getItemCategories();
    final items = await ApiService().getItems();
    final equippedItems = await ApiService().getEquippedItems();
    var equipped = await EquippedAppearancePrefs.load();
    final backgroundIndex = await EquippedAppearancePrefs.loadBackgroundIndex();

    if (equipped == null && equippedItems.isNotEmpty) {
      equipped = StoreItemAssets.selectionFromEquippedItems(equippedItems);
    }

    if (!mounted) return;
    setState(() {
      _points = user?['kiwiBalance'] ?? widget.currentPoints;
      _items = items;
      _hatCategoryId = StoreItemAssets.categoryIdFor(categories, StoreItemType.hat);
      _accessoryCategoryId = StoreItemAssets.categoryIdFor(categories, StoreItemType.accessory);
      _backgroundCategoryId = StoreItemAssets.categoryIdFor(categories, StoreItemType.background);
      _equipped = equipped;
      _backgroundIndex = backgroundIndex;
      _previewKiwiImage = StoreItemAssets.equippedImageFor(equipped);
      _previewBackground = StoreItemAssets.backgroundColorFor(backgroundIndex);
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> _itemsForCategory(int? categoryId) {
    if (categoryId == null) return [];
    return _items.where((item) => item['itemCategoryId'] == categoryId).toList();
  }

  bool _isHatGridEquipped(int gridIndex) {
    if (StoreItemAssets.isDefaultHatGridIndex(gridIndex)) {
      return _equipped == null || _equipped!.isNone;
    }
    final hatIndex = StoreItemAssets.hatIndexFromGrid(gridIndex);
    return _equipped?.type == StoreItemType.hat && _equipped?.index == hatIndex;
  }

  bool _isAccessoryGridEquipped(int gridIndex) {
    return _equipped?.type == StoreItemType.accessory && _equipped?.index == gridIndex;
  }

  bool _isBackgroundGridEquipped(int gridIndex) {
    return _backgroundIndex == gridIndex;
  }

  Future<void> _applyEquipped(EquippedSelection selection, String message) async {
    await EquippedAppearancePrefs.save(selection);
    if (!mounted) return;
    setState(() {
      _equipped = selection.isNone ? null : selection;
      _previewKiwiImage = StoreItemAssets.equippedImageFor(selection);
      _changed = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _selectDefault() async {
    await _applyEquipped(const EquippedSelection.none(), '기본 키위로 변경했어요.');
  }

  Future<void> _selectBackground(int gridIndex) async {
    await EquippedAppearancePrefs.saveBackground(gridIndex);
    if (!mounted) return;
    setState(() {
      _backgroundIndex = gridIndex;
      _previewBackground = StoreItemAssets.backgroundColorFor(gridIndex);
      _changed = true;
    });
    final name = StoreItemAssets.displayNameForBackgroundGrid(gridIndex);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$name 배경을 적용했어요!')));
  }

  Future<void> _equipLocally({
    required StoreItemType type,
    required int itemIndex,
    required String displayName,
  }) async {
    if (type == StoreItemType.background) {
      await _selectBackground(itemIndex);
      return;
    }

    final selection = type == StoreItemType.hat
        ? EquippedSelection.hat(itemIndex)
        : EquippedSelection.accessory(itemIndex);
    await _applyEquipped(selection, '$displayName을(를) 착용했어요!');
  }

  Future<void> _handleItemTap({
    required Map<String, dynamic>? apiItem,
    required StoreItemType type,
    required int itemIndex,
    required String displayName,
  }) async {
    final messenger = ScaffoldMessenger.of(context);

    if (apiItem == null) {
      await _equipLocally(type: type, itemIndex: itemIndex, displayName: displayName);
      return;
    }

    final itemId = int.tryParse(apiItem['itemId']?.toString() ?? '') ?? 0;
    final categoryId = int.tryParse(apiItem['itemCategoryId']?.toString() ?? '') ??
        switch (type) {
          StoreItemType.hat => _hatCategoryId,
          StoreItemType.accessory => _accessoryCategoryId,
          StoreItemType.background => _backgroundCategoryId,
        };
    final owned = apiItem['owned'] == true;
    final equippedImage = type == StoreItemType.background
        ? _previewKiwiImage
        : StoreItemAssets.itemAt(type, itemIndex).equippedImage;

    if (itemId == 0 || categoryId == null) {
      messenger.showSnackBar(const SnackBar(content: Text('아이템 정보를 불러오지 못했습니다.')));
      return;
    }

    Future<bool> equip() => ApiService().equipItem(categoryId, itemId);

    if (owned) {
      if (!await equip() || !mounted) {
        messenger.showSnackBar(const SnackBar(content: Text('착용에 실패했습니다.')));
        return;
      }
      if (type == StoreItemType.background) {
        await _selectBackground(itemIndex);
        await _loadStore();
        return;
      }
      final selection = type == StoreItemType.hat
          ? EquippedSelection.hat(itemIndex)
          : EquippedSelection.accessory(itemIndex);
      await EquippedAppearancePrefs.save(selection);
      setState(() {
        _equipped = selection;
        _previewKiwiImage = equippedImage;
        _changed = true;
      });
      await _loadStore();
      messenger.showSnackBar(SnackBar(content: Text('$displayName을(를) 착용했어요!')));
      return;
    }

    if (!await ApiService().purchaseItem(itemId) || !mounted) {
      messenger.showSnackBar(const SnackBar(content: Text('구매에 실패했습니다.')));
      return;
    }

    final equipped = await equip();
    if (!mounted) return;

    if (type == StoreItemType.background) {
      await _selectBackground(itemIndex);
      await _loadStore();
      if (equipped) {
        messenger.showSnackBar(SnackBar(content: Text('$displayName 구매 및 적용 완료!')));
      }
      return;
    }

    final selection = type == StoreItemType.hat
        ? EquippedSelection.hat(itemIndex)
        : EquippedSelection.accessory(itemIndex);
    await EquippedAppearancePrefs.save(selection);
    setState(() {
      _equipped = selection;
      _previewKiwiImage = equippedImage;
      _changed = true;
    });
    await _loadStore();

    if (equipped) {
      messenger.showSnackBar(SnackBar(content: Text('$displayName 구매 및 착용 완료!')));
    } else {
      messenger.showSnackBar(const SnackBar(content: Text('구매는 완료됐지만 착용에 실패했습니다.')));
    }
  }

  List<_StoreTab> _storeTabs() {
    return const [
      _StoreTab(name: '모자', type: StoreItemType.hat),
      _StoreTab(name: '악세서리', type: StoreItemType.accessory),
      _StoreTab(name: '배경', type: StoreItemType.background),
    ];
  }

  int? _categoryIdFor(StoreItemType type) {
    return switch (type) {
      StoreItemType.hat => _hatCategoryId,
      StoreItemType.accessory => _accessoryCategoryId,
      StoreItemType.background => _backgroundCategoryId,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _storeTabs();

    return Scaffold(
      backgroundColor: _previewBackground,
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: KiwiColors.primary))
            : DefaultTabController(
                length: tabs.length,
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context, _changed),
                            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: KiwiColors.primary, size: 20),
                            style: IconButton.styleFrom(backgroundColor: KiwiColors.surface),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: KiwiColors.background,
                              borderRadius: BorderRadius.circular(25),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, spreadRadius: 2),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset('assets/images/kiwi_coin.png', height: 28),
                                const SizedBox(width: 10),
                                Text(
                                  '$_points',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: KiwiColors.textPrimary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Center(
                        child: Image.asset(_previewKiwiImage, height: 250, fit: BoxFit.contain),
                      ),
                    ),
                    TabBar(
                      labelColor: KiwiColors.primary,
                      unselectedLabelColor: KiwiColors.textHint,
                      indicatorColor: KiwiColors.primary,
                      indicatorWeight: 3,
                      labelStyle: const TextStyle(fontWeight: FontWeight.bold),
                      tabs: tabs.map((tab) => Tab(text: tab.name)).toList(),
                    ),
                    Expanded(
                      flex: 4,
                      child: Container(
                        color: KiwiColors.surface,
                        child: TabBarView(
                          children: tabs.map((tab) {
                            final apiItems = _itemsForCategory(_categoryIdFor(tab.type));
                            return switch (tab.type) {
                              StoreItemType.hat => _buildHatGrid(apiItems),
                              StoreItemType.accessory => _buildAccessoryGrid(apiItems),
                              StoreItemType.background => _buildBackgroundGrid(apiItems),
                            };
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHatGrid(List<Map<String, dynamic>> apiItems) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: StoreItemAssets.hatGridCount,
      itemBuilder: (context, gridIndex) {
        final isDefault = StoreItemAssets.isDefaultHatGridIndex(gridIndex);
        final hatIndex = StoreItemAssets.hatIndexFromGrid(gridIndex);
        final name = StoreItemAssets.displayNameForHatGrid(gridIndex);
        final apiItem = hatIndex != null ? StoreItemAssets.findApiItemByName(apiItems, name) : null;
        final equipped = _isHatGridEquipped(gridIndex);
        final shopImage = StoreItemAssets.shopImageForHatGrid(gridIndex);

        final statusText = isDefault
            ? (equipped ? '착용중' : '무료')
            : equipped
                ? '착용중'
                : apiItem == null || apiItem['owned'] == true
                    ? '보유중'
                    : apiItem['price']?.toString() ?? '0';

        return _storeCard(
          name: name,
          shopImage: shopImage,
          statusText: statusText,
          equipped: equipped,
          highlight: equipped || isDefault,
          onTap: () {
            if (isDefault) {
              _selectDefault();
              return;
            }
            _handleItemTap(
              apiItem: apiItem,
              type: StoreItemType.hat,
              itemIndex: hatIndex!,
              displayName: name,
            );
          },
        );
      },
    );
  }

  Widget _buildAccessoryGrid(List<Map<String, dynamic>> apiItems) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: StoreItemAssets.accessoryGridCount,
      itemBuilder: (context, gridIndex) {
        final name = StoreItemAssets.displayNameForAccessoryGrid(gridIndex);
        final apiItem = StoreItemAssets.findApiItemByName(apiItems, name);
        final equipped = _isAccessoryGridEquipped(gridIndex);
        final shopImage = StoreItemAssets.shopImageForAccessoryGrid(gridIndex);

        final statusText = equipped
            ? '착용중'
            : apiItem == null || apiItem['owned'] == true
                ? '보유중'
                : apiItem['price']?.toString() ?? '0';

        return _storeCard(
          name: name,
          shopImage: shopImage,
          statusText: statusText,
          equipped: equipped,
          highlight: equipped || apiItem == null || apiItem['owned'] == true,
          onTap: () => _handleItemTap(
            apiItem: apiItem,
            type: StoreItemType.accessory,
            itemIndex: gridIndex,
            displayName: name,
          ),
        );
      },
    );
  }

  Widget _buildBackgroundGrid(List<Map<String, dynamic>> apiItems) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.75,
      ),
      itemCount: StoreItemAssets.backgroundGridCount,
      itemBuilder: (context, gridIndex) {
        final config = StoreItemAssets.backgrounds[gridIndex];
        final isDefault = StoreItemAssets.isDefaultBackgroundGridIndex(gridIndex);
        final equipped = _isBackgroundGridEquipped(gridIndex);
        final apiItem = StoreItemAssets.findApiItemByName(apiItems, config.name);

        final statusText = isDefault
            ? (equipped ? '적용중' : '무료')
            : apiItem == null
                ? '무료'
                : equipped
                    ? '적용중'
                    : apiItem['owned'] == true
                        ? '보유중'
                        : apiItem['price']?.toString() ?? '0';

        return _backgroundCard(
          name: config.name,
          color: config.color,
          statusText: statusText,
          equipped: equipped,
          onTap: () {
            if (apiItem == null || isDefault) {
              _selectBackground(gridIndex);
              return;
            }
            _handleItemTap(
              apiItem: apiItem,
              type: StoreItemType.background,
              itemIndex: gridIndex,
              displayName: config.name,
            );
          },
        );
      },
    );
  }

  Widget _storeCard({
    required String name,
    required String shopImage,
    required String statusText,
    required bool equipped,
    required bool highlight,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: KiwiColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: equipped ? KiwiColors.primary : KiwiColors.border,
            width: equipped ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Image.asset(shopImage, fit: BoxFit.contain),
              ),
            ),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                statusText,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: highlight ? KiwiColors.primary : KiwiColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _backgroundCard({
    required String name,
    required Color color,
    required String statusText,
    required bool equipped,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: KiwiColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: equipped ? KiwiColors.primary : KiwiColors.border,
            width: equipped ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: KiwiColors.border),
                  ),
                ),
              ),
            ),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                statusText,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: equipped ? KiwiColors.primary : KiwiColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreTab {
  final String name;
  final StoreItemType type;

  const _StoreTab({
    required this.name,
    required this.type,
  });
}
