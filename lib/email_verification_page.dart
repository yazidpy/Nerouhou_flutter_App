import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class EmailVerificationPage extends StatefulWidget {
  final String email;
  final bool isPasswordReset;
  const EmailVerificationPage({
    super.key,
    required this.email,
    this.isPasswordReset = false,
  });

  @override
  State<EmailVerificationPage> createState() => _EmailVerificationPageState();
}

class _EmailVerificationPageState extends State<EmailVerificationPage> {
  final _codeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isVerifying = false;
  bool _isSending = true;
  bool _isResending = false;
  bool _isResetting = false;
  bool _showPasswordReset = false;
  String? _error;
  String? _resetError;
  String? _resetSuccess;

  @override
  void initState() {
    super.initState();
    if (!widget.isPasswordReset) {
      _sendVerificationCode();
    }
  }

  Future<void> _resetPassword() async {
    setState(() {
      _isResetting = true;
      _resetError = null;
      _resetSuccess = null;
    });
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();
    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      setState(() {
        _resetError = 'Veuillez remplir les deux champs.';
        _isResetting = false;
      });
      return;
    }
    if (newPassword != confirmPassword) {
      setState(() {
        _resetError = 'Les mots de passe ne correspondent pas.';
        _isResetting = false;
      });
      return;
    }
    try {
      final response = await http.post(
        Uri.parse('https://nerouhou2025.alwaysdata.net/flutter_api/api/reset_password.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': widget.email, 'new_password': newPassword}),
      );
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        setState(() {
          _resetSuccess = 'Mot de passe réinitialisé avec succès.';
        });
      } else {
        setState(() {
          _resetError =
              data['message'] ?? 'Erreur lors de la réinitialisation.';
        });
      }
    } catch (e) {
      setState(() {
        _resetError = 'Erreur lors de la réinitialisation.';
      });
    } finally {
      setState(() {
        _isResetting = false;
      });
    }
  }

  Future<void> _sendVerificationCode() async {
    setState(() {
      _isSending = true;
      _error = null;
    });
    try {
      final response = await http.post(
        Uri.parse(
          'https://nerouhou2025.alwaysdata.net/flutter_api/api/send_verification_code.php',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': widget.email}),
      );
      final data = jsonDecode(response.body);
      if (data['success'] != true) {
        setState(() {
          _error = data['message'] ?? 'Code non envoyé';
           print(data['message']);
        });
      } else {
       
        if (data['code'] != null) {
          setState(() {
          });
        }
      }
    } catch (e) {
      setState(() {
        _error = 'Code non envoyé';
        print(e);
      });
    } finally {
      setState(() {
        _isSending = false;
      });
    }
  }

  Future<void> _verifyCode() async {
    setState(() {
      _isVerifying = true;
      _error = null;
    });

    try {
      final response = await http.post(
        Uri.parse('https://nerouhou2025.alwaysdata.net/flutter_api/api/verify_code.php'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': widget.email, 'code': _codeController.text}),
      );
      final data = jsonDecode(response.body);
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        if (data['success'] == true) {
          if (widget.isPasswordReset) {
            setState(() {
              _showPasswordReset = true;
            });
          } else {
            Navigator.of(context).pop(true);
          }
        } else {
          _error = data['message'] ?? 'Code invalide, réessayez !';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isVerifying = false;
        _error = 'Vérification echouée, réessayez !';
      });
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          widget.isPasswordReset
              ? "Vérification et réinitialisation"
              : "Vérifier l'email",
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
        elevation: 0,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isSmall = width < 400;
          final double cardWidth = isSmall ? width * 0.98 : 400;
          final double cardPadding = isSmall ? 12 : 24;
          final double borderRadius = isSmall ? 16 : 24;
          final double fontSize = isSmall ? 14 : 16;
          return Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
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
              child: Card(
                elevation: 8,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(borderRadius),
                ),
                child: Container(
                  width: cardWidth,
                  padding: EdgeInsets.all(cardPadding),
                  child:
                      !_showPasswordReset
                          ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                widget.isPasswordReset
                                    ? "Un code de vérification a été envoyé à ${widget.email}. Entrez-le pour réinitialiser votre mot de passe."
                                    : "Un code de vérification a été envoyé à ${widget.email}.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: fontSize,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 24),
                              TextField(
                                controller: _codeController,
                                decoration: const InputDecoration(
                                  labelText: 'Code de vérification',
                                  border: OutlineInputBorder(),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                              if (_error != null) ...[
                                const SizedBox(height: 12),
                                Text(
                                  _error!,
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ],
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        foregroundColor: Colors.white,
                                        padding: EdgeInsets.symmetric(
                                          vertical: isSmall ? 12 : 16,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            borderRadius,
                                          ),
                                        ),
                                        elevation: 4,
                                      ),
                                      onPressed:
                                          _isVerifying ? null : _verifyCode,
                                      child:
                                          _isVerifying
                                              ? const SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      color: Colors.white,
                                                    ),
                                              )
                                              : const Text(
                                                'Vérifier',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              TextButton(
                                onPressed:
                                    _isResending
                                        ? null
                                        : () async {
                                          setState(() {
                                            _isResending = true;
                                          });
                                          await _sendVerificationCode();
                                          setState(() {
                                            _isResending = false;
                                          });
                                        },
                                child:
                                    _isResending
                                        ? Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: const [
                                            SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            ),
                                            SizedBox(width: 8),
                                            Text(
                                              "Envoi en cours...",
                                              style: TextStyle(
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        )
                                        : const Text(
                                          "Code non reçu ? Renvoyer un autre code",
                                        ),
                              ),
                            ],
                          )
                          : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Entrez le nouveau mot de passe',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: fontSize + 2,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _newPasswordController,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'Nouveau mot de passe',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: _confirmPasswordController,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'Confirmer le mot de passe',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (_resetError != null)
                                Text(
                                  _resetError!,
                                  style: const TextStyle(color: Colors.red),
                                ),
                              if (_resetSuccess != null)
                                Text(
                                  _resetSuccess!,
                                  style: const TextStyle(color: Colors.green),
                                ),
                              const SizedBox(height: 20),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(
                                      vertical: isSmall ? 12 : 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        borderRadius,
                                      ),
                                    ),
                                    elevation: 4,
                                  ),
                                  onPressed:
                                      _isResetting ? null : _resetPassword,
                                  child:
                                      _isResetting
                                          ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                          : const Text(
                                            'Réinitialiser',
                                            style: TextStyle(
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
          ); // Fin Center
        },
      ),
    );
  }
}
