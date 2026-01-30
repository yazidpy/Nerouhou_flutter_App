import 'package:flutter/material.dart';

class ReservationRecapDialog extends StatelessWidget {
  final Map<String, dynamic> ride;
  final int nombrePlaces;

  const ReservationRecapDialog({
    super.key,
    required this.ride,
    required this.nombrePlaces,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Row(
        children: const [
          Icon(Icons.check_circle, color: Colors.green, size: 18),
          SizedBox(width: 8),
          Text('Réservation confirmée', style: TextStyle(fontSize: 18)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Vous avez réservé $nombrePlaces place(s) pour :',
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.green, size: 20),
              const SizedBox(width: 4),
              Text('${ride['ville_depart']} → ${ride['ville_arrivee']}'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.event, color: Colors.blue, size: 18),
              const SizedBox(width: 4),
              Text('${ride['date_depart']} à ${ride['heure_depart']}'),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.attach_money, color: Colors.amber, size: 18),
              const SizedBox(width: 4),
              Text('${ride['prix']} DA'),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
      ],
    );
  }
}
