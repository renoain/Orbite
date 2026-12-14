import 'package:flutter/material.dart';
import 'package:orbite/core/widgets/floating_nav_bar.dart';
import 'package:orbite/core/widgets/home_tutorial.dart';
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
  final HomeTutorialKeys _tutorialKeys = HomeTutorialKeys();
  bool _tutorialScheduled = false;
  bool _tutorialOpen = false;

  void _scheduleTutorial() {
    if (_tutorialScheduled) return;
    _tutorialScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showTutorial(onlyIfUnseen: true);
    });
  }

  Future<void> _showTutorial({bool onlyIfUnseen = false}) async {
    if (_tutorialOpen || !mounted) return;
    if (onlyIfUnseen) {
      final seen = await HomeTutorial.hasBeenSeen();
      if (seen || !mounted || _tutorialOpen) return;
    }
    _tutorialOpen = true;
    await HomeTutorial.show(context, _tutorialKeys);
    _tutorialOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: [
              CosmicExplore(
                tutorialKeys: _tutorialKeys,
                onReady: _scheduleTutorial,
                onShowTutorial: () => _showTutorial(),
              ),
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
              key: _tutorialKeys.navbar,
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
