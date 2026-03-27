import 'package:flutter/material.dart';
import 'package:path_drawing/path_drawing.dart';
import 'models.dart';

class GuidedPainter extends CustomPainter {
  final List<ColorStep> steps;
  final int currentStepIndex;
  final Map<int, List<List<Offset>>> userStrokes;
  final Map<int, Color> stepColors;

  GuidedPainter({
    required this.steps,
    required this.currentStepIndex,
    required this.userStrokes,
    required this.stepColors,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Optimization: Pre-calculate scaling
    for (int i = 0; i < steps.length; i++) {
      Path path = parseSvgPathData(steps[i].svgPathData);
      Rect bounds = path.getBounds();
      
      double scale = (size.width / (bounds.width + 100) < size.height / (bounds.height + 150)) 
                     ? size.width / (bounds.width + 100) 
                     : size.height / (bounds.height + 150);

      canvas.save();
      canvas.translate(size.width / 2 - bounds.center.dx * scale, size.height / 2 - bounds.center.dy * scale);
      canvas.scale(scale);

      // 1. Draw User Paint (Clipping is heavy, but necessary)
      if (userStrokes.containsKey(i) && userStrokes[i]!.isNotEmpty) {
        canvas.save();
        canvas.clipPath(path);
        final paint = Paint()
          ..color = stepColors[i] ?? Colors.transparent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 25.0 / scale
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

        for (var stroke in userStrokes[i]!) {
          if (stroke.isEmpty) continue;
          final drawPath = Path();
          drawPath.moveTo(_toLocal(stroke[0], size, bounds, scale).dx, _toLocal(stroke[0], size, bounds, scale).dy);
          for (int j = 1; j < stroke.length; j++) {
            var p = _toLocal(stroke[j], size, bounds, scale);
            drawPath.lineTo(p.dx, p.dy);
          }
          canvas.drawPath(drawPath, paint);
        }
        canvas.restore();
      }

      // 2. Simple Outline
      final isCurrent = (i == currentStepIndex);
      canvas.drawPath(path, Paint()
        ..color = isCurrent ? Colors.black : Colors.black.withAlpha(30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 / scale);

      canvas.restore();
    }
  }

  Offset _toLocal(Offset screenPos, Size canvasSize, Rect bounds, double scale) {
    return Offset(
      (screenPos.dx - canvasSize.width / 2) / scale + bounds.center.dx,
      (screenPos.dy - canvasSize.height / 2) / scale + bounds.center.dy,
    );
  }

  @override
  bool shouldRepaint(GuidedPainter oldDelegate) => true; 
}

// --- 2. THE SCREEN UI ---
class GuidedColoringScreen extends StatefulWidget {
  final GuidedColorModel model;
  const GuidedColoringScreen({super.key, required this.model});

  @override
  State<GuidedColoringScreen> createState() => _GuidedColoringScreenState();
}

class _GuidedColoringScreenState extends State<GuidedColoringScreen> with SingleTickerProviderStateMixin {
  int currentStepIndex = 0;
  Color? selectedColor;
  Map<int, List<List<Offset>>> userStrokes = {}; 
  Map<int, Color> stepColors = {}; 
  
  void _handlePanUpdate(DragUpdateDetails details, Size size) {
    if (selectedColor == null) return;
    RenderBox box = context.findRenderObject() as RenderBox;
    Offset localPos = box.globalToLocal(details.globalPosition);

    setState(() {
      userStrokes.putIfAbsent(currentStepIndex, () => [[]]);
      stepColors[currentStepIndex] = selectedColor!;
      userStrokes[currentStepIndex]!.last.add(localPos);
    });
  }

  @override
  Widget build(BuildContext context) {
    var currentStep = widget.model.steps[currentStepIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(widget.model.title, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        actions: [ _buildStepCounter() ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: LayoutBuilder(builder: (context, constraints) {
                return GestureDetector(
                  onPanUpdate: (d) => _handlePanUpdate(d, constraints.biggest),
                  onPanEnd: (_) => userStrokes[currentStepIndex]?.add([]),
                  child: CustomPaint(
                    size: constraints.biggest,
                    painter: GuidedPainter(
                      steps: widget.model.steps,
                      currentStepIndex: currentStepIndex,
                      userStrokes: userStrokes,
                      stepColors: stepColors,
                    ),
                  ),
                );
              }),
            ),
          ),
          _buildBottomSection(currentStep.suggestions),
        ],
      ),
    );
  }

  Widget _buildStepCounter() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(right: 15),
        child: Text("${currentStepIndex + 1}/${widget.model.steps.length}", 
        style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
    );
  }

  Widget _buildBottomSection(List<Color> suggestions) {
    bool isLastStep = currentStepIndex == widget.model.steps.length - 1;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(40))),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 70,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: suggestions.length,
              itemBuilder: (context, index) {
                bool isSel = selectedColor == suggestions[index];
                return GestureDetector(
                  onTap: () => setState(() => selectedColor = suggestions[index]),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: isSel ? 60 : 50,
                    decoration: BoxDecoration(color: suggestions[index], shape: BoxShape.circle, border: Border.all(color: isSel ? Colors.black : Colors.white, width: 3)),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: () {
              if (isLastStep) Navigator.pop(context);
              else setState(() { currentStepIndex++; selectedColor = null; });
            },
            style: ElevatedButton.styleFrom(backgroundColor: isLastStep ? Colors.green : Colors.orange, minimumSize: const Size(double.infinity, 55), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
            child: Text(isLastStep ? "DONE! 🎉" : "NEXT PART", style: const TextStyle(fontSize: 18, color: Colors.white)),
          ),
        ],
      ),
    );
  }
  void _showFinishDialog() {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 20),
          const Text("🎉 Beautiful Work! 🎉", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          
          // Final Image Preview (Chota version of canvas)
          Container(
            height: 250,
            width: 250,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orange.shade100, width: 4)
            ),
            child: CustomPaint(
              painter: GuidedPainter(
                steps: widget.model.steps,
                currentStepIndex: -1, // Sub outline light dikhane ke liye
                userStrokes: userStrokes,
                stepColors: stepColors,
              ),
            ),
          ),
          
          const Padding(
            padding: EdgeInsets.all(15.0),
            child: Text("Afzaal, you are a great artist!", textAlign: TextAlign.center),
          ),
          
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: StadiumBorder()),
            child: const Text("CLOSE", style: TextStyle(color: Colors.white)),
          ),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );
}
}