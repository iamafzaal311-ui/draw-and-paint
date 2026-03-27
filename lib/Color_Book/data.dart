import 'package:flutter/material.dart';
import 'models.dart';

final List<GuidedColorModel> myColorBooks = [
  // 1. DELICIOUS BURGER (Step-by-Step)
  GuidedColorModel(
    id: "burger_001",
    title: "Yummy Burger",
    steps: [
      ColorStep(
        partId: "top_bun",
        partName: "Top Bun",
        svgPathData: "M 50 120 Q 150 20 250 120 H 50 Z",
        suggestions: [
          Color(0xFFD2B48C), // Tan
          Color(0xFFCD853F), // Peru
          Color(0xFFDEB887), // BurlyWood
        ],
      ),
      ColorStep(
        partId: "cheese",
        partName: "Melting Cheese",
        svgPathData: "M 60 120 H 240 L 250 140 H 50 Z",
        suggestions: [
          Color(0xFFFFD700), // Gold
          Color(0xFFFFA500), // Orange
          Color(0xFFFFFF00), // Yellow
        ],
      ),
      ColorStep(
        partId: "patty",
        partName: "Beef Patty",
        svgPathData: "M 70 140 H 230 V 170 H 70 Z",
        suggestions: [
          Color(0xFF8B4513), // SaddleBrown
          Color(0xFF5D2906), // Dark Brown
          Color(0xFF3D1C02), // Deep Brown
        ],
      ),
      ColorStep(
        partId: "lettuce",
        partName: "Fresh Lettuce",
        svgPathData: "M 60 170 Q 150 190 240 170 V 185 Q 150 205 60 185 Z",
        suggestions: [
          Color(0xFF32CD32), // LimeGreen
          Color(0xFF228B22), // ForestGreen
          Color(0xFFADFF2F), // GreenYellow
        ],
      ),
      ColorStep(
        partId: "bottom_bun",
        partName: "Bottom Bun",
        svgPathData: "M 50 210 H 250 Q 250 260 150 260 Q 50 260 50 210 Z",
        suggestions: [
          Color(0xFFD2B48C), 
          Color(0xFFBC8F8F), // RosyBrown
          Color(0xFFF4A460), // SandyBrown
        ],
      ),
    ],
  ),

  // 2. HEALTHY APPLE
  GuidedColorModel(
    id: "apple_001",
    title: "Sweet Red Apple",
    steps: [
      ColorStep(
        partId: "apple_body",
        partName: "Apple Body",
        svgPathData: "M 150 250 C 50 250 50 100 150 120 C 250 100 250 250 150 250",
        suggestions: [
          Color(0xFFFF0000), // Red
          Color(0xFFDC143C), // Crimson
          Color(0xFFFF4500), // OrangeRed
        ],
      ),
      ColorStep(
        partId: "stem",
        partName: "Small Stem",
        svgPathData: "M 150 120 V 80",
        suggestions: [
          Color(0xFF5D2906), 
          Color(0xFF8B4513),
        ],
      ),
      ColorStep(
        partId: "leaf",
        partName: "Green Leaf",
        svgPathData: "M 150 90 Q 190 60 200 100 Z",
        suggestions: [
          Color(0xFF00FF00), 
          Color(0xFF008000),
        ],
      ),
    ],
  ),
];