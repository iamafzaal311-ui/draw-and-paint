import 'package:flutter/material.dart';
import 'models.dart';

import 'screen.dart';

class GuidedColoringScreen extends StatefulWidget {
  final GuidedColorModel model;
  const GuidedColoringScreen({super.key, required this.model});

  @override
  State<GuidedColoringScreen> createState() => _GuidedColoringScreenState();
}

class _GuidedColoringScreenState extends State<GuidedColoringScreen> with SingleTickerProviderStateMixin {
  int currentStepIndex = 0;
  Color? selectedColor;
  Map<int, List<List<Offset>>> userStrokes = {}; // All drawings
  Map<int, Color> stepColors = {}; // Final colors for each part
  
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    // Hint animation for kids to know where to paint
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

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
      backgroundColor: const Color(0xFFF8F9FA), // Premium Light Grey
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.model.title,
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 24),
        ),
        actions: [
          _buildStepCounter(),
        ],
      ),
      body: Column(
        children: [
          // 1. Interactive Painting Canvas
          Expanded(
            child: Stack(
              children: [
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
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
                // Help Text for Kids
                Positioned(
                  top: 10,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
                      ),
                      child: Text(
                        "Paint the ${currentStep.partName}!",
                        style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Premium Palette & Navigation
          _buildBottomSection(currentStep.suggestions),
        ],
      ),
    );
  }

  Widget _buildStepCounter() {
    return Container(
      margin: const EdgeInsets.only(right: 15),
      alignment: Alignment.center,
      child: Text(
        "${currentStepIndex + 1}/${widget.model.steps.length}",
        style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 18),
      ),
    );
  }

  Widget _buildBottomSection(List<Color> suggestions) {
    bool isLastStep = currentStepIndex == widget.model.steps.length - 1;

    return Container(
      padding: const EdgeInsets.only(top: 20, bottom: 30, left: 15, right: 15),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Color Suggestions
          SizedBox(
            height: 70,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: suggestions.length,
              itemBuilder: (context, index) {
                bool isSelected = selectedColor == suggestions[index];
                return GestureDetector(
                  onTap: () => setState(() => selectedColor = suggestions[index]),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    width: isSelected ? 65 : 55,
                    height: isSelected ? 65 : 55,
                    decoration: BoxDecoration(
                      color: suggestions[index],
                      shape: BoxShape.circle,
                      border: Border.all(color: isSelected ? Colors.black : Colors.white, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: suggestions[index].withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 25),
          // Next/Done Button
          ElevatedButton(
            onPressed: () {
              if (isLastStep) {
                Navigator.pop(context); // Finish Game
              } else {
                setState(() {
                  currentStepIndex++;
                  selectedColor = null;
                });
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isLastStep ? Colors.green : Colors.orange,
              minimumSize: const Size(double.infinity, 60),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 5,
            ),
            child: Text(
              isLastStep ? "DONE! 🎉" : "NEXT PART",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}