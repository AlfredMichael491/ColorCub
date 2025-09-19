import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_animate/flutter_animate.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  final AudioPlayer player = AudioPlayer();
  final List<Widget> floatingShapes = [];

  Color currentColor = Colors.white;
  String? colorName;
  bool showColorName = false;

  final Map<Color, String> colorMap = {
    Colors.black: 'Black',
    Colors.red: 'Red',
    Colors.yellow: 'Yellow',
    Colors.blue: 'Blue',
    Colors.pink: 'Pink',
    Colors.orange: 'Orange',
    Colors.purple: 'Purple',
  };

  void _playColorSound(Color color) {
    final name = colorMap[color];
    if (name == null) return;

    final fileName = '${name.toLowerCase()}.mp3';

    player.play(AssetSource('sounds/$fileName'));

    setState(() {
      colorName = name;
      showColorName = true;
    });

    Future.delayed(const Duration(seconds: 1), () {
      setState(() {
        showColorName = false;
      });
    });
  }

  void _addFloatingShape() {
    final screenWidth = MediaQuery.of(context).size.width;
    final double randomLeft = Random().nextDouble() * screenWidth;
    final bool isStar = Random().nextBool();
    final Color shapeColor = Colors.white.withAlpha((0.4 * 255).round());


    final floatingWidget = Positioned(
      bottom: 0,
      left: randomLeft,
      child: Animate(
        effects: [
          MoveEffect(
            begin: const Offset(0, 0),
            end: const Offset(0, -200),
            duration: 2.seconds,
            curve: Curves.easeOut,
          ),
          FadeEffect(
            begin: 1.0,
            end: 0.0,
            duration: 2.seconds,
          ),
        ],
        onComplete: (controller) {
          setState(() {
            if (floatingShapes.isNotEmpty) {
              floatingShapes.removeAt(0);
            }
          });
        },
        child: isStar
            ? Icon(Icons.star, color: shapeColor, size: 40)
            : Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: shapeColor,
                  shape: BoxShape.circle,
                ),
              ),
      ),
    );

    setState(() {
      floatingShapes.add(floatingWidget);
    });
  }

  void _handleTap() {
    final random = Random();
    final colorList = colorMap.keys.toList();
    final randomColor = colorList[random.nextInt(colorList.length)];

    setState(() {
      currentColor = randomColor;
    });

    _playColorSound(randomColor);
    _addFloatingShape();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: Scaffold(
        backgroundColor: currentColor,
        body: Stack(
          children: [
            ...floatingShapes,
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Tap Anywhere',
                    style: TextStyle(
                      fontSize: 24,
                      color: Colors.black45,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  AnimatedOpacity(
                    opacity: showColorName ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 300),
                    child: Text(
                      colorName ?? '',
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
