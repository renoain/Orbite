import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:orbite/core/theme/app_theme.dart';

class TutorialPage extends StatefulWidget {
  const TutorialPage({super.key});

  @override
  State<TutorialPage> createState() => _TutorialPageState();
}

class _TutorialPageState extends State<TutorialPage> {
  int _currentStep = 0;

  final List _steps = const [
    {
      'title': 'Selamat Datang di Orbite!',
      'description': 'Aplikasi ini menyajikan visualisasi tata surya 3D interaktif serta informasi lengkap setiap planet. Anda bisa menjelajah planet, melihat interior, dan bermain kuis.',
    },
    {
      'title': 'Daftar Planet',
      'description': 'Di sini Anda bisa melihat daftar planet lengkap dengan deskripsi, ukuran, dan informasi interior. Klik planet untuk detail lanjut.',
    },
    {
      'title': 'Navigasi',
      'description': 'Gunakan navbar di bagian bawah untuk berpindah antar fitur: Jelajahi, Daftar Planet, Kuis, dan Setelan.',
    },
    {
      'title': 'Bantuan',
      'description': 'Klik ikon "?" kapan saja di aplikasi untuk membuka panduan ini kembali dan menjelaskan fitur-fitur.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: _buildTutorialStep());
  }

  Widget _buildTutorialStep() {
    if (_currentStep >= _steps.length) {
      // Tutorial selesai, simpan status dan pindah ke home
      _saveTutorialStatus(true);
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
      });
      return const Scaffold(
        body: Center(
          child: Text(
            'Tutorial Selesai',
            style: TextStyle(color: AppColors.secondary, fontSize: 24),
          ),
        ),
      );
    }

    final step = _steps[_currentStep];

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Judul step
            Text(
              step['title'] as String,
              style: const TextStyle(
                color: AppColors.secondary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            // Deskripsi
            Text(
              step['description'] as String,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            // Indikator step
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_steps.length, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentStep == index
                        ? AppColors.secondary
                        : Colors.white24,
                    shape: BoxShape.circle,
                  ),
                );
              }),
            ),
            const SizedBox(height: 32),
            // Tombol navigasi
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_currentStep > 0)
                  TextButton(
                    onPressed: () {
                      setState(() => _currentStep--);
                    },
                    child: const Text('Sebelumnya'),
                  ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () {
                    if (_currentStep < _steps.length - 1) {
                      setState(() => _currentStep++);
                    } else {
                      _saveTutorialStatus(true);
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/home',
                        (route) => false,
                      );
                    }
                  },
                  child: Text(
                    _currentStep < _steps.length - 1 ? 'Lanjut' : 'Selesai',
                  ),
                ),
                const SizedBox(width: 16),
                if (_currentStep > 0)
                  TextButton(
                    onPressed: () {
                      // Skip tutorial
                      _saveTutorialStatus(true);
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        '/home',
                        (route) => false,
                      );
                    },
                    child: const Text('Lewati'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveTutorialStatus(bool hasSeen) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasSeenTutorial', hasSeen);
    await prefs.setBool('hasSeenOnboarding', true);
  }
}
