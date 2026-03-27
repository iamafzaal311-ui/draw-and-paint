import 'package:flutter/material.dart';

/// [ColorStep] ek single part ki detail rakhta hai (e.g., Burger ka Bun ya Lettuce).
class ColorStep {
  final String partId;        // Unique ID for each part
  final String partName;      // Display name bacho ke liye
  final String svgPathData;   // SVG Path String
  final List<Color> suggestions; // Premium colors for this part

  ColorStep({
    required this.partId,
    required this.partName,
    required this.svgPathData,
    required this.suggestions,
  });

  factory ColorStep.fromJson(Map<String, dynamic> json) {
    return ColorStep(
      partId: json['partId'] ?? '',
      partName: json['partName'] ?? '',
      svgPathData: json['svgPathData'] ?? '',
      suggestions: (json['suggestions'] as List)
          .map((c) => Color(int.parse(c)))
          .toList(),
    );
  }
}

/// [GuidedColorModel] poori drawing book ka main model hai.
class GuidedColorModel {
  final String id;            
  final String title;         
  final String? previewImage; 
  final List<ColorStep> steps; 

  GuidedColorModel({
    required this.id,
    required this.title,
    this.previewImage,
    required this.steps,
  });

  // --- 🛠️ HOME SCREEN FIX: Getters add kiye gaye hain ---
  
  /// Agar aapka purana code '.name' dhoond raha hai, to ye usay 'title' return karega.
  String get name => title;

  /// Agar aapka purana code '.thumbnail' dhoond raha hai, to ye 'previewImage' return karega.
  String? get thumbnail => previewImage;

  // ---------------------------------------------------

  int get totalSteps => steps.length;

  bool get isValid => title.isNotEmpty && steps.isNotEmpty;

  factory GuidedColorModel.fromJson(Map<String, dynamic> json) {
    return GuidedColorModel(
      id: json['id'] ?? '',
      title: json['title'] ?? 'New Drawing',
      previewImage: json['previewImage'],
      steps: (json['steps'] as List)
          .map((step) => ColorStep.fromJson(step))
          .toList(),
    );
  }
}