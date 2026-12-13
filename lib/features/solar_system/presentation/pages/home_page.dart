import 'package:flutter/material.dart';
import 'package:orbite/core/widgets/floating_nav_bar.dart';
import 'package:orbite/features/home/presentation/pages/cosmic_explore.dart';
import 'package:orbite/features/learn/presentation/pages/learn_page.dart';
import 'package:orbite/features/settings/presentation/pages/settings_page.dart';
import 'package:orbite/features/trivia/presentation/pages/trivia_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: [
              const CosmicExplore(),
              LearnPage(isActive: _currentIndex == 1),
              const TriviaPage(),
              const SettingsPage(),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingNavBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
            ),
          ),
        ],
      ),
    );
  }
}