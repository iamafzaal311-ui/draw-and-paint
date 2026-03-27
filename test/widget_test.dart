import 'package:drawpaint/magic_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
// Apne project ka sahi package name yahan check karlein
import 'package:drawpaint/main.dart'; 

void main() {
  testWidgets('Magic Paint App Smoke Test', (WidgetTester tester) async {
    // 1. App ko build karein aur frame trigger karein.
    // Hum direct MagicHomeScreen ko test kar rahe hain jo main.dart mein hai.
    await tester.pumpWidget(const MaterialApp(
      home: MagicHomeScreen()
    ));

    // 2. Verify karein ke Home Screen ka title screen par nazar aa raha hai.
    expect(find.text('Select to Trace & Color'), findsOneWidget);

    // 3. Verify karein ke kam az kam ek drawing card (e.g., 'Love Heart') maujood hai.
    expect(find.text('Love Heart'), findsOneWidget);

    // 4. Tap interaction test: Card par click karein taake Drawing Screen khule.
    await tester.tap(find.text('Love Heart'));
    
    // pumpAndSettle ka matlab hai ke animations (navigation) khatam hone ka intezar karein.
    await tester.pumpAndSettle();

    // 5. Verify karein ke hum Drawing Screen par pohnch gaye hain.
    // Drawing screen ke AppBar mein title 'Tracing: Love Heart' hona chahiye.
    expect(find.text('Tracing: Love Heart'), findsOneWidget);

    // 6. Check karein ke tools column (icons) load ho gaye hain.
    expect(find.byIcon(Icons.edit), findsOneWidget); // Pencil tool
    expect(find.byIcon(Icons.delete), findsOneWidget); // Clear button
  });
}