import 'package:flutter/material.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  final int points;
  final VoidCallback onPageEntered;

  const HomeScreen({
    super.key,
    required this.points,
    required this.onPageEntered,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool showGreeting = false;
  bool _hasAwardedPoints = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasAwardedPoints) {
        widget.onPageEntered();
        _hasAwardedPoints = true;
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _handleTap() {
    setState(() {
      showGreeting = true;
    });

    _timer?.cancel();
    _timer = Timer(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          showGreeting = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double kiwiHeight = 280;
    
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, '/store', arguments: widget.points);
                    },
                    child: Container(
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
                          Image.asset(
                            'assets/images/kiwi_coin.png',
                            height: 38,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            "${widget.points}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 24,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: _handleTap,
                behavior: HitTestBehavior.opaque,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // 1. 키위새 고정 (화면 정중앙보다 약간 위로 배치)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10), // 키위새를 약간 위로 올림
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.asset(
                              'assets/images/kiwi.png',
                              height: kiwiHeight,
                              fit: BoxFit.contain,
                            ),
                            IgnorePointer(
                              child: Transform.translate(
                                offset: const Offset(0, 110),
                                child: Container(
                                  width: 140,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: Colors.transparent,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 20,
                                        spreadRadius: 5,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeOutCubic,
                      
                      bottom: showGreeting 
                          ? (screenHeight / 2) + 50 
                          : (screenHeight / 2) + 60,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 300),
                        opacity: showGreeting ? 1.0 : 0.0,
                        child: const Text(
                          "안녕?",
                          style: TextStyle(
                            fontSize: 50,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF3467A5),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}