import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'login_page.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'api_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? _userProfile;
  bool _isLoading = true;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('user_id');
    if (userId != null) {
      try {
        final user = await ApiService.fetchUserProfile(userId);
        setState(() {
          _userProfile = user;
          _isLoading = false;
        });
      } catch (e) {
        setState(() {
          _errorMsg =
              "Erreur lors de la récupération des informations du profil";
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _errorMsg = "Utilisateur non connecté.";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Mon profil', style: TextStyle(color: Colors.green)),
        backgroundColor: Colors.white,
      ),

      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMsg != null
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _errorMsg!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 16),
                    if (_errorMsg ==
                        'Réponse vide du serveur lors de la récupération du profil')
                      ElevatedButton.icon(
                        onPressed: () {
                          setState(() {
                            _isLoading = true;
                            _errorMsg = null;
                          });
                          _loadProfile();
                        },
                        icon: const Icon(Icons.refresh),
                        label: const Text('Réessayer'),
                      ),
                  ],
                ),
              )
              : Stack(
                children: [
                  _buildProfileContent(),
                  Positioned(
                    bottom: 24,
                    right: 24,
                    child: FloatingActionButton.extended(
                      heroTag: 'edit_profile',
                      icon: const Icon(Icons.edit, color: Colors.white),
                      label: const Text(
                        'Modifier',
                        style: TextStyle(color: Colors.white),
                      ),
                      backgroundColor: Colors.green,
                      onPressed: () {
                        _showEditProfileDialog(context);
                      },
                    ),
                  ),
                ],
              ),
    );
  }

  void _showEditProfileDialog(BuildContext context) {
    final user = _userProfile!;
    final formKey = GlobalKey<FormState>();
    final TextEditingController nomController = TextEditingController(
      text: (user['Nom'] ?? '').toString(),
    );
    final TextEditingController prenomController = TextEditingController(
      text: (user['Prenom'] ?? '').toString(),
    );
    final TextEditingController emailController = TextEditingController(
      text: (user['Email'] ?? '').toString(),
    );
    final TextEditingController telController = TextEditingController(
      text: (user['Téléphone'] ?? '').toString(),
    );
    final TextEditingController dobController = TextEditingController(
      text: (user['Date_naissance'] ?? '').toString(),
    );
    final TextEditingController wilayaController = TextEditingController(
      text: (user['Wilaya'] ?? '').toString(),
    );
    final TextEditingController genreController = TextEditingController(
      text: (user['Genre'] ?? '').toString(),
    );
    final isPassenger = user['Type_usr'] == 'passenger';
    final isDriver = user['Type_usr'] == 'driver';
    final TextEditingController numeroIdController = TextEditingController(
      text: (user['Carte'] ?? '').toString(),
    );
    final TextEditingController expirationController = TextEditingController(
      text: (user['Date_exp'] ?? '').toString(),
    );
    String? selectedFileName = '';
    String? selectedFilePath;
    bool isLoading = false;
    String? errorMsg;
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Modifier le profil',
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (context, anim1, anim2) {
        return const SizedBox.shrink();
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: anim1.value,
          child: Opacity(
            opacity: anim1.value,
            child: StatefulBuilder(
              builder: (context, setStateDialog) {
                return AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  backgroundColor: Colors.white,
                  title: Row(
                    children: const [
                      Icon(Icons.edit, color: Colors.green, size: 26),
                      SizedBox(width: 8),
                      Text(
                        'Modifier le profil',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  content: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _animatedField(
                            icon: Icons.badge,
                            label: 'Nom',
                            controller: nomController,
                            animDelay: 0,
                          ),
                          _animatedField(
                            icon: Icons.badge_outlined,
                            label: 'Prénom',
                            controller: prenomController,
                            animDelay: 50,
                          ),
                          _animatedField(
                            icon: Icons.email,
                            label: 'Email',
                            controller: emailController,
                            animDelay: 100,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          _animatedField(
                            icon: Icons.phone,
                            label: 'Téléphone',
                            controller: telController,
                            animDelay: 150,
                            keyboardType: TextInputType.phone,
                          ),
                          _animatedField(
                            icon: Icons.cake,
                            label: 'Date de naissance',
                            controller: dobController,
                            animDelay: 200,
                          ),
                          _animatedField(
                            icon: Icons.location_city,
                            label: 'Wilaya',
                            controller: wilayaController,
                            animDelay: 250,
                          ),
                          _animatedField(
                            icon: Icons.wc,
                            label: 'Genre',
                            controller: genreController,
                            animDelay: 300,
                          ),
                          if (isPassenger) ...[
                            _animatedField(
                              icon: Icons.credit_card,
                              label: 'N° de carte d\'identité',
                              controller: numeroIdController,
                              animDelay: 350,
                            ),
                            _animatedField(
                              icon: Icons.date_range,
                              label: 'Date expiration',
                              controller: expirationController,
                              animDelay: 400,
                            ),
                          ] else if (isDriver) ...[
                            _animatedField(
                              icon: Icons.card_membership,
                              label: 'N° de permis',
                              controller: numeroIdController,
                              animDelay: 350,
                            ),
                            _animatedField(
                              icon: Icons.date_range,
                              label: 'Date expiration',
                              controller: expirationController,
                              animDelay: 400,
                            ),
                          ],
                          // Sélecteur de fichier pièce jointe
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Icon(Icons.attach_file, color: Colors.green),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    (selectedFileName ?? '').isNotEmpty
                                        ? selectedFileName!
                                        : 'Aucun fichier sélectionné',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed:
                                      isLoading
                                          ? null
                                          : () async {
                                            FilePickerResult? result =
                                                await FilePicker.platform
                                                    .pickFiles();
                                            if (result != null &&
                                                result.files.single.path !=
                                                    null) {
                                              selectedFilePath =
                                                  result.files.single.path;
                                              selectedFileName =
                                                  result.files.single.name;
                                              // Rafraîchir le dialog
                                              (context as Element)
                                                  .markNeedsBuild();
                                            }
                                          },
                                  child: const Text(
                                    'Choisir',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (errorMsg != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                errorMsg!,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Annuler'),
                    ),
                    ElevatedButton.icon(
                      icon:
                          isLoading
                              ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                              : const Icon(
                                Icons.check_circle,
                                color: Colors.white,
                              ),
                      label: Text(
                        isLoading ? 'Enregistrement...' : 'Valider',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed:
                          isLoading
                              ? null
                              : () async {
                                if (!formKey.currentState!.validate()) return;
                                setStateDialog(() => isLoading = true);
                                final prefs =
                                    await SharedPreferences.getInstance();
                                final userId = prefs.getInt('user_id');
                                final Map<String, dynamic> updatedData = {
                                  'user_id': userId,
                                  'last_name': nomController.text.trim(),
                                  'first_name': prenomController.text.trim(),
                                  'email': emailController.text.trim(),
                                  'phone': telController.text.trim(),
                                  'dob': dobController.text.trim(),
                                  'wilaya': wilayaController.text.trim(),
                                  'gender': genreController.text.trim(),
                                  if (isPassenger) ...{
                                    'national_id':
                                        numeroIdController.text.trim(),
                                    'id_expiration':
                                        expirationController.text.trim(),
                                  },
                                  if (isDriver) ...{
                                    'license_number':
                                        numeroIdController.text.trim(),
                                    'license_expiration':
                                        expirationController.text.trim(),
                                  },
                                };
                                try {
                                  final response =
                                      await ApiService.updateUserProfile(
                                        updatedData,
                                        identityDocPath:
                                            isPassenger
                                                ? selectedFilePath
                                                : null,
                                        licenseDocPath:
                                            isDriver ? selectedFilePath : null,
                                      );
                                  if (response['success'] == true) {
                                    if (mounted) {
                                      Navigator.of(context).pop();
                                      setState(() => _isLoading = true);
                                      _loadProfile();
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Profil mis à jour avec succès!',
                                          ),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                    }
                                  } else {
                                    setStateDialog(() {
                                      errorMsg =
                                          response['message'] ??
                                          'Erreur lors de la mise à jour';
                                      isLoading = false;
                                    });
                                  }
                                } catch (e) {
                                  setStateDialog(() {
                                    errorMsg = 'Erreur lors de la connexion';
                                    isLoading = false;
                                  });
                                }
                              },
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _animatedField({
    required IconData icon,
    required String label,
    required TextEditingController controller,
    int animDelay = 0,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + animDelay),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: TextFormField(
              controller: controller,
              keyboardType: keyboardType,
              validator:
                  (val) => val == null || val.isEmpty ? 'Champ requis' : null,
              decoration: InputDecoration(
                prefixIcon: Icon(icon, color: Colors.green),
                labelText: label,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey[50],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileContent() {
    final user = _userProfile!;
    final isPassenger = user['Type_usr'] == 'passenger';
    final isDriver = user['Type_usr'] == 'driver';

    // Widget helper pour une ligne info avec icône
    Widget profileInfoTile(IconData icon, String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey.shade700, size: 22),
            const SizedBox(width: 10),
            Text(
              '$label : ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w400),
              ),
            ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 16),
          // Avatar
          Card(
            elevation: 8,
            color: Colors.white,
            shadowColor: Colors.black.withOpacity(0.18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                radius: 54,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  size: 70,
                  color: Colors.green.shade400,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Informations personnelles
          Card(
            elevation: 8,
            color: Colors.white,
            shadowColor: Colors.black.withOpacity(0.14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.info, color: Colors.green, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Informations personnelles',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  profileInfoTile(Icons.badge, 'Nom', user['Nom'] ?? ''),
                  profileInfoTile(
                    Icons.badge_outlined,
                    'Prénom',
                    user['Prenom'] ?? '',
                  ),
                  profileInfoTile(Icons.email, 'Email', user['Email'] ?? ''),
                  profileInfoTile(
                    Icons.phone,
                    'Téléphone',
                    user['Téléphone'] ?? '',
                  ),
                  profileInfoTile(
                    Icons.cake,
                    'Date de naissance',
                    user['Date_naissance'] ?? '',
                  ),
                  profileInfoTile(
                    Icons.location_city,
                    'Wilaya',
                    user['Wilaya'] ?? '',
                  ),
                  profileInfoTile(Icons.wc, 'Genre', user['Genre'] ?? ''),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          // Informations spécifiques
          Card(
            elevation: 8,
            color: Colors.white,
            shadowColor: Colors.black.withOpacity(0.14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(
                        Icons.assignment_ind,
                        color: Colors.deepPurple,
                        size: 24,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Informations spécifiques',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  if (isPassenger) ...[
                    profileInfoTile(
                      Icons.credit_card,
                      'N° de carte d’identité',
                      (user['Carte'] ?? '').toString(),
                    ),
                    profileInfoTile(
                      Icons.date_range,
                      'Date d’expiration',
                      user['Date_exp'] ?? '',
                    ),
                  ],
                  if (isDriver) ...[
                    profileInfoTile(
                      Icons.card_membership,
                      'Numéro de permis',
                      (user['Carte'] ?? '').toString(),
                    ),
                    profileInfoTile(
                      Icons.date_range,
                      'Date d’expiration',
                      user['Date_exp'] ?? '',
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          // Pièce d'identité
          Card(
            elevation: 8,
            color: Colors.white,
            shadowColor: Colors.black.withOpacity(0.14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.verified_user, color: Colors.teal, size: 24),
                      SizedBox(width: 8),
                      Text(
                        'Pièce d’identité',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  if (user['Piece_jointe'] != null &&
                      user['Piece_jointe'] != '')
                    _buildPieceJointe(user['Piece_jointe'])
                  else
                    const Text(
                      'Aucune pièce d’identité disponible.',
                      style: TextStyle(color: Colors.grey),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          // Déconnexion
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.clear();
                  if (!mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => LoginPage()),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout, color: Colors.white),
                label: const Text(
                  'Déconnexion',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPieceJointe(String base64OrUrl) {
    // Si c'est une URL (http/https), afficher uniquement le bouton de téléchargement/ouverture
    if (base64OrUrl.startsWith('http')) {
      return TextButton(
        onPressed: () async {
          final uri = Uri.parse(base64OrUrl);
          if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          }
        },
        child: const Text('Télécharger / Ouvrir'),
      );
    }

    // Sinon, on suppose que c'est du base64, afficher uniquement le bouton de téléchargement/ouverture
    try {
      Uint8List bytes = base64Decode(base64OrUrl);
      // Déterminer le type de fichier pour le nom
      String fileName = 'piece_jointe';
      if (bytes.length > 4 &&
          bytes[0] == 0x25 &&
          bytes[1] == 0x50 &&
          bytes[2] == 0x44 &&
          bytes[3] == 0x46) {
        fileName += '.pdf';
      } else {
        fileName += '.png';
      }
      return TextButton(
        onPressed: () async {
          final dir = await getTemporaryDirectory();
          final file = File('${dir.path}/$fileName');
          await file.writeAsBytes(bytes);
          await OpenFile.open(file.path);
        },
        child: const Text('Télécharger / Ouvrir'),
      );
    } catch (e) {
      return const Text(
        'Impossible de décoder la pièce jointe.',
        style: TextStyle(color: Colors.red),
      );
    }
  }
}
