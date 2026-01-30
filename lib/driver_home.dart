import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import 'profile_page.dart';
import '_trajet_detail_dialog.dart';
import 'add_ride_dialog.dart';
import 'reservation_list_widget.dart';
import 'vehicle_list_page.dart';
import 'driver_conseils_page.dart';
import 'messages_list_page.dart';

class DriverHome extends StatefulWidget {
  const DriverHome({super.key});

  @override
  State<DriverHome> createState() => _DriverHomeState();
}

class _DriverHomeState extends State<DriverHome> {
  int _selectedIndex = 0;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _loadUserId();
  }

  Future<void> _loadUserId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getInt('user_id');
    });
  }

  List<Widget> get _pages => [
    DriverHomePage(),
    if (_userId != null) VehicleListPage(conducteurId: _userId!),
    DriverMessagesPage(),
    DriverProfilePage(),
    DriverConseilsPage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    
    if (_userId == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.green,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_bus),
            label: 'Mes véhicules',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.message), label: 'Messages'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb_outline),
            label: 'Conseils',
          ),
        ],
      ),
    );
  }
}

class DriverHomePage extends StatefulWidget {
  const DriverHomePage({super.key});

  @override
  State<DriverHomePage> createState() => _DriverHomePageState();
}

class _DriverHomePageState extends State<DriverHomePage> {
  bool _showPastTrips = true;

  Future<List<Map<String, dynamic>>> _fetchVehicles() async {
    return await ApiService.fetchVehiclesByDriver(_userId!);
  }

  int? _userId;
  bool _isLoading = true;
  String? _errorMsg;
  List<Map<String, dynamic>> _trips = [];

  bool _isPastTripWithReservation(Map<String, dynamic> trip) {
    final dateStr = trip['date_depart'] ?? trip['date'];
    if (dateStr == null || dateStr.isEmpty) return false;
    DateTime? date;
    try {
      date = DateTime.parse(dateStr);
    } catch (_) {
      return false;
    }
    final now = DateTime.now();
    final reservationCount =
        trip['reservation_count'] ?? trip['nb_reservations'];
    final hasReservation =
        reservationCount != null
            ? (int.tryParse(reservationCount.toString()) ?? 0) > 0
            : false;
    return date.isBefore(now) && hasReservation;
  }

  @override
  void initState() {
    super.initState();
    _loadTrips();
  }

  Future<void> _loadTrips() async {
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      _userId = prefs.getInt('user_id');
      if (_userId == null) {
        setState(() {
          _errorMsg = "Utilisateur non connecté.";
          _isLoading = false;
        });
        return;
      }

      final trips = await ApiService.fetchRidesByDriver(_userId!);

      for (var trip in trips) {
        try {
          final reservations = await ApiService.fetchReservationsByRide(
            int.parse(trip['id'].toString()),
          );
          trip['nb_reservations'] =
              reservations.isNotEmpty
                  ? int.tryParse(
                        reservations[0]['nb_reservations'].toString(),
                      ) ??
                      reservations.length
                  : 0;
        } catch (_) {
          trip['nb_reservations'] = 0;
        }
      }
      setState(() {
        _trips = trips;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMsg = "Erreur lors du chargement";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_trips.any((trip) => _isPastTripWithReservation(trip)))
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Trajets passés avec facture',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red.shade700,
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          _showPastTrips
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.red.shade700,
                        ),
                        onPressed: () {
                          setState(() {
                            _showPastTrips = !_showPastTrips;
                          });
                        },
                        tooltip: _showPastTrips ? 'Cacher' : 'Afficher',
                      ),
                    ],
                  ),
                  if (_showPastTrips) ...[
                    SizedBox(height: 8),
                    ..._trips.where(_isPastTripWithReservation).map((trip) {
                      final prix =
                          double.tryParse(
                            (trip['prix'] ?? trip['prix_trajet'] ?? '0')
                                .toString(),
                          ) ??
                          0;
                      final facture = (prix * 0.15).toStringAsFixed(2);
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 3,
                        color: Colors.red.shade50,
                        margin: EdgeInsets.only(bottom: 8, left: 2, right: 2),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: ListTile(
                            leading: Icon(
                              Icons.history,
                              color: Colors.red.shade700,
                            ),
                            title: Text(
                              (trip['ville_depart'] ?? trip['depart'] ?? '') +
                                  ' → ' +
                                  (trip['ville_arrivee'] ??
                                      trip['destination'] ??
                                      ''),
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              'Date: ' +
                                  (trip['date_depart'] ?? trip['date'] ?? ''),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Facture: $facture DA \n par personne',
                                  style: TextStyle(
                                    color: Colors.red.shade800,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    showDialog(
                                      context: context,
                                      builder:
                                          (ctx) => AlertDialog(
                                            title: Text(
                                              'Informations de paiement',
                                            ),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text(
                                                  'Montant à payer : $facture DA \n par personne',
                                                ),
                                                SizedBox(height: 10),
                                                Text(
                                                  'Numéro CCP : 25733481 Clé 26',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed:
                                                    () =>
                                                        Navigator.of(ctx).pop(),
                                                child: Text('Fermer'),
                                              ),
                                            ],
                                          ),
                                    );
                                  },
                                  child: Text(
                                    'Payer',
                                    style: TextStyle(
                                      decoration: TextDecoration.underline,
                                      color: Colors.orange,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    SizedBox(height: 18),
                  ],
                ],
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 24.0),
                  child: Text(
                    'Prochains trajets',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Expanded(
              child:
                  _isLoading
                      ? Center(child: CircularProgressIndicator())
                      : _errorMsg != null
                      ? Center(child: Text(_errorMsg!))
                      : _trips.isEmpty
                      ? Center(child: Text('Aucun trajet à venir'))
                      : ListView.builder(
                        itemCount: _trips.length,
                        itemBuilder: (context, index) {
                          final trip = _trips[index];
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
                            margin: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 2,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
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
                                            '${trip['ville_depart'] ?? trip['depart'] ?? ''} → ${trip['ville_arrivee'] ?? trip['destination'] ?? ''}',
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          TextButton.icon(
                                            style: TextButton.styleFrom(
                                              foregroundColor:
                                                  Colors.green.shade800,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 0,
                                                  ),
                                            ),
                                            icon: const Icon(
                                              Icons.info_outline,
                                            ),
                                            label: const Text('Détails'),
                                            onPressed: () async {
                                              final result =
                                                  await showDialog<bool>(
                                                    context: context,
                                                    builder:
                                                        (ctx) =>
                                                            TrajetDetailDialog(
                                                              trajet: trip,
                                                            ),
                                                  );
                                              if (result == true) {
                                                await _loadTrips();
                                                if (mounted) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Trajet supprimé avec succès',
                                                      ),
                                                      backgroundColor:
                                                          Colors.green,
                                                    ),
                                                  );
                                                }
                                              }
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time,
                                        color: Colors.blue,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        (trip['heure_depart'] ??
                                            trip['time'] ??
                                            ''),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w500,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        'Réservations: ',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      TextButton.icon(
                                        icon: const Icon(
                                          Icons.people,
                                          color: Colors.green,
                                        ),
                                        label: const Text('Voir'),
                                        onPressed: () {
                                          if (trip['id'] != null &&
                                              int.tryParse(
                                                    trip['id'].toString(),
                                                  ) !=
                                                  null) {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder:
                                                    (ctx) => Scaffold(
                                                      appBar: AppBar(
                                                        title: const Text(
                                                          'Réservations',
                                                        ),
                                                        backgroundColor:
                                                            Colors.green,
                                                      ),
                                                      body:
                                                          ReservationListWidget(
                                                            trajetId: int.parse(
                                                              trip['id']
                                                                  .toString(),
                                                            ),
                                                          ),
                                                    ),
                                              ),
                                            );
                                          } else {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Erreur : ID du trajet manquant ou invalide',
                                                ),
                                                backgroundColor: Colors.red,
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await showDialog(
            context: context,
            builder:
                (ctx) => AddRideDialog(
                  conducteurId: _userId!,
                  onRideAdded: _loadTrips,
                ),
          );
        },
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Ajouter un trajet',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.green,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

class DriverTripsPage extends StatelessWidget {
  const DriverTripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Mes trajets', style: TextStyle(fontSize: 22)));
  }
}

class DriverVehiclePage extends StatelessWidget {
  const DriverVehiclePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Véhicule', style: TextStyle(fontSize: 22)));
  }
}

class DriverMessagesPage extends StatelessWidget {
  const DriverMessagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MessagesListPage();
  }
}

class DriverProfilePage extends StatelessWidget {
  const DriverProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProfilePage();
  }
}
