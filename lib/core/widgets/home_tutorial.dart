import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeTutorial {
  static const _keyHero = _TutorialKey('hero');
  static const _keyMenu = _TutorialKey('menu');
  static const _keyPassport = _TutorialKey('passport');
  static const _keyNavbar = _TutorialKey('navbar');

  static const _steps = [
    {
      'key': _keyHero,
      'title': 'Hero Card',
      'description': 'Ini planet rekomendasi hari ini. Klik untuk melihat detail.',
    },
    {
      'key': _keyMenu,
      'title': 'Menu Utama',
      'description': 'Jelajahi tata surya, fase bulan, dan trivia di sini.',
    },
    {
      'key': _keyPassport,
      'title': 'Paspor Planet',
      'description': 'Setiap planet yang kamu kunjungi akan tercatat di sini. Kumpulkan semuanya!',
    },
    {
      'key': _keyNavbar,
      'title': 'Navigasi Bawah',
      'description': 'Gunakan navigasi di bawah untuk berpindah antar halaman.',
    },
  ];
}

class _TutorialKey {
  final String value;
  _TutorialKey(this.value);
  @override
  bool operator ==(Object other) =>
      identical(other, this) || other is _TutorialKey && value == other.value;
  @override
  int get hashCode => value.hashCode;
}

class HomeTutorialWidget extends StatefulWidget {
  final GlobalKey heroKey;
  final GlobalKey menuKey;
  final GlobalKey passportKey;
  final GlobalKey navbarKey;

  HomeTutorialWidget({
    required this.heroKey,
    required this.menuKey,
    required this.passportKey,
    required this.navbarKey,
  });

  @override
  State<HomeTutorialWidget> createState() => _HomeTutorialWidgetState();
}

class _HomeTutorialWidgetState extends State<HomeTutorialWidget> {
  @override
  void initState() {
    super.initState();
    _initTutorial();
  }

  Future<void> _initTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeen = prefs.getBool('hasSeenHomeTutorial') ?? false;

    if (hasSeen) return;

    // Delay sedikit untuk memastikan keys sudah ter-assign
    Future.delayed(const Duration(milliseconds: 500), () {
      // Gunakan ShowCaseWidget dari package showcaseview
      // Key harus sesuai dengan global key yang didefinisikan di HomePage
      ShowCaseWidget.of(context).startShowCase([
        _keyHero,
        _keyMenu,
        _keyPassport,
        _keyNavbar,
      ]);

      // Simpan status ke SharedPreferences
      prefs.setBool('hasSeenHomeTutorial', true);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Widget ini hanya sebagai placeholder
    // Tutorial akan dijalankan di initState
    return const SizedBox.shrink();
  }
}

// Widget wrapper yang akan menampilkan overlay tutorial
class ShowCaseTutorialOverlay extends StatelessWidget {
  final GlobalKey heroKey;
  final GlobalKey menuKey;
  final GlobalKey passportKey;
  final GlobalKey navbarKey;

  const ShowCaseTutorialOverlay({
    required this.heroKey,
    required this.menuKey,
    required this.passportKey,
    required this.navbarKey,
    Key? key,
  }) : super(key: key);

  @override
  State<ShowCaseTutorialOverlay> createState() => _ShowCaseTutorialOverlayState();
}

class _ShowCaseTutorialOverlayState extends State<ShowCaseTutorialOverlay> {
  @override
  void initState() {
    super.initState();
    // Inisialisasi tutorial setelah widget tree selesai build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Tampilkan tutorial jika belum pernah dilihat
      // (Akan dipanggil oleh ShowCaseWidget secara otomatis)
    });
  }

  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(
      // startShowCase: ['hero', 'menu', 'passport', 'navbar'],
      //   builder: (context, _) => _TutorialContent(
      //     heroKey: widget.heroKey,
      //     menuKey: widget.menuKey,
      //     passportKey: widget.passportKey,
      //     navbarKey: widget.navbarKey,
      //   ),
      // Atau cara sederhana:
      child: _TutorialContent(
        heroKey: widget.heroKey,
        menuKey: widget.menuKey,
        passportKey: widget.passportKey,
        navbarKey: widget.navbarKey,
      ),
    );
  }
}

class _TutorialContent extends StatelessWidget {
  final GlobalKey heroKey;
  final GlobalKey menuKey;
  final GlobalKey passportKey;
  final GlobalKey navbarKey;

  _TutorialContent({
    required this.heroKey,
    required this.menuKey,
    required this.passportKey,
    required this.navbarKey,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ShowCaseWidget(
        // startShowCase: const [],
        builder: (context, _) => _TutorialBody(
          heroKey: heroKey,
          menuKey: menuKey,
          passportKey: passportKey,
          navbarKey: navbarKey,
        ),
      ),
    );
  }
}

class _TutorialBody extends StatelessWidget {
  final GlobalKey heroKey;
  final GlobalKey menuKey;
  final GlobalKey passportKey;
  final GlobalKey navbarKey;

  _TutorialBody({
    required this.heroKey,
    required this.menuKey,
    required this.passportKey,
    required this.navbarKey,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Body kosong - tutorial akan ditangani oleh ShowCaseWidget
    );
  }
}