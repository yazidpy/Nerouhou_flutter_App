import 'package:flutter/material.dart';
import 'register_page.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'passenger_home.dart';
import 'driver_home.dart';
import 'forgot_password_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool _isLoading = false;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;
  String? _loginError;

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isLoading = true;
      _loginError = null;
    });
    try {
      final response = await http.post(
        Uri.parse('https://nerouhou2025.alwaysdata.net/flutter_api/api/login.php'),
        body: {
          'email': _emailController.text.trim(),
          'password': _passwordController.text,
        },
      );
      if (response.body.isEmpty) {
        setState(() {
          _isLoading = false;
          _loginError =
              "Réponse vide du serveur. Veuillez réessayer plus tard.";
        });
        return;
      }
      final data = jsonDecode(response.body);

      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      if (data['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        prefs.setInt('user_id', data['user']?['Id'] ?? 0);
        String userType = data['user']?['Type_usr'] ?? '';
        if (userType == 'passenger') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const PassengerHome()),
          );
        } else if (userType == 'driver') {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const DriverHome()),
          );
        } else {
          setState(() {
            _loginError = 'Type d\'utilisateur inconnu.';
          });
        }
      } else {
        setState(() {
          _loginError = data['message'] ?? 'Connexion echouée, réessayez !';
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _loginError = 'Erreur de connexion. Vérifiez votre réseau ou l\'API.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isSmall = width < 400;
          final isTablet = width > 700;
          final double formWidth =
              isTablet
                  ? 420
                  : isSmall
                  ? width * 0.98
                  : 370;
          final double padding =
              isTablet
                  ? 40
                  : isSmall
                  ? 10
                  : 24;
          final double borderRadius =
              isTablet
                  ? 38
                  : isSmall
                  ? 18
                  : 28;
          final double titleSize =
              isTablet
                  ? 40
                  : isSmall
                  ? 22
                  : 32;
          final double subtitleSize =
              isTablet
                  ? 22
                  : isSmall
                  ? 12
                  : 16;
          final double buttonFontSize =
              isTablet
                  ? 24
                  : isSmall
                  ? 15
                  : 20;
          return Stack(
            fit: StackFit.expand,
            children: [
              // Responsive background image
              Positioned.fill(
                child: Image.asset(
                  'assets/login.jpg',
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
              // Dark overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withOpacity(0.55),
                        Colors.black.withOpacity(0.35),
                        Colors.black.withOpacity(0.55),
                      ],
                    ),
                  ),
                ),
              ),
              // Animated login form
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 750),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Opacity(
                      opacity: value,
                      child: Transform.translate(
                        offset: Offset(0, 40 * (1 - value)),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    width: formWidth,
                    margin: EdgeInsets.symmetric(horizontal: isSmall ? 6 : 20),
                    padding: EdgeInsets.all(padding),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.72),
                      borderRadius: BorderRadius.circular(borderRadius),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.22),
                          blurRadius: 26,
                          spreadRadius: 3,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Connexion',
                            style: TextStyle(
                              fontSize: titleSize,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "Vous avez déjà un compte ? Connectez-vous",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: subtitleSize,
                            ),
                          ),
                          Text(
                            'et commencez à reserver des trajets',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: subtitleSize,
                            ),
                          ),
                          const SizedBox(height: 24),
                          TextFormField(
                            controller: _emailController,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white10,
                              hintText: 'Adresse e-mail',
                              hintStyle: const TextStyle(color: Colors.white54),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                            ),
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Adresse e-mail requise';
                              }
                              if (!value.contains('@')) {
                                return 'Adresse e-mail invalide';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: Colors.white10,
                              hintText: 'Mot de passe',
                              hintStyle: const TextStyle(color: Colors.white54),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility,
                                  color: Colors.white54,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Mot de passe requis';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          if (_loginError != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Text(
                                _loginError!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) =>
                                              const ForgotPasswordPage(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Mot de passe oublié ?',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) => const RegisterPage(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  'Créer un compte',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          RichText(
                            text: TextSpan(
                              text:
                                  'En sélectionnant Accepter & Continuer ci-dessous, j’accepte les ',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                              children: [
                                TextSpan(
                                  text:
                                      'Conditions d’utilisation et la Politique de confidentialité',
                                  style: TextStyle(
                                    color: Colors.green.shade300,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child:
                                _isLoading
                                    ? const Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.green,
                                      ),
                                    )
                                    : ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 16,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                      onPressed:
                                          _isLoading ? null : _handleLogin,
                                      child: Text(
                                        'Accepter et continuer',
                                        style: TextStyle(
                                          fontSize: buttonFontSize,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ); // Fin Stack
        },
      ),
    );
  }
}
