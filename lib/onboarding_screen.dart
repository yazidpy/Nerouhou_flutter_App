import 'package:flutter/material.dart';
import 'login_page.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color green = Colors.green;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final isSmall = width < 400;
            final isTablet = width > 600;
            final double titleSize =
                isTablet
                    ? 48
                    : isSmall
                    ? 30
                    : 36;
            final double descSize =
                isTablet
                    ? 24
                    : isSmall
                    ? 16
                    : 20;
            final double iconSize =
                isTablet
                    ? 120
                    : isSmall
                    ? 80
                    : 100;
            final double buttonFontSize =
                isTablet
                    ? 24
                    : isSmall
                    ? 16
                    : 20;
            final double paddingH =
                isTablet
                    ? 80
                    : isSmall
                    ? 20
                    : 30;
            return SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: paddingH,
                  vertical: 28,
                ),
                child: SizedBox(
                  height: constraints.maxHeight - 36,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Spacer(flex: 2),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person, size: iconSize, color: green),
                          SizedBox(
                            width:
                                isTablet
                                    ? 20
                                    : isSmall
                                    ? 10
                                    : 16,
                          ),
                          Icon(
                            Icons.directions_car,
                            size: iconSize,
                            color: green,
                          ),
                        ],
                      ),
                      SizedBox(
                        height:
                            isTablet
                                ? 60
                                : isSmall
                                ? 30
                                : 40,
                      ),
                      Text(
                        'Bienvenue !',
                        style: TextStyle(
                          fontSize: titleSize,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(
                        height:
                            isTablet
                                ? 40
                                : isSmall
                                ? 20
                                : 28,
                      ),
                      Text(
                        'Découvrez la 1ère application de partage de trajets en Algérie !',
                        style: TextStyle(
                          fontSize: descSize,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(
                        height:
                            isTablet
                                ? 20
                                : isSmall
                                ? 10
                                : 16,
                      ),
                      Text(
                        'Partagez vos trajets, discutez avec d’autres utilisateurs et profitez d’une expérience conviviale et sécurisée.',
                        style: TextStyle(
                          fontSize: descSize,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(
                        height:
                            isTablet
                                ? 60
                                : isSmall
                                ? 30
                                : 40,
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.8, end: 1),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOutBack,
                        builder: (context, scale, child) {
                          return Transform.scale(scale: scale, child: child);
                        },
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                isTablet
                                    ? 32
                                    : isSmall
                                    ? 14
                                    : 22,
                              ),
                            ),
                            elevation: 10,
                            padding: EdgeInsets.symmetric(
                              horizontal:
                                  isTablet
                                      ? 60
                                      : isSmall
                                      ? 20
                                      : 32,
                              vertical:
                                  isTablet
                                      ? 18
                                      : isSmall
                                      ? 10
                                      : 14,
                            ),
                          ),
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (context) => const LoginPage(),
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.arrow_forward,
                            color: Colors.white,
                            size: buttonFontSize + 4,
                          ),
                          label: Text(
                            'Commencer',
                            style: TextStyle(
                              fontSize: buttonFontSize,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ),
                      ),
                      const Spacer(flex: 3),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
