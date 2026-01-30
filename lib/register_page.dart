import 'package:flutter/material.dart';
import 'email_verification_page.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  int _step = 0;
  String _userType = 'passenger';
  final _formKey = GlobalKey<FormState>();

  // Step 1
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Step 2
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  DateTime? _dob;
  final _wilayaController = TextEditingController();
  String? _gender;

  // Step 3 - Passenger
  final _nationalIdController = TextEditingController();
  String? _identityDocPath;
  DateTime? _idExpiration;

  // Step 3 - Driver
  final _licenseNumberController = TextEditingController();
  String? _licenseDocPath;
  DateTime? _licenseExpiration;

  // Ajout pour gestion inscription
  bool _isRegistering = false;
  String? _registerError;

  // Ajout : gestion des erreurs de validation custom
  Map<String, String?> _customValidationErrors = {};

  void _nextStep() {
    if (_step < 2) {
      setState(() => _step++);
    }
  }

  void _prevStep() {
    if (_step > 0) {
      setState(() => _step--);
    }
  }

  bool _validateCurrentStep() {
    final errors = <String, String?>{};
    if (_step == 1) {
      // Step 2 : infos personnelles
      if (_firstNameController.text.trim().isEmpty) {
        errors['firstName'] = 'Required';
      }
      if (_lastNameController.text.trim().isEmpty) {
        errors['lastName'] = 'Required';
      }
      if (_phoneController.text.trim().isEmpty) {
        errors['phone'] = 'Required';
      }
      if (_dob == null) {
        errors['dob'] = 'Required';
      }
      if (_wilayaController.text.trim().isEmpty) {
        errors['wilaya'] = 'Required';
      }
      if (_gender == null) {
        errors['gender'] = 'Required';
      }
    } else if (_step == 2) {
      if (_userType == 'passenger') {
        if (_nationalIdController.text.trim().isEmpty) {
          errors['nationalId'] = 'Required';
        }
        if (_identityDocPath == null) {
          errors['identityDoc'] = 'Required';
        }
        if (_idExpiration == null) {
          errors['idExpiration'] = 'Required';
        }
      } else {
        if (_licenseNumberController.text.trim().isEmpty) {
          errors['licenseNumber'] = 'Required';
        }
        if (_licenseDocPath == null) {
          errors['licenseDoc'] = 'Required';
        }
        if (_licenseExpiration == null) {
          errors['licenseExpiration'] = 'Required';
        }
      }
    }
    setState(() {
      _customValidationErrors = errors;
    });
    return errors.isEmpty;
  }

  Future<bool> _registerUser() async {
    setState(() {
      _isRegistering = true;
      _registerError = null;
    });
    try {
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        // --- MOBILE : MultipartRequest (fichiers) ---
        var uri = Uri.parse('https://nerouhou2025.alwaysdata.net/flutter_api/api/add_user.php');
        var request = http.MultipartRequest('POST', uri);

        // Champs texte
        request.fields['email'] = _emailController.text.trim();
        request.fields['password'] = _passwordController.text;
        request.fields['user_type'] = _userType;
        request.fields['first_name'] = _firstNameController.text.trim();
        request.fields['last_name'] = _lastNameController.text.trim();
        request.fields['phone'] = _phoneController.text.trim();
        request.fields['dob'] = _dob?.toIso8601String() ?? '';
        request.fields['wilaya'] = _wilayaController.text.trim();
        request.fields['gender'] = _gender ?? '';

        if (_userType == 'passenger') {
          request.fields['national_id'] = _nationalIdController.text.trim();
          request.fields['id_expiration'] =
              _idExpiration?.toIso8601String() ?? '';
          if (_identityDocPath != null && _identityDocPath!.isNotEmpty) {
            request.files.add(
              await http.MultipartFile.fromPath(
                'identity_doc',
                _identityDocPath!,
              ),
            );
          }
        } else {
          request.fields['license_number'] =
              _licenseNumberController.text.trim();
          request.fields['license_expiration'] =
              _licenseExpiration?.toIso8601String() ?? '';
          if (_licenseDocPath != null && _licenseDocPath!.isNotEmpty) {
            request.files.add(
              await http.MultipartFile.fromPath(
                'license_doc',
                _licenseDocPath!,
              ),
            );
          }
        }

        var streamedResponse = await request.send();
        var response = await http.Response.fromStream(streamedResponse);
        debugPrint('Réponse brute backend: ${response.body}');
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return true;
        } else {
          setState(() {
            _registerError = data['message'] ?? 'Registration failed.';
          });
          return false;
        }
      } else {
        // --- WEB : JSON simple, pas de fichiers ---
        final response = await http.post(
          Uri.parse('https://nerouhou2025.alwaysdata.net/flutter_api/api/add_user.php'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'email': _emailController.text.trim(),
            'password': _passwordController.text,
            'user_type': _userType,
            'first_name': _firstNameController.text.trim(),
            'last_name': _lastNameController.text.trim(),
            'phone': _phoneController.text.trim(),
            'dob': _dob?.toIso8601String(),
            'wilaya': _wilayaController.text.trim(),
            'gender': _gender,
            if (_userType == 'passenger') ...{
              'national_id': _nationalIdController.text.trim(),
              'identity_doc': null,
              'id_expiration': _idExpiration?.toIso8601String(),
            } else ...{
              'license_number': _licenseNumberController.text.trim(),
              'license_doc': null,
              'license_expiration': _licenseExpiration?.toIso8601String(),
            },
          }),
        );
        debugPrint('Réponse brute backend: ${response.body}');
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          return true;
        } else {
          setState(() {
            _registerError =
                data['message'] ?? 'Inscription echouée, réessayez !';
          });
          return false;
        }
      }
    } catch (e) {
      debugPrint('Erreur d\'inscription');
      setState(() {
        _registerError = 'Inscription echouée, réessayez !';
      });
      return false;
    } finally {
      setState(() {
        _isRegistering = false;
      });
    }
  }

  Widget _step1() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Étape 1 – Authentification',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.green.shade700,
        ),
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _emailController,
        decoration: const InputDecoration(labelText: 'Adresse email'),
        keyboardType: TextInputType.emailAddress,
        validator:
            (v) =>
                v != null && v.contains('@')
                    ? null
                    : 'Entrez une adresse email valide',
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _passwordController,
        decoration: const InputDecoration(labelText: 'Mot de passe'),
        obscureText: true,
        validator:
            (v) =>
                (v != null && v.length >= 6) ? null : 'Au moins 6 caractères',
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _confirmPasswordController,
        decoration: const InputDecoration(
          labelText: 'Confirmer le mot de passe',
        ),
        obscureText: true,
        validator:
            (v) =>
                v == _passwordController.text
                    ? null
                    : 'Les mots de passe ne correspondent pas',
      ),
      const SizedBox(height: 16),
      const Text('Type d\'utilisateur:'),
      Row(
        children: [
          Radio<String>(
            value: 'passenger',
            groupValue: _userType,
            onChanged: (v) => setState(() => _userType = v!),
          ),
          const Text('Passager'),
          Radio<String>(
            value: 'driver',
            groupValue: _userType,
            onChanged: (v) => setState(() => _userType = v!),
          ),
          const Text('Conducteur'),
        ],
      ),
    ],
  );

  Widget _step2() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Étape 2 – Information personnelle',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.green,
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _firstNameController,
                  decoration: const InputDecoration(labelText: 'Prénom'),
                ),
                if (_customValidationErrors['firstName'] != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0, top: 2.0),
                    child: Text(
                      _customValidationErrors['firstName']!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _lastNameController,
                  decoration: const InputDecoration(labelText: 'Nom'),
                ),
                if (_customValidationErrors['lastName'] != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0, top: 2.0),
                    child: Text(
                      _customValidationErrors['lastName']!,
                      style: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _phoneController,
            decoration: const InputDecoration(labelText: 'Numéro de téléphone'),
            keyboardType: TextInputType.phone,
          ),
          if (_customValidationErrors['phone'] != null)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 2.0),
              child: Text(
                _customValidationErrors['phone']!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime(2000),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              );
              if (picked != null) {
                setState(() => _dob = picked);
              }
            },
            child: InputDecorator(
              decoration: const InputDecoration(labelText: 'Date de naissance'),
              child: Text(
                _dob == null
                    ? 'Sélectionner une date'
                    : _dob!.toLocal().toString().split(' ')[0],
              ),
            ),
          ),
          if (_customValidationErrors['dob'] != null)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 2.0),
              child: Text(
                _customValidationErrors['dob']!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _wilayaController,
            decoration: const InputDecoration(labelText: 'Adresse'),
          ),
          if (_customValidationErrors['wilaya'] != null)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 2.0),
              child: Text(
                _customValidationErrors['wilaya']!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            value: _gender,
            items: const [
              DropdownMenuItem(value: 'male', child: Text('Masculin')),
              DropdownMenuItem(value: 'female', child: Text('Feminin')),
            ],
            onChanged: (v) => setState(() => _gender = v),
            decoration: const InputDecoration(labelText: 'Genre'),
          ),
          if (_customValidationErrors['gender'] != null)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 2.0),
              child: Text(
                _customValidationErrors['gender']!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
    ],
  );

  Widget _step3Passenger() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Étape 3 – Identité (Passager)',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.green,
        ),
      ),
      const SizedBox(height: 16),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _nationalIdController,
            decoration: const InputDecoration(labelText: 'Numéro d\'identité'),
          ),
          if (_customValidationErrors['nationalId'] != null)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 2.0),
              child: Text(
                _customValidationErrors['nationalId']!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElevatedButton.icon(
            icon: const Icon(Icons.upload_file),
            label: Text(
              _identityDocPath == null
                  ? 'Télécharger le document d\'identité'
                  : 'Document téléchargé',
            ),
            onPressed: () async {
              FilePickerResult? result = await FilePicker.platform.pickFiles(
                type: FileType.any,
              );
              if (result != null && result.files.single.path != null) {
                setState(() {
                  _identityDocPath = result.files.single.path;
                });
              }
            },
          ),
          if (_customValidationErrors['identityDoc'] != null)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 2.0),
              child: Text(
                _customValidationErrors['identityDoc']!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now().subtract(
                  const Duration(days: 365 * 10),
                ),
                lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
              );
              if (picked != null) {
                setState(() => _idExpiration = picked);
              }
            },
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Date d\'expiration de l\'identité',
              ),
              child: Text(
                _idExpiration == null
                    ? 'Sélectionner une date'
                    : _idExpiration!.toLocal().toString().split(' ')[0],
              ),
            ),
          ),
          if (_customValidationErrors['idExpiration'] != null)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 2.0),
              child: Text(
                _customValidationErrors['idExpiration']!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
    ],
  );

  Widget _step3Driver() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Étape 3 – Permis (Conducteur)',
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.green,
        ),
      ),
      const SizedBox(height: 16),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _licenseNumberController,
            decoration: const InputDecoration(labelText: 'Numéro de permis'),
          ),
          if (_customValidationErrors['licenseNumber'] != null)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 2.0),
              child: Text(
                _customValidationErrors['licenseNumber']!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ElevatedButton.icon(
            icon: const Icon(Icons.upload_file),
            label: Text(
              _licenseDocPath == null
                  ? 'Télécharger le document'
                  : 'Document téléchargé',
            ),
            onPressed: () async {
              FilePickerResult? result = await FilePicker.platform.pickFiles(
                type: FileType.any,
              );
              if (result != null && result.files.single.path != null) {
                setState(() {
                  _licenseDocPath = result.files.single.path;
                });
              }
            },
          ),
          if (_customValidationErrors['licenseDoc'] != null)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 2.0),
              child: Text(
                _customValidationErrors['licenseDoc']!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
      const SizedBox(height: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now().subtract(
                  const Duration(days: 365 * 10),
                ),
                lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
              );
              if (picked != null) {
                setState(() => _licenseExpiration = picked);
              }
            },
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'License Expiration Date',
              ),
              child: Text(
                _licenseExpiration == null
                    ? 'Select date'
                    : _licenseExpiration!.toLocal().toString().split(' ')[0],
              ),
            ),
          ),
          if (_customValidationErrors['licenseExpiration'] != null)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, top: 2.0),
              child: Text(
                _customValidationErrors['licenseExpiration']!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ),
        ],
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isSmall = width < 500;
    final cardPadding = isSmall ? 12.0 : 32.0;
    final cardRadius = isSmall ? 18.0 : 28.0;
    final buttonHeight = isSmall ? 44.0 : 50.0;
    final buttonFont = isSmall ? 15.0 : 17.0;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Inscription'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(isSmall ? 8 : 32),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(cardRadius),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: cardPadding,
                  vertical: cardPadding,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder:
                      (child, anim) => SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.2, 0.1),
                          end: Offset.zero,
                        ).animate(anim),
                        child: FadeTransition(opacity: anim, child: child),
                      ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      key: ValueKey(_step.toString() + _userType),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_step == 0) _step1(),
                        if (_step == 1) _step2(),
                        if (_step == 2)
                          _userType == 'passenger'
                              ? _step3Passenger()
                              : _step3Driver(),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (_step > 0)
                              SizedBox(
                                width: isSmall ? 110 : 140,
                                height: buttonHeight,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    textStyle: TextStyle(
                                      fontSize: buttonFont,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    elevation: 3,
                                  ),
                                  onPressed: _prevStep,
                                  child: const Text('Retour'),
                                ),
                              ),
                            SizedBox(
                              width: isSmall ? 120 : 180,
                              height: buttonHeight,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  textStyle: TextStyle(
                                    fontSize: buttonFont,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  elevation: 3,
                                ),
                                onPressed:
                                    _isRegistering
                                        ? null
                                        : () async {
                                          final formValid =
                                              _formKey.currentState!.validate();
                                          final customValid =
                                              _validateCurrentStep();
                                          if (formValid && customValid) {
                                            if (_step < 2) {
                                              _nextStep();
                                            } else {
                                              final BuildContext contextLocal =
                                                  context;
                                              final verified = await Navigator.push(
                                                contextLocal,
                                                MaterialPageRoute(
                                                  builder:
                                                      (_) =>
                                                          EmailVerificationPage(
                                                            email:
                                                                _emailController
                                                                    .text,
                                                          ),
                                                ),
                                              );
                                              if (verified == true) {
                                                if (!mounted) return;
                                                if (await _registerUser()) {
                                                  if (!mounted) return;
                                                  Navigator.of(
                                                    contextLocal,
                                                  ).pop();
                                                  ScaffoldMessenger.of(
                                                    contextLocal,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Inscription réussie ! Connectez-vous.',
                                                      ),
                                                    ),
                                                  );
                                                }
                                              }
                                            }
                                          }
                                        },
                                child:
                                    _isRegistering
                                        ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                        : Text(
                                          _step < 2 ? 'Suivant' : 'S’inscrire',
                                        ),
                              ),
                            ),
                          ],
                        ),
                        if (_registerError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12.0),
                            child: Text(
                              _registerError!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 15,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
