import 'package:drawpaint/Color_Book/data.dart';
import 'package:drawpaint/Color_Book/screen.dart';
import 'package:drawpaint/drawing_model.dart';
import 'package:flutter/material.dart';
import 'sketch_data.dart';
import 'drawing_screen.dart';

class MagicHomeScreen extends StatefulWidget {
  final int initialTabIndex; 

  const MagicHomeScreen({super.key, this.initialTabIndex = 0});

  @override
  State<MagicHomeScreen> createState() => _MagicHomeScreenState();
}

class _MagicHomeScreenState extends State<MagicHomeScreen> {
  // Ab humein TabController ki zaroorat nahi kyunke hum tabs hide kar rahe hain
  
  @override
  Widget build(BuildContext context) {
    // Dashboard se aaye hue index ke mutabiq title aur data select karna
    bool isTracingMode = widget.initialTabIndex == 0;
    String screenTitle = isTracingMode ? "Let's Trace!" : "Coloring Fun!";
    List<dynamic> currentData = isTracingMode ? mySketches : myColorBooks;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(screenTitle),
              
              // --- MODE BADGE ---
              _buildModeBadge(isTracingMode),

              // --- CONTENT (Grid) ---
              Expanded(
                child: _buildLevelGrid(context, currentData, isTracingMode ? "Draw" : "Color"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Header ko dynamic bana diya
  Widget _buildHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 30, 25, 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("VIVID WORLD", style: TextStyle(color: Colors.white54, fontSize: 14, fontWeight: FontWeight.bold)),
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w900)),
            ],
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: Colors.white70),
          )
        ],
      ),
    );
  }

  Widget _buildModeBadge(bool isTracing) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: (isTracing ? Colors.cyanAccent : Colors.pinkAccent).withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isTracing ? "MODE: TRACING" : "MODE: PAINTING",
        style: TextStyle(
          color: isTracing ? Colors.cyanAccent : Colors.pinkAccent,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          fontSize: 12
        ),
      ),
    );
  }

  Widget _buildLevelGrid(BuildContext context, List<dynamic> dataList, String mode) {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: dataList.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 18,
        mainAxisSpacing: 25,
        childAspectRatio: 0.8,
      ),
      itemBuilder: (context, index) {
        final sketch = dataList[index];
        return _buildArtCard(context, sketch, index, mode);
      },
    );
  }

  Widget _buildArtCard(BuildContext context, dynamic sketch, int index, String mode) {
    bool isDraw = mode == "Draw";
    return GestureDetector(
   onTap: () {
  bool isTracing = widget.initialTabIndex == 0;
  
  if (!isTracing) {
    // --- COLORING MODE ---
    // Yahan hum direct myColorBooks se model uthayenge taake type ka masla na ho
    final selectedColorModel = myColorBooks[index]; 

    Navigator.push(
      context, 
      MaterialPageRoute(
        builder: (_) => GuidedColoringScreen(
          model: selectedColorModel, // Ab ye error nahi dega
        ),
      ),
    );
  } else {
    // --- TRACING MODE ---
    final selectedTracingModel = mySketches[index];

    Navigator.push(
      context, 
      MaterialPageRoute(
        builder: (_) => DrawingScreen(
          model: selectedTracingModel,
        ),
      ),
    );
  }
},
      child: Hero(
        tag: 'sketch_${sketch.name}_${index}_$mode',
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: (isDraw ? Colors.cyan : Colors.pink).withOpacity(0.3),
                blurRadius: 15,
                offset: const Offset(0, 8)
              )
            ],
          ),
          child: Column(
            children: [
              Expanded(
                flex: 4,
                child: Center(
                  child: Text(_getEmoji(sketch.name), style: const TextStyle(fontSize: 50))
                )
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isDraw ? Colors.cyan.shade50 : Colors.pink.shade50,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(25),
                    bottomRight: Radius.circular(25),
                  )
                ),
                child: Text(
                  sketch.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getEmoji(String name) {
    String n = name.toLowerCase();
    if (n.contains('apple')) return "🍎";
    if (n.contains('sunflower')) return "🌻";
    if (n.contains('star')) return "⭐";
    if (n.contains('heart')) return "❤️";
    if (n.contains('car')) return "🚗";
    if (n.contains('fish')) return "🐠";
    return "🎨";
  }
}