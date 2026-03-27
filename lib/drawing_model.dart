import 'package:flutter/material.dart';

enum BrushType { pencil, pen, marker, thickMarker, neon, magic } // Added Neon & Magic
enum PaintStyle { solid, oil, water, spray, oldPaint }
enum DrawingTool { pencil, circle, square, rectangle, eraser, star } // Added Star shape

class SketchModel {
  final String name;
  final List<String> svgPaths; 
  final List<Color> partColors; 

  SketchModel({
    required this.name,
    required this.svgPaths,
    required this.partColors,
  });
}

class TraceableSegment {
  final Path path; 
  Color fillColor; 
  double percentComplete; 
  bool isFinished; 

  TraceableSegment({
    required this.path,
    required this.fillColor,
    this.percentComplete = 0.0,
    this.isFinished = false,
  });
}

/// [DrawnShape] ko "Advanced" banaya gaya hai Effects support ke liye
class DrawnShape {
  final List<Offset> points; 
  final Offset? startPoint;  
  final Offset? endPoint;    
  final Color color;
  final double strokeWidth;
  final DrawingTool tool;
  
  // --- Advanced Features Fields ---
  final bool hasGlow;         // Neon effect ke liye
  final List<Offset> particles; // Magic brush ke particles store karne ke liye
  final Gradient? gradient;   // Premium fill ke liye

  DrawnShape({
    this.points = const [],
    this.startPoint,
    this.endPoint,
    required this.color,
    required this.strokeWidth,
    required this.tool,
    this.hasGlow = false,
    this.particles = const [],
    this.gradient,
  });
}