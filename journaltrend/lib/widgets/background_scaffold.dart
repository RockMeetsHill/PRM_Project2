import 'package:flutter/material.dart';

class BackgroundScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final FloatingActionButton? floatingActionButton;
  final Widget? drawer;
  final bool extendBody;
  final bool extendBodyBehindAppBar;
  final SafeArea? safeArea;

  const BackgroundScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.drawer,
    this.extendBody = false,
    this.extendBodyBehindAppBar = false,
    this.safeArea,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Background will show through
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      drawer: drawer,
      extendBody: extendBody,
      extendBodyBehindAppBar: extendBodyBehindAppBar,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            // A deep, premium OLED-friendly slate and violet-indigo gradient
            colors: [
              Color(0xFF0A0A0E), // Very dark slate/black
              Color(0xFF131120), // Deep muted violet
              Color(0xFF0F172A), // Slate blue
            ],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: safeArea ?? body,
      ),
    );
  }
}
