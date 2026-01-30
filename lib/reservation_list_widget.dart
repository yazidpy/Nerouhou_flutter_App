import 'package:flutter/material.dart';
import 'api_service.dart';
import 'messages_page.dart';

class ReservationListWidget extends StatefulWidget {
  final int trajetId;
  const ReservationListWidget({super.key, required this.trajetId});

  @override
  State<ReservationListWidget> createState() => _ReservationListWidgetState();
}

class _ReservationListWidgetState extends State<ReservationListWidget> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _reservations = [];
  int? _actionReservationId; // Pour afficher un loader sur le bouton en cours

  @override
  void initState() {
    super.initState();
    _fetchReservations();
  }

  Future<void> _fetchReservations() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final reservations = await ApiService.fetchReservationsByRide(
        widget.trajetId,
      );
      setState(() {
        _reservations = reservations;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Erreur lors du chargement des réservations';
        _loading = false;
      });
    }
  }

  Future<void> _updateStatus(int reservationId, String statut) async {
    setState(() {
      _actionReservationId = reservationId;
    });
    try {
      await ApiService.updateReservationStatus(reservationId, statut);
      await _fetchReservations();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Erreur lors de la mise à jour du statut de la réservation',
          ),
        ),
      );
    } finally {
      setState(() {
        _actionReservationId = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(_error!, style: TextStyle(color: Colors.red)),
      );
    }
    if (_reservations.isEmpty) {
      return const Center(
        child: Text(
          'Aucune réservation',
          style: TextStyle(color: Colors.black87, fontSize: 16),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children:
          _reservations.map((res) {
            final statut = res['statut'] ?? '';
            final nom = res['passager_nom'] ?? '';
            final prenom = res['passager_prenom'] ?? '';
            final places = res['nombre_places']?.toString() ?? '1';
            final tel = res['passager_telephone'] ?? '';

            final rawId = res['reservation_id'];
            final int? id =
                (rawId is int)
                    ? rawId
                    : (rawId is String && rawId.isNotEmpty)
                    ? int.tryParse(rawId)
                    : null;
            Color statutColor;
            if (statut == 'Confirmée') {
              statutColor = Colors.green.shade100;
            } else if (statut == 'Refusée') {
              statutColor = Colors.red.shade100;
            } else {
              statutColor = Colors.orange.shade100;
            }
            return Card(
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 3,
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.person, color: Colors.green, size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '$prenom $nom',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.black87,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statutColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            statut,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color:
                                  statut == 'Confirmée'
                                      ? Colors.green
                                      : (statut == 'Refusée'
                                          ? Colors.red
                                          : Colors.orange),
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.event_seat,
                          color: Colors.blueGrey,
                          size: 18,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Places : $places',
                          style: const TextStyle(color: Colors.black87),
                        ),
                        const SizedBox(width: 16),
                        if (tel.isNotEmpty) ...[
                          const Icon(
                            Icons.phone,
                            color: Colors.blueGrey,
                            size: 18,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            tel,
                            style: const TextStyle(color: Colors.black87),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(
                              Icons.message,
                              color: Colors.blueAccent,
                            ),
                            tooltip: 'Envoyer un message',
                            onPressed: () {
                              final destinataireId = res['passager_id'];
                              final destinataireNom = '$prenom $nom';
                              if (destinataireId != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => MessagesPage(
                                          destinataireId:
                                              destinataireId is int
                                                  ? destinataireId
                                                  : int.tryParse(
                                                        destinataireId
                                                            .toString(),
                                                      ) ??
                                                      0,
                                          destinataireNom: destinataireNom,
                                        ),
                                  ),
                                );
                              }
                            },
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (id != null && statut != 'Confirmée')
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.green.shade700,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            icon:
                                _actionReservationId == id
                                    ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                    : const Icon(
                                      Icons.check,
                                      color: Colors.white,
                                    ),
                            label: const Text('Confirmer'),
                            onPressed:
                                _actionReservationId == null
                                    ? () => _updateStatus(id, 'Confirmée')
                                    : null,
                          ),
                        if (id != null && statut != 'Refusée')
                          const SizedBox(width: 10),
                        if (id != null && statut != 'Refusée')
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.red.shade700,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            icon:
                                _actionReservationId == id
                                    ? const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                    : const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                    ),
                            label: const Text('Refuser'),
                            onPressed:
                                _actionReservationId == null
                                    ? () => _updateStatus(id, 'Refusée')
                                    : null,
                          ),
                        if (id == null)
                          const Padding(
                            padding: EdgeInsets.only(left: 8.0),
                            child: Text(
                              'Erreur : ID réservation manquant',
                              style: TextStyle(color: Colors.red, fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
    );
    // Bloc obsolète supprimé : ancienne génération de lignes de réservation (démarrant à 'decoration: BoxDecoration...')
  }
}
