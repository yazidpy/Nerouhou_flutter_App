import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'ride_details_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_service.dart';

class MyReservationsPage extends StatefulWidget {
  const MyReservationsPage({super.key});

  @override
  State<MyReservationsPage> createState() => _MyReservationsPageState();
}

class _MyReservationsPageState extends State<MyReservationsPage> {
  List<Map<String, dynamic>> _reservations = [];
  bool _isLoading = true;
  int? _userId;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _loadReservations();
  }

  Future<void> _loadReservations() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt('user_id');
    if (_userId != null) {
      final url = Uri.parse(
        'https://nerouhou2025.alwaysdata.net/flutter_api/api/get_reservations.php?user_id=$_userId',
      );
      try {
        final response = await http.get(url);
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          List reservationsApi = data['reservations'];
          setState(() {
            _reservations =
                reservationsApi
                    .map<Map<String, dynamic>>(
                      (r) => {
                        'id': r['reservation_id'],
                        'trajet_id': r['trajet_id'],
                        'villeDepart': r['ville_depart'],
                        'villeArrivee': r['ville_arrivee'],
                        'dateDepart': r['date_depart'],
                        'heureDepart': r['heure_depart'],
                        'conducteurNom':
                            '${r['conducteur_prenom']} ${r['conducteur_nom']}',
                        'conducteurTelephone': r['conducteur_telephone'],
                        'placesReservees': r['nombre_places'],
                        'statut': r['statut'],
                        'vehicule': r['vehicule'] ?? '',
                        'statutColor':
                            r['statut'] == 'Confirmée'
                                ? Colors.green
                                : (r['statut'] == 'En attente'
                                    ? Colors.orange
                                    : Colors.grey),
                        'prix': r['prix'],
                      },
                    )
                    .toList();
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMsg = data['message'] ?? "Erreur inconnue";
            _isLoading = false;
          });
        }
      } catch (e) {
        setState(() {
          _errorMsg = "Erreur de connexion";
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _showCancelDialog(Map<String, dynamic> reservation) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Annuler la réservation'),
            content: const Text(
              'Voulez-vous vraiment annuler cette réservation ?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Non'),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(ctx);
                  try {
                    await ApiService.cancelReservation(
                      reservation['id'].toString(),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Réservation annulée avec succès.'),
                      ),
                    );
                    _loadReservations(); // Recharge la liste
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Erreur lors de l\'annulation : $e'),
                      ),
                    );
                  }
                },
                child: const Text('Oui, annuler'),
              ),
            ],
          ),
    );
  }

  void _contactDriver(String conducteurNom, String conducteurTelephone) {
    showDialog(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text('Contacter $conducteurNom'),
            content: SelectableText('Téléphone: $conducteurTelephone'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Fermer'),
              ),
              TextButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: conducteurTelephone));
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Numéro copié dans le presse-papier'),
                    ),
                  );
                },
                child: const Text('Copier le numéro'),
              ),
            ],
          ),
    );
  }

  void _seeRideDetails(Map<String, dynamic> reservation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) =>
                RideDetailsPage(trajetId: reservation['id'].toString()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        title: const Text(
          'Mes réservations',
          style: TextStyle(color: Colors.green),
        ),
      ),

      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _errorMsg != null
              ? Center(child: Text(_errorMsg!))
              : _reservations.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    const Text(
                      'Vous n’avez aucune réservation pour le moment.',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              )
              : ListView.separated(
                padding: EdgeInsets.symmetric(
                  horizontal: mq.size.width * 0.03,
                  vertical: mq.size.width * 0.015,
                ),
                itemCount: _reservations.length,
                separatorBuilder:
                    (_, __) => SizedBox(height: mq.size.width * 0.03),
                itemBuilder: (context, index) {
                  final res = _reservations[index];
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.12),
                          blurRadius: 18,
                          spreadRadius: 1,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(mq.size.width * 0.045),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    color: Colors.green,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${res['villeDepart']} → ${res['villeArrivee']}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: res['statutColor'],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  res['statut'],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            runSpacing: 2,
                            spacing: 10,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.calendar_today,
                                    size: 14,
                                    color: Colors.blueGrey,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '${res['dateDepart']}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.access_time,
                                    size: 14,
                                    color: Colors.blueGrey,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${res['heureDepart']}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.person,
                                    size: 14,
                                    color: Colors.deepPurple,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '${res['conducteurNom']}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.phone,
                                    size: 14,
                                    color: Colors.green,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '${res['conducteurTelephone']}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.event_seat,
                                    size: 14,
                                    color: Colors.orange,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    'x${res['placesReservees']}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.directions_car,
                                    size: 14,
                                    color: Colors.blueGrey,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '${res['vehicule']}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.attach_money,
                                    size: 14,
                                    color: Colors.amber,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    '${res['prix']} DA',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _showCancelDialog(res),
                                  icon: const Icon(
                                    Icons.cancel,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  label: const Text(
                                    'Annuler',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 0,
                                    ),
                                    minimumSize: const Size(0, 36),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed:
                                      () => _contactDriver(
                                        res['conducteurNom'],
                                        res['conducteurTelephone'],
                                      ),
                                  icon: const Icon(
                                    Icons.phone,
                                    color: Colors.green,
                                    size: 16,
                                  ),
                                  label: const Text(
                                    'Contacter',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 0,
                                    ),
                                    minimumSize: const Size(0, 36),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: const Icon(
                                    Icons.info_outline,
                                    color: Colors.blue,
                                    size: 16,
                                  ),
                                  label: const Text(
                                    'Voir trajet',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => RideDetailsPage(
                                              trajetId:
                                                  res['trajet_id'].toString(),
                                            ),
                                      ),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Colors.blue),
                                    foregroundColor: Colors.blue,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 0,
                                      horizontal: 8,
                                    ),
                                    textStyle: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
