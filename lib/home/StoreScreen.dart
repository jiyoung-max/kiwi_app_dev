import 'package:flutter/material.dart';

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
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: DefaultTabController(
          length: 4,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Color(0xFF3467A5)),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFE1EBF5),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset('assets/images/kiwi_coin.png', height: 28),
                          const SizedBox(width: 10),
                          Text(
                            "${widget.currentPoints}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold, 
                              fontSize: 20,
                              color: Colors.black87,
                            ),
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
                  child: Image.asset(
                    'assets/images/kiwi.png', 
                    height: 250,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
              const TabBar(
                labelColor: Color(0xFF3467A5),
                unselectedLabelColor: Colors.grey,
                indicatorColor: Color(0xFF3467A5),
                indicatorWeight: 3,
                labelStyle: TextStyle(fontWeight: FontWeight.bold),
                tabs: [
                  Tab(text: "모자"),
                  Tab(text: "목걸이"),
                  Tab(text: "배경"),
                  Tab(text: "기타"),
                ],
              ),
              Expanded(
                flex: 4,
                child: Container(
                  color: const Color(0xFFF8F9FA),
                  child: TabBarView(
                    children: [
                      _buildTabContent("assets/images/kiwihat_01.png", "100"),
                      _buildEmptyContent("목걸이 준비 중"),
                      _buildEmptyContent("배경 준비 중"),
                      _buildEmptyContent("기타 준비 중"),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(String imagePath, String price) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.8,
      ),
      itemCount: 1,
      itemBuilder: (context, index) {
        return _buildShopItem(imagePath, price);
      },
    );
  }

  Widget _buildEmptyContent(String message) {
    return Center(
      child: Text(message, style: const TextStyle(color: Colors.grey)),
    );
  }

  Widget _buildShopItem(String imagePath, String price) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.image_not_supported, color: Colors.grey);
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  price,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Color(0xFF3467A5),
                  ),
                ),
                const SizedBox(width: 4),
                Image.asset('assets/images/kiwi_coin.png', height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}