import 'package:flutter/material.dart';

// 1. Unified Base Class
abstract class BaseSketchModel {
  final String name;
  final String outline; // Tracing ke liye SVG path string ya Coloring ke liye Asset path
  final List<String> parts; // Tracing ke layers (strings) ya Coloring ke layers (asset paths)

  BaseSketchModel({
    required this.name,
    required this.outline,
    required this.parts,
  });
}

// 2. SketchModel (Tracing ke liye jo SVG paths use karta hai)
class SketchModel extends BaseSketchModel {
  SketchModel({
    required super.name,
    required super.outline,
    required super.parts,
  });
}

// 3. ColorBookModel (Coloring ke liye jo SVG files use karta hai)
class ColorBookModel extends BaseSketchModel {
  ColorBookModel({
    required String name,
    required String svgAsset,
  }) : super(
          name: name,
          outline: svgAsset, // Hamari file ka path 'outline' mein store hoga
          parts: [], // SVG parsing screen ke level par hogi
        );
}

// --- TRACING DATA LIST (Manual SVG Paths) ---
List<BaseSketchModel> mySketches = [
  // 1. Magic Unicorn (Existing)
  SketchModel(
    name: "Magic Unicorn",
    outline: "M 150 250 A 65 60 0 1 1 280 250 Q 280 320 200 320 Q 150 320 150 250",
    parts: [
      "M 150 250 A 65 60 0 1 1 280 250 Q 280 320 200 320 Q 150 320 150 250", // Head
      "M 215 190 L 195 80 L 235 80 Z", // Horn
      "M 280 230 Q 340 180 310 320 T 260 350", // Mane
      "M 180 230 A 5 5 0 1 1 190 230", // Eye
    ],
  ),

  // 2. Smart Robot (Existing)
  SketchModel(
    name: "Smart Robot",
    outline: "M 120 100 H 220 V 190 H 120 Z",
    parts: [
      "M 120 100 H 220 V 190 H 120 Z", // Head
      "M 130 190 V 320 H 210 V 190", // Body
      "M 140 135 H 160 M 180 135 H 200", // Eyes
      "M 110 220 L 80 280 M 230 220 L 260 280", // Arms
    ],
  ),

  // 3. Red Apple (Existing)
  SketchModel(
    name: "Red Apple",
    outline: "M 210 320 C 110 320 100 160 210 180 C 320 160 310 320 210 320",
    parts: [
      "M 210 320 C 110 320 100 160 210 180 C 320 160 310 320 210 320", // Body
      "M 210 180 V 140", // Stem
      "M 210 150 Q 250 120 260 160 Z", // Leaf
    ],
  ),

  // 4. Shiny Star
  SketchModel(
    name: "Shiny Star",
    outline: "M 150 10 L 190 90 L 280 90 L 210 140 L 240 230 L 150 180 L 60 230 L 90 140 L 20 90 L 110 90 Z",
    parts: [
      "M 150 10 L 190 90 L 280 90 L 210 140 L 240 230 L 150 180 L 60 230 L 90 140 L 20 90 L 110 90 Z",
    ],
  ),

  // 5. Friendly Ghost
  SketchModel(
    name: "Friendly Ghost",
    outline: "M 100 300 Q 100 100 200 100 T 300 300 Q 250 280 200 300 T 100 300",
    parts: [
      "M 100 300 Q 100 100 200 100 T 300 300 Q 250 280 200 300 T 100 300", // Body
      "M 160 180 A 10 10 0 1 1 170 180", // Left Eye
      "M 230 180 A 10 10 0 1 1 240 180", // Right Eye
    ],
  ),

  // 6. Sweet Ice Cream
  SketchModel(
    name: "Sweet Ice Cream",
    outline: "M 150 350 L 100 200 H 200 Z",
    parts: [
      "M 150 350 L 100 200 H 200 Z", // Cone
      "M 100 200 A 50 50 0 1 1 200 200", // Scoop
      "M 145 150 A 5 5 0 1 1 155 150", // Cherry
    ],
  ),

  // 7. Little Fish
  SketchModel(
    name: "Little Fish",
    outline: "M 50 200 Q 150 100 250 200 T 50 200",
    parts: [
      "M 50 200 Q 150 100 250 200 T 50 200", // Body
      "M 250 200 L 300 150 V 250 Z", // Tail
      "M 210 180 A 5 5 0 1 1 220 180", // Eye
    ],
  ),

  // 8. Simple House
  SketchModel(
    name: "Simple House",
    outline: "M 100 300 H 250 V 180 H 100 Z",
    parts: [
      "M 100 300 H 250 V 180 H 100 Z", // Base
      "M 100 180 L 175 100 L 250 180 Z", // Roof
      "M 150 300 V 240 H 200 V 300", // Door
    ],
  ),

  // 9. Rocket Ship
  SketchModel(
    name: "Rocket Ship",
    outline: "M 150 50 L 200 150 V 300 H 100 V 150 Z",
    parts: [
      "M 150 50 L 200 150 V 300 H 100 V 150 Z", // Body
      "M 100 250 L 50 320 H 100", // Left Fin
      "M 200 250 L 250 320 H 200", // Right Fin
      "M 130 180 A 20 20 0 1 1 170 180", // Window
    ],
  ),

  // 10. Sunny Sun
  SketchModel(
    name: "Sunny Sun",
    outline: "M 150 150 m -50 0 a 50 50 0 1 0 100 0 a 50 50 0 1 0 -100 0",
    parts: [
      "M 150 150 m -50 0 a 50 50 0 1 0 100 0 a 50 50 0 1 0 -100 0", // Circle
      "M 150 80 V 40 M 150 220 V 260 M 80 150 H 40 M 220 150 H 260", // Rays
    ],
  ),

  // 11. Yummy Burger
  SketchModel(
    name: "Yummy Burger",
    outline: "M 100 200 Q 175 120 250 200 H 100",
    parts: [
      "M 100 200 Q 175 120 250 200 H 100", // Top Bun
      "M 100 210 H 250 V 230 H 100 Z", // Patty
      "M 100 240 Q 175 280 250 240 H 100", // Bottom Bun
    ],
  ),

  // 12. Cute Cat
  SketchModel(
    name: "Cute Cat",
    outline: "M 150 250 A 60 50 0 1 1 270 250 A 60 50 0 1 1 150 250",
    parts: [
      "M 150 250 A 60 50 0 1 1 270 250 A 60 50 0 1 1 150 250", // Head
      "M 170 205 L 160 150 L 200 190 Z", // Left Ear
      "M 250 205 L 260 150 L 220 190 Z", // Right Ear
      "M 190 230 A 5 5 0 1 1 200 230 M 230 230 A 5 5 0 1 1 240 230", // Eyes
    ],
  ),

  // 13. Sailing Boat
  SketchModel(
    name: "Sailing Boat",
    outline: "M 80 250 L 120 320 H 280 L 320 250 Z",
    parts: [
      "M 80 250 L 120 320 H 280 L 320 250 Z", // Base
      "M 200 250 V 100", // Mast
      "M 200 120 L 280 230 H 200 Z", // Sail
    ],
  ),

  // 14. Mushroom
  SketchModel(
    name: "Mushroom",
    outline: "M 100 220 Q 175 100 250 220 Z",
    parts: [
      "M 100 220 Q 175 100 250 220 Z", // Cap
      "M 150 220 V 300 H 200 V 220", // Stem
    ],
  ),

  // 15. Balloon
  SketchModel(
    name: "Red Balloon",
    outline: "M 150 100 A 40 50 0 1 1 150 200 A 40 50 0 1 1 150 100",
    parts: [
      "M 150 100 A 40 50 0 1 1 150 200 A 40 50 0 1 1 150 100", // Balloon
      "M 150 200 L 145 210 H 155 Z", // Knot
      "M 150 210 Q 160 250 150 300", // String
    ],
  ),
];

// --- COLORING DATA LIST (15 SVG Models) ---
