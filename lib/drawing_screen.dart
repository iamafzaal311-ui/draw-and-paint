import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'package:path_drawing/path_drawing.dart';
import 'drawing_model.dart'; // Ensure this file exists with TraceableSegment class
import 'sketch_data.dart';

enum BrushType { pencil, pen, marker, thickMarker, neon, eraser }
enum PaintingCategory { solid, oil, water, spray, oldPaint }
enum AppMode { draw, fill, shape }
enum ShapeType { circle, rectangle, line }

class FreeDrawnLine {
  final List<Offset> points;
  final Color color;
  final double width;
  final PaintingCategory style;
  final bool hasGlow;
  final bool isEraser;
  final ShapeType? shapeType;

  FreeDrawnLine({
    required this.points,
    required this.color,
    required this.width,
    required this.style,
    this.hasGlow = false,
    this.isEraser = false,
    this.shapeType,
  });
}

class DrawingScreen extends StatefulWidget {
  final BaseSketchModel model;
 
  
  const DrawingScreen({super.key, required this.model});

  @override
  _DrawingScreenState createState() => _DrawingScreenState();
}

class _DrawingScreenState extends State<DrawingScreen> with TickerProviderStateMixin {
  AppMode currentMode = AppMode.draw;
  ShapeType selectedShape = ShapeType.rectangle;
  BrushType selectedBrush = BrushType.pen;
  List<TraceableSegment> segments = [];
  List<FreeDrawnLine> freeLines = [];
  List<Offset> currentLinePoints = [];

  int activeIndex = 0;
  bool tracingComplete = false;

  PaintingCategory selectedCategory = PaintingCategory.solid;
  Color activeColor = Colors.black;

  @override
  void initState() {
    super.initState();
    _initSegments();
  }

  void _initSegments() {
    setState(() {
      segments = List.generate(widget.model.parts.length, (index) {
        return TraceableSegment(
          path: parseSvgPathData(widget.model.parts[index]),
          fillColor: Colors.transparent,
        );
      });
      activeIndex = 0;
      tracingComplete = false;
      freeLines.clear();
      currentLinePoints.clear();
    });
  }

  double get brushWidth {
    switch (selectedBrush) {
      case BrushType.pencil: return 2.0;
      case BrushType.pen: return 5.0;
      case BrushType.marker: return 12.0;
      case BrushType.thickMarker: return 22.0;
      case BrushType.neon: return 10.0;
      case BrushType.eraser: return 30.0;
      default: return 5.0;
    }
  }

  void _handlePanUpdate(Offset localPos) {
    if (currentMode == AppMode.fill) return;

    if (!tracingComplete && activeIndex < segments.length) {
      // Tracing Logic
      var segment = segments[activeIndex];
      ui.PathMetrics metrics = segment.path.computeMetrics();

      Path totalPath = Path();
      for (var seg in segments) {
        totalPath.addPath(seg.path, Offset.zero);
      }
      Rect bounds = totalPath.getBounds();

      double boardWidth = 350 - 24;
      double boardHeight = 420 - 24;
      double scaleX = (boardWidth * 0.8) / bounds.width;
      double scaleY = (boardHeight * 0.8) / bounds.height;
      double scale = scaleX < scaleY ? scaleX : scaleY;

      double dx = (boardWidth / 2) - (bounds.width * scale / 2) - (bounds.left * scale);
      double dy = (boardHeight / 2) - (bounds.height * scale / 2) - (bounds.top * scale);

      Offset adjustedPos = Offset(
        (localPos.dx - dx) / scale,
        (localPos.dy - dy) / scale,
      );

      for (var metric in metrics) {
        ui.Tangent? tangent = metric.getTangentForOffset(metric.length * segment.percentComplete);
        if (tangent != null && (tangent.position - adjustedPos).distance < 45) {
          setState(() {
            segment.percentComplete += 0.04;
            if (segment.percentComplete >= 1.0) {
              segment.percentComplete = 1.0;
              segment.isFinished = true;
              if (activeIndex < segments.length - 1) {
                activeIndex++;
              } else {
                tracingComplete = true;
                HapticFeedback.heavyImpact();
              }
            }
          });
        }
      }
    } else if (tracingComplete) {
      // Drawing Logic
      setState(() {
        if (currentMode == AppMode.shape) {
          if (currentLinePoints.isEmpty) {
            currentLinePoints.add(localPos);
          } else {
            if (currentLinePoints.length > 1) {
              currentLinePoints[1] = localPos;
            } else {
              currentLinePoints.add(localPos);
            }
          }
        } else {
          currentLinePoints.add(localPos);
        }
      });
    }
  }

  void _handleTap(Offset localPos) {
    if (currentMode != AppMode.fill) return;

    Path totalPath = Path();
    for (var seg in segments) {
      totalPath.addPath(seg.path, Offset.zero);
    }
    Rect bounds = totalPath.getBounds();

    double boardWidth = 350 - 24;
    double boardHeight = 420 - 24;
    double scaleX = (boardWidth * 0.8) / bounds.width;
    double scaleY = (boardHeight * 0.8) / bounds.height;
    double scale = scaleX < scaleY ? scaleX : scaleY;

    double dx = (boardWidth / 2) - (bounds.width * scale / 2) - (bounds.left * scale);
    double dy = (boardHeight / 2) - (bounds.height * scale / 2) - (bounds.top * scale);

    Offset adjustedPos = Offset(
      (localPos.dx - dx) / scale,
      (localPos.dy - dy) / scale,
    );

    for (var segment in segments) {
      if (segment.isFinished && segment.path.contains(adjustedPos)) {
        setState(() => segment.fillColor = activeColor);
        HapticFeedback.lightImpact();
        break;
      }
    }
  }

  void _handleUndo() {
    setState(() {
      if (freeLines.isNotEmpty) {
        freeLines.removeLast();
      } else {
        for (var segment in segments.reversed) {
          if (segment.fillColor != Colors.transparent) {
            segment.fillColor = Colors.transparent;
            break;
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Stack(
          children: [
            _buildEaselStand(),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildDrawingBoard(),
                  const SizedBox(height: 100),
                ],
              ),
            ),
            _buildTopActions(),
            _buildBrushSidebar(),
            _buildBottomPanel(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopActions() {
    return Positioned(
      top: 50, right: 20,
      child: Row(
        children: [
          _circleIconButton(Icons.undo_rounded, _handleUndo, Colors.white),
          const SizedBox(width: 15),
          _circleIconButton(Icons.refresh_rounded, _initSegments, Colors.red),
        ],
      ),
    );
  }

  Widget _circleIconButton(IconData icon, VoidCallback onTap, Color color) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24),
        ),
        child: Icon(icon, color: color, size: 26),
      ),
    );
  }

  Widget _buildBrushSidebar() {
    return Positioned(
      left: 20,
      top: MediaQuery.of(context).size.height * 0.25,
      child: Column(
        children: BrushType.values.map((type) => _sidebarIcon(type)).toList(),
      ),
    );
  }

  Widget _sidebarIcon(BrushType type) {
    bool isSelected = selectedBrush == type;
    return GestureDetector(
      onTap: () => setState(() => selectedBrush = type),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.cyanAccent.withOpacity(0.2) : Colors.black26,
          shape: BoxShape.circle,
          border: Border.all(color: isSelected ? Colors.cyanAccent : Colors.white10, width: 1.5),
        ),
        child: Icon(_getIcon(type), color: isSelected ? Colors.cyanAccent : Colors.white60, size: 24),
      ),
    );
  }

  Widget _buildDrawingBoard() {
    return Container(
      width: 330, height: 420,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF3E2723),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 30, offset: const Offset(0, 15))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(5),
        child: Container(
          color: Colors.white,
          child: GestureDetector(
            onPanStart: (d) => tracingComplete ? setState(() => currentLinePoints = [d.localPosition]) : null,
            onPanUpdate: (d) => _handlePanUpdate(d.localPosition),
            onPanEnd: (_) {
              if (tracingComplete && currentLinePoints.isNotEmpty) {
                setState(() {
                  freeLines.add(FreeDrawnLine(
                    points: List.from(currentLinePoints),
                    color: activeColor,
                    width: brushWidth,
                    style: selectedCategory,
                    hasGlow: selectedBrush == BrushType.neon,
                    isEraser: selectedBrush == BrushType.eraser,
                    shapeType: currentMode == AppMode.shape ? selectedShape : null,
                  ));
                  currentLinePoints.clear();
                });
              }
            },
            onTapDown: (d) => _handleTap(d.localPosition),
            child: CustomPaint(
              painter: ProStudioPainter(
                segments: segments,
                freeLines: freeLines,
                currentLine: currentLinePoints,
                activeIndex: activeIndex,
                paintStyle: selectedCategory,
                strokeWidth: brushWidth,
                activeColor: activeColor,
                isTracingComplete: tracingComplete,
                currentBrush: selectedBrush,
                currentAppMode: currentMode,
                currentSelectedShape: selectedShape,
              ),
              size: Size.infinite,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Positioned(
      bottom: 20, left: 15, right: 15,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(35),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              borderRadius: BorderRadius.circular(35),
              border: Border.all(color: Colors.white12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (currentMode == AppMode.shape)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _shapeIconButton(Icons.crop_square_rounded, ShapeType.rectangle),
                        _shapeIconButton(Icons.circle_outlined, ShapeType.circle),
                        _shapeIconButton(Icons.horizontal_rule_rounded, ShapeType.line),
                      ],
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _modeSwitcher(Icons.edit_note_rounded, "Trace", AppMode.draw),
                    _modeSwitcher(Icons.format_color_fill_rounded, "Fill", AppMode.fill),
                    _modeSwitcher(Icons.category_rounded, "Shapes", AppMode.shape),
                  ],
                ),
                const Divider(color: Colors.white10, height: 20),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      Colors.black, Colors.red, Colors.blue, Colors.green,
                      Colors.yellow, Colors.orange, Colors.pink, Colors.purple, Colors.white
                    ].map((c) => _colorPicker(c)).toList(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _shapeIconButton(IconData icon, ShapeType type) {
    bool isSelected = selectedShape == type;
    return IconButton(
      icon: Icon(icon, color: isSelected ? Colors.cyanAccent : Colors.white54),
      onPressed: () => setState(() => selectedShape = type),
    );
  }

  Widget _modeSwitcher(IconData icon, String label, AppMode mode) {
    bool isSelected = currentMode == mode;
    return GestureDetector(
      onTap: () => setState(() => currentMode = mode),
      child: Column(
        children: [
          Icon(icon, color: isSelected ? Colors.cyanAccent : Colors.white38, size: 28),
          Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.white38, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _colorPicker(Color c) {
    bool isSelected = activeColor == c;
    return GestureDetector(
      onTap: () => setState(() => activeColor = c),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(horizontal: 6),
        width: 32, height: 32,
        decoration: BoxDecoration(
          color: c, shape: BoxShape.circle,
          border: Border.all(color: isSelected ? Colors.white : Colors.white24, width: isSelected ? 3 : 1),
        ),
      ),
    );
  }

  IconData _getIcon(BrushType t) {
    switch (t) {
      case BrushType.pencil: return Icons.edit;
      case BrushType.pen: return Icons.gesture;
      case BrushType.marker: return Icons.brush;
      case BrushType.thickMarker: return Icons.format_paint;
      case BrushType.neon: return Icons.wb_incandescent_rounded;
      case BrushType.eraser: return Icons.auto_fix_normal_rounded;
    }
  }

  Widget _buildEaselStand() {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 140),
        child: CustomPaint(painter: EaselPainter(), size: const Size(450, 500)),
      ),
    );
  }
}

// --- PAINTERS ---

class ProStudioPainter extends CustomPainter {
  final List<TraceableSegment> segments;
  final List<FreeDrawnLine> freeLines;
  final List<Offset> currentLine;
  final int activeIndex;
  final PaintingCategory paintStyle;
  final double strokeWidth;
  final Color activeColor;
  final bool isTracingComplete;
  final BrushType currentBrush;
  final AppMode currentAppMode;
  final ShapeType currentSelectedShape;

  ProStudioPainter({
    required this.segments, required this.freeLines, required this.currentLine,
    required this.activeIndex, required this.paintStyle, required this.strokeWidth,
    required this.activeColor, required this.isTracingComplete,
    required this.currentBrush, required this.currentAppMode,
    required this.currentSelectedShape,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Path totalPath = Path();
    for (var seg in segments) {
      totalPath.addPath(seg.path, Offset.zero);
    }
    Rect bounds = totalPath.getBounds();

    double scaleX = (size.width * 0.8) / bounds.width;
    double scaleY = (size.height * 0.8) / bounds.height;
    double scale = scaleX < scaleY ? scaleX : scaleY;

    double dx = (size.width / 2) - (bounds.width * scale / 2) - (bounds.left * scale);
    double dy = (size.height / 2) - (bounds.height * scale / 2) - (bounds.top * scale);

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);

    // 1. Traceable SVG segments
    Paint dottedPaint = Paint()..color = Colors.grey.shade300..style = PaintingStyle.stroke..strokeWidth = 1.2 / scale;
    Paint tracingPaint = Paint()..color = Colors.black..strokeWidth = 3.5 / scale..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;

    for (var seg in segments) {
      if (!seg.isFinished) {
        canvas.drawPath(dashPath(seg.path, dashArray: CircularIntervalList<double>([4, 6])), dottedPaint);
      }
      if (seg.percentComplete > 0) {
        ui.PathMetrics metrics = seg.path.computeMetrics();
        for (var metric in metrics) {
          canvas.drawPath(metric.extractPath(0, metric.length * seg.percentComplete), tracingPaint);
        }
      }
      if (seg.fillColor != Colors.transparent) {
        Paint fPaint = Paint()..color = seg.fillColor..style = PaintingStyle.fill;
        canvas.drawPath(seg.path, fPaint);
        canvas.drawPath(seg.path, tracingPaint);
      }
    }

    // 2. Saved Free Lines & Shapes
    for (var line in freeLines) {
      Paint p = Paint()
        ..color = line.color
        ..strokeWidth = line.width / scale
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      if (line.isEraser) p.blendMode = BlendMode.clear;
      _applyEffect(p, line.style);

      if (line.shapeType != null) {
        _drawShape(canvas, line.points, p, line.shapeType!);
      } else {
        _drawSmoothLine(canvas, line.points, p, line.hasGlow, scale);
      }
    }

    // 3. Current Active Drawing
    if (currentLine.isNotEmpty) {
      Paint p = Paint()
        ..color = currentBrush == BrushType.eraser ? Colors.transparent : activeColor
        ..strokeWidth = strokeWidth / scale
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      if (currentBrush == BrushType.eraser) p.blendMode = BlendMode.clear;
      _applyEffect(p, paintStyle);

      if (currentAppMode == AppMode.shape) {
        _drawShape(canvas, currentLine, p, currentSelectedShape);
      } else {
        _drawSmoothLine(canvas, currentLine, p, currentBrush == BrushType.neon, scale);
      }
    }

    canvas.restore();
  }

  void _drawShape(Canvas canvas, List<Offset> points, Paint paint, ShapeType type) {
    if (points.length < 2) return;
    Rect rect = Rect.fromPoints(points.first, points.last);
    switch (type) {
      case ShapeType.rectangle: canvas.drawRect(rect, paint); break;
      case ShapeType.circle: canvas.drawOval(rect, paint); break;
      case ShapeType.line: canvas.drawLine(points.first, points.last, paint); break;
    }
  }

  void _drawSmoothLine(Canvas canvas, List<Offset> points, Paint paint, bool hasGlow, double scale) {
    if (points.length < 2) return;
    Path path = Path()..moveTo(points[0].dx, points[0].dy);
    for (int i = 1; i < points.length - 1; i++) {
      final p0 = points[i];
      final p1 = points[i + 1];
      path.quadraticBezierTo(p0.dx, p0.dy, (p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
    }
    
    if (hasGlow) {
      Paint glow = Paint()
        ..color = paint.color.withOpacity(0.5)
        ..strokeWidth = paint.strokeWidth * 2
        ..style = PaintingStyle.stroke
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 10 / scale);
      canvas.drawPath(path, glow);
    }
    canvas.drawPath(path, paint);
  }

  void _applyEffect(Paint p, PaintingCategory cat) {
    switch (cat) {
      case PaintingCategory.water:
        p.maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
        p.color = p.color.withOpacity(0.6);
        break;
      case PaintingCategory.spray:
        p.maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);
        break;
      default: break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class EaselPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint woodPaint = Paint()..color = const Color(0xFF3E2723)..style = PaintingStyle.stroke..strokeWidth = 10..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(110, 0), const Offset(40, 480), woodPaint);
    canvas.drawLine(const Offset(340, 0), const Offset(410, 480), woodPaint);
    canvas.drawLine(const Offset(225, -10), const Offset(225, 450), woodPaint);
    canvas.drawLine(const Offset(20, 400), const Offset(430, 400), woodPaint..strokeWidth = 15);
  }
  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}