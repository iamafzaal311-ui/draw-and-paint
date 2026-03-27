import 'package:drawpaint/magic_home_screen.dart';
import 'package:flutter/material.dart';

class MainHubScreen extends StatelessWidget {
  const MainHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1e3c72), Color(0xFF2a5298)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Text(
                "VIVID WORLD",
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              const Text(
                "Choose your creative adventure!",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const Spacer(),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Column(
                  children: [
                    // --- CARD 1: DRAW & TRACE (Opens MagicHomeScreen at Tab 0) ---
                    // --- CARD 1: DRAW & TRACE ---
_buildSelectionCard(
  context,
  title: "Draw & Trace",
  subtitle: "Learn to draw step by step",
  icon: Icons.brush,
  startColor: Colors.cyanAccent,
  endColor: Colors.blueAccent,
  onTap: () {
    // Ye sirf Tracing wali grid screen khole ga
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MagicHomeScreen(
          initialTabIndex: 0, // Sirf tracing wala tab
          key: ValueKey('tracing_only'),
        ),
      ),
    );
  },
),

const SizedBox(height: 25),

// --- CARD 2: COLOR BOOK ---
_buildSelectionCard(
  context,
  title: "Color Book",
  subtitle: "Fill colors in amazing shapes",
  icon: Icons.palette,
  startColor: Colors.pinkAccent,
  endColor: Colors.deepPurpleAccent,
  onTap: () {
    // Agar aap chahte hain ke ye seedha coloring list par jaye:
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const MagicHomeScreen(
          initialTabIndex: 1, // Seedha Coloring Book wali grid
          key: ValueKey('coloring_only'),
        ),
      ),
    );
  },
),
                  ],
                ),
              ),
              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }

  // --- UPDATED CARD WIDGET ---
  Widget _buildSelectionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color startColor,
    required Color endColor,
    required VoidCallback onTap, // Added explicit onTap
  }) {
    return GestureDetector(
      onTap: onTap, // Custom action for each card
      child: Container(
        width: double.infinity,
        height: 160,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [startColor, endColor]),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: startColor.withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -20,
              child: CircleAvatar(
                radius: 60,
                backgroundColor: Colors.white.withOpacity(0.1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(25.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: endColor, size: 35),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}