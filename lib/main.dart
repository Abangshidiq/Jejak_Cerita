import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// FIREBASE
import 'firebase_options.dart';

// LOCALIZATION
import 'package:jejak_cerita/l10n/app_localizations.dart';

// PAGES
import 'package:jejak_cerita/pages/login.dart';
import 'package:jejak_cerita/pages/signup.dart';
import 'package:jejak_cerita/pages/home.dart';
import 'package:jejak_cerita/pages/album.dart';
import 'package:jejak_cerita/pages/story.dart';
import 'package:jejak_cerita/pages/profile.dart';
import 'package:jejak_cerita/pages/destinasi.dart';

// BOTTOM BAR
import 'package:jejak_cerita/widgets/bottom_bar.dart';

void main() async {

  WidgetsFlutterBinding
      .ensureInitialized();

  await Firebase.initializeApp(
    options:
        DefaultFirebaseOptions
            .currentPlatform,
  );

  runApp(
    const MainApp(),
  );
}

class MainApp
    extends StatefulWidget {

  const MainApp({
    super.key,
  });

  @override
  State<MainApp> createState() =>
      _MainAppState();
}

class _MainAppState
    extends State<MainApp> {

  // =========================
  // DEFAULT LANGUAGE
  // =========================
  Locale _locale =
      const Locale('en');

  // =========================
  // CHANGE LANGUAGE
  // =========================
  void changeLanguage(
    Locale locale,
  ) {

    setState(() {

      _locale = locale;
    });
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    return MaterialApp(

      debugShowCheckedModeBanner:
          false,

      // =========================
      // LOCALIZATION
      // =========================
      locale: _locale,

      localizationsDelegates: const [

        AppLocalizations.delegate,

        GlobalMaterialLocalizations
            .delegate,

        GlobalWidgetsLocalizations
            .delegate,

        GlobalCupertinoLocalizations
            .delegate,
      ],

      supportedLocales: const [

        Locale('id'),

        Locale('en'),

        Locale('ar'),
      ],

      // =========================
      // ROUTES
      // =========================
      routes: {

        '/login':
            (context) =>
                const LoginPage(),

        '/signup':
            (context) =>
                const RegisterPage(),
      },

      // =========================
      // AUTO LOGIN CHECK
      // =========================
      home: StreamBuilder<User?>(
        stream:
            FirebaseAuth
                .instance
                .authStateChanges(),

        builder:
            (
          context,
          snapshot,
        ) {

          // LOADING
          if (snapshot.connectionState ==
              ConnectionState.waiting) {

            return const Scaffold(
              body: Center(
                child:
                    CircularProgressIndicator(),
              ),
            );
          }

          // SUDAH LOGIN
          if (snapshot.hasData) {

            return MainNavigationPage(
              onChangeLanguage:
                  changeLanguage,
            );
          }

          // BELUM LOGIN
          return const LoginPage();
        },
      ),
    );
  }
}

// =====================================
// MAIN NAVIGATION PAGE
// =====================================
class MainNavigationPage
    extends StatefulWidget {

  final Function(Locale)
      onChangeLanguage;

  const MainNavigationPage({
    super.key,
    required this.onChangeLanguage,
  });

  @override
  State<MainNavigationPage>
      createState() =>
          _MainNavigationPageState();
}

class _MainNavigationPageState
    extends State<MainNavigationPage> {

  // =========================
  // CURRENT INDEX
  // =========================
  int currentIndex = 0;

  // =========================
  // PAGE CONTROLLER
  // =========================
  late final PageController
      pageController;

  // =========================
  // LIST HALAMAN
  // =========================
  late final List<Widget> pages;

  @override
  void initState() {

    super.initState();

    // PAGE CONTROLLER
    pageController =
        PageController();

    // PAGES
    pages = [

      // HOME
      const HomePageJejakCerita(),

      // ALBUM
      const AlbumPage(),

      // CERITA
      const CeritaPage(),

      // DESTINASI
      const DestinasiPage(),

      // PROFILE
      ProfilePageJejakCerita(
        onChangeLanguage:
            widget.onChangeLanguage,
      ),
    ];
  }

  @override
  void dispose() {

    pageController.dispose();

    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    return Scaffold(

      // =========================
      // PAGE VIEW
      // =========================
      body: PageView(

        controller:
            pageController,

        physics:
            const BouncingScrollPhysics(),

        onPageChanged:
            (index) {

          setState(() {

            currentIndex =
                index;
          });
        },

        children:
            pages,
      ),

      // =========================
      // BOTTOM BAR
      // =========================
      bottomNavigationBar:
          SafeArea(
        top: false,

        child:
            CustomBottomNavBar(

          currentIndex:
              currentIndex,

          onTap: (index) {

            // VALIDASI INDEX
            if (index < 0 ||
                index >=
                    pages.length) {

              return;
            }

            setState(() {

              currentIndex =
                  index;
            });

            // PINDAH HALAMAN
            pageController.animateToPage(

              index,

              duration:
                  const Duration(
                milliseconds: 300,
              ),

              curve:
                  Curves.easeInOut,
            );
          },
        ),
      ),
    );
  }
}