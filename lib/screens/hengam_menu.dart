import 'package:flutter/material.dart';

class HengamMenu extends StatelessWidget {
  final VoidCallback onStart;

  const HengamMenu({
    super.key,
    required this.onStart,
  });

  static const Color _darkGreen = Color(0xFF17251F);
  static const Color _sand = Color(0xFFD8C5A0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _darkGreen,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // پس‌زمینه طبیعی جزیره
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF526B65),
                  Color(0xFF344F43),
                  Color(0xFF17251F),
                  Color(0xFF101A16),
                ],
                stops: [0.0, 0.38, 0.72, 1.0],
              ),
            ),
          ),

          // لایه تاریک برای خوانایی نوشته‌ها
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.center,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Color(0x660B1712),
                  Color(0xE6101A16),
                ],
                stops: [0.0, 0.48, 1.0],
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 48,
                vertical: 22,
              ),
              child: Row(
                children: [
                  // عنوان بازی
                  Expanded(
                    flex: 5,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 48,
                          height: 3,
                          color: _sand,
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'HENGAM',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 48,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 8,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'MYSTERY ISLAND',
                          style: TextStyle(
                            color: _sand,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 4,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Container(
                          width: 190,
                          height: 1,
                          color: Colors.white30,
                        ),
                        const SizedBox(height: 13),
                        const Text(
                          'هر جزیره داستانی دارد؛\nداستان این یکی هنوز کشف نشده است.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            height: 1.8,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 35),

                  // دکمه شروع
                  Expanded(
                    flex: 4,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'آماده‌ای وارد جزیره شوی؟',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            onPressed: onStart,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _sand,
                              foregroundColor: const Color(0xFF263329),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'شروع ماجراجویی',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Icon(
                                  Icons.arrow_forward,
                                  size: 19,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 17),
                        const Text(
                          'نسخه آزمایشی 0.1.0',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 11,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Text(
              'A GAME BY AVAJ.LAB',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white54,
                fontSize: 10,
                letterSpacing: 3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
