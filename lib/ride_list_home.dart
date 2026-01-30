import 'package:flutter/material.dart';
import 'api_service.dart';
import 'ride_details_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'message_service.dart';
import 'reservation_recap_dialog.dart';
import 'custom_message_dialog.dart';
import 'messages_page.dart';
import 'package:url_launcher/url_launcher.dart';
import 'search_dialog.dart';

class RideListHome extends StatefulWidget {
  const RideListHome({super.key});

  @override
  _RideListHomeState createState() => _RideListHomeState();
}

class _RideListHomeState extends State<RideListHome> {
  void _resetForm() {
    setState(() {
      _departController.clear();
      _arriveeController.clear();
      _selectedDate = null;
    });
  }

  final _departController = TextEditingController();
  final _arriveeController = TextEditingController();
  DateTime? _selectedDate;
  List<Map<String, dynamic>> _allRides = [];
  bool _isLoading = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _searchRides();
  }

  void _searchRides() async {
    setState(() {
      _isLoading = true;
      _errorMsg = null;
    });
    try {
      final rides = await ApiService.fetchRidesWithSearch(
        villeDepart: _departController.text.trim(),
        villeArrivee: _arriveeController.text.trim(),
        dateDepart:
            _selectedDate?.toIso8601String().substring(0, 10),
      );
      setState(() {
        _allRides = rides;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _allRides = [];
        _isLoading = false;
        _errorMsg = "Erreur lors de la recherche des trajets";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: mq.size.width * 0.03,
              vertical: mq.size.width * 0.018,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        'Liste des trajets',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: Colors.green,
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.search, color: Colors.white),
                      label: const Text(
                        'Rechercher',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 16,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () async {
                        await showDialog(
                          context: context,
                          builder:
                              (ctx) => SearchDialog(
                                departController: _departController,
                                arriveeController: _arriveeController,
                                initialDate: _selectedDate,
                                onSearch: (depart, arrivee, date) {
                                  setState(() {
                                    _departController.text = depart;
                                    _arriveeController.text = arrivee;
                                    _selectedDate = date;
                                  });
                                  _searchRides();
                                },
                                onReset: _resetForm,
                              ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_isLoading)
            const Expanded(child: Center(child: CircularProgressIndicator())),
          if (!_isLoading && _errorMsg != null)
            Expanded(
              child: Center(
                child: Text(
                  _errorMsg!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
          if (!_isLoading && _errorMsg == null)
            Expanded(
              child:
                  _allRides.isEmpty
                      ? const Center(child: Text('Aucun trajet disponible.'))
                      : ListView.builder(
                        itemCount: _allRides.length,
                        itemBuilder: (context, index) {
                          final ride = _allRides[index];
                          // Carte détaillée avec toutes les informations et actions
                          return Container(
                            margin: EdgeInsets.symmetric(
                              horizontal: mq.size.width * 0.03,
                              vertical: mq.size.width * 0.018,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.13),
                                  blurRadius: 22,
                                  spreadRadius: 1,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(mq.size.width * 0.04),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.location_on,
                                        color: Colors.green,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${ride['ville_depart']} ',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      const Icon(
                                        Icons.arrow_forward,
                                        size: 18,
                                        color: Colors.grey,
                                      ),
                                      Text(
                                        ' ${ride['ville_arrivee']}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.green.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.event,
                                          color: Colors.green,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${ride['date_depart']}',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: Colors.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time,
                                        size: 18,
                                        color: Colors.blueGrey,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${ride['heure_depart']}',
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                      const SizedBox(width: 16),
                                      const Icon(
                                        Icons.event_seat,
                                        size: 18,
                                        color: Colors.orange,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Places: ${ride['places_disponibles']}',
                                        style: const TextStyle(fontSize: 14),
                                      ),
                                      const SizedBox(width: 16),
                                      const Icon(
                                        Icons.attach_money,
                                        size: 18,
                                        color: Colors.amber,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${ride['prix']} DA \n par personne',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.person,
                                        color: Colors.blue,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          '${ride['conducteur_prenom']} ${ride['conducteur_nom']}',
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w500,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.phone,
                                          color: Colors.green,
                                          size: 22,
                                        ),
                                        tooltip: 'Appeler',
                                        onPressed: () async {
                                          final phone =
                                              ride['conducteur_telephone']
                                                  ?.toString() ??
                                              '';
                                          if (phone.isEmpty) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Numéro de téléphone non disponible.',
                                                ),
                                              ),
                                            );
                                            return;
                                          }
                                          final uri = Uri(
                                            scheme: 'tel',
                                            path: phone,
                                          );
                                          if (await canLaunchUrl(uri)) {
                                            await launchUrl(uri);
                                          } else {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Impossible de lancer l\'appel.',
                                                ),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.message,
                                          color: Colors.blue,
                                          size: 22,
                                        ),
                                        tooltip: 'Contacter',
                                        onPressed: () async {
                                          final prefs =
                                              await SharedPreferences.getInstance();
                                          final userId = prefs.getInt(
                                            'user_id',
                                          );
                                          if (userId == null) {
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  'Utilisateur non connecté.',
                                                ),
                                              ),
                                            );
                                            return;
                                          }
                                          final conducteurNom =
                                              '${ride['conducteur_prenom']} ${ride['conducteur_nom']}';
                                          await showDialog(
                                            context: context,
                                            builder:
                                                (
                                                  context,
                                                ) => CustomMessageDialog(
                                                  conducteurNom: conducteurNom,
                                                  onSend: (
                                                    String message,
                                                  ) async {
                                                    try {
                                                      await MessageService.sendMessage(
                                                        expediteurId: userId,
                                                        destinataireId: int.parse(
                                                          ride['conducteur_id']
                                                              .toString(),
                                                        ),
                                                        contenu: message,
                                                      );
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        const SnackBar(
                                                          content: Text(
                                                            'Message envoyé !',
                                                          ),
                                                        ),
                                                      );
                                                      Navigator.of(
                                                        context,
                                                      ).push(
                                                        MaterialPageRoute(
                                                          builder:
                                                              (
                                                                _,
                                                              ) => MessagesPage(
                                                                destinataireId:
                                                                    int.parse(
                                                                      ride['conducteur_id']
                                                                          .toString(),
                                                                    ),
                                                                destinataireNom:
                                                                    conducteurNom,
                                                              ),
                                                        ),
                                                      );
                                                    } catch (e) {
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            'Erreur lors de l\'envoi du message',
                                                          ),
                                                        ),
                                                      );
                                                    }
                                                  },
                                                ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      ElevatedButton.icon(
                                        icon: const Icon(Icons.info_outline),
                                        label: const Text('Détails'),
                                        style: ElevatedButton.styleFrom(
                                          foregroundColor: Colors.green,
                                          backgroundColor: Colors.green.shade50,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                        ),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder:
                                                  (context) => RideDetailsPage(
                                                    trajetId:
                                                        ride['id'].toString(),
                                                  ),
                                            ),
                                          );
                                        },
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: ElevatedButton.icon(
                                          icon: const Icon(
                                            Icons.directions_car,
                                            color: Colors.white,
                                          ),
                                          label: const Text('Réserver'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.green,
                                            foregroundColor: Colors.white,
                                            elevation: 1,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                          ),
                                          onPressed: () async {
                                            final prefs = await SharedPreferences.getInstance();
                                            final userId = prefs.getInt('user_id');
                                            if (userId == null) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                const SnackBar(
                                                  content: Text('Utilisateur non connecté.'),
                                                ),
                                              );
                                              return;
                                            }
                                            int maxPlaces = int.tryParse(ride['places_disponibles'].toString()) ?? 1;
                                            int selectedPlaces = 1;
                                            // On capture le contexte parent ici
                                            final parentContext = context;
                                            await showDialog(
                                              context: context,
                                              builder: (context) {
                                                return StatefulBuilder(
                                                  builder: (context, setState) {
                                                    return AlertDialog(
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(16),
                                                      ),
                                                      title: Row(
                                                        children: const [
                                                          Icon(
                                                            Icons.event_seat,
                                                            color: Colors.green,
                                                            size: 26,
                                                          ),
                                                          SizedBox(width: 8),
                                                          Text('Réserver un trajet'),
                                                        ],
                                                      ),
                                                      content: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          const Text('Nombre de places à réserver :'),
                                                          const SizedBox(height: 12),
                                                          Row(
                                                            mainAxisAlignment: MainAxisAlignment.center,
                                                            children: [
                                                              IconButton(
                                                                icon: const Icon(Icons.remove),
                                                                onPressed: selectedPlaces > 1
                                                                    ? () => setState(() => selectedPlaces--)
                                                                    : null,
                                                              ),
                                                              Text('$selectedPlaces', style: const TextStyle(fontSize: 18)),
                                                              IconButton(
                                                                icon: const Icon(Icons.add),
                                                                onPressed: selectedPlaces < maxPlaces
                                                                    ? () => setState(() => selectedPlaces++)
                                                                    : null,
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      ),
                                                      actions: [
                                                        TextButton(
                                                          onPressed: () => Navigator.pop(context),
                                                          child: const Text('Annuler'),
                                                        ),
                                                        ElevatedButton(
                                                          onPressed: () async {
                                                            Navigator.pop(context);
                                                            try {
                                                              final result = await ApiService.bookRide(
                                                                trajetId: int.parse(ride['id'].toString()),
                                                                passagerId: userId,
                                                                nombrePlaces: selectedPlaces,
                                                              );
                                                              if (result == true) {
                                                                await showDialog(
                                                                  context: parentContext, // Utilisation du contexte parent !
                                                                  builder: (ctx) => ReservationRecapDialog(
                                                                    ride: ride,
                                                                    nombrePlaces: selectedPlaces,
                                                                  ),
                                                                );
                                                                _searchRides();
                                                              } else {
                                                                ScaffoldMessenger.of(parentContext).showSnackBar(
                                                                  const SnackBar(
                                                                    content: Text('Erreur lors de la réservation.'),
                                                                  ),
                                                                );
                                                              }
                                                            } catch (e) {
                                                              ScaffoldMessenger.of(parentContext).showSnackBar(
                                                                SnackBar(
                                                                  content: Text('Erreur lors de la connexion'),
                                                                ),
                                                              );
                                                            }
                                                          },
                                                          child: const Text('Confirmer'),
                                                        ),
                                                      ],
                                                    );
                                                  },
                                                );
                                              },
                                            );
                                          },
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
            ),
        ],
      ),
    );
  }
}
