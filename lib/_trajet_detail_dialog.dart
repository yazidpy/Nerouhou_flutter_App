import 'package:flutter/material.dart';
import 'api_service.dart';

class TrajetDetailDialog extends StatefulWidget {
  final Map<String, dynamic> trajet;
  const TrajetDetailDialog({super.key, required this.trajet});

  @override
  State<TrajetDetailDialog> createState() => TrajetDetailDialogState();
}

class TrajetDetailDialogState extends State<TrajetDetailDialog> {
  bool _deleting = false;
  bool _deleted = false;
  String? _errorMsg;

  @override
  Widget build(BuildContext context) {
    final t = widget.trajet;
    return AlertDialog(
      title: const Text('Détails du trajet'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _infoTile(
              Icons.location_on,
              'Départ',
              t['ville_depart'] ?? t['depart'] ?? '-',
            ),
            _infoTile(
              Icons.flag,
              'Arrivée',
              t['ville_arrivee'] ?? t['destination'] ?? '-',
            ),
            _infoTile(Icons.calendar_today, 'Date', t['date_depart'] ?? '-'),
            _infoTile(Icons.access_time, 'Heure', t['heure_depart'] ?? '-'),
            _infoTile(Icons.attach_money, 'Prix', t['prix']?.toString() ?? '-'),
            _infoTile(
              Icons.event_seat,
              'Places',
              t['places_disponibles']?.toString() ?? '-',
            ),
            if (_errorMsg != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  _errorMsg!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            if (_deleted)
              Padding(
                padding: const EdgeInsets.only(top: 12.0),
                child: Text(
                  'Trajet supprimé avec succès',
                  style: TextStyle(
                    color: Colors.green[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _deleting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Fermer'),
        ),
        if (!_deleted)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            icon:
                _deleting
                    ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                    : const Icon(Icons.delete),
            label: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.white),
            ),
            onPressed: _deleting ? null : _deleteTrajet,
          ),
      ],
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.green[700], size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$label : ',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Flexible(child: Text(value)),
        ],
      ),
    );
  }

  void _deleteTrajet() async {
    setState(() {
      _deleting = true;
      _errorMsg = null;
    });
    try {
      final result = await ApiService.deleteRide(widget.trajet['id']);
      if (result is bool && result == true) {
        setState(() {
          _deleting = false;
          _deleted = true;
        });
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) Navigator.of(context).pop(true);
      } else if (result is String) {
        setState(() {
          _deleting = false;
          _errorMsg = result;
        });
      } else {
        setState(() {
          _deleting = false;
          _errorMsg = 'Erreur lors de la suppression';
        });
      }
    } catch (e) {
      setState(() {
        _deleting = false;
        _errorMsg = 'Erreur lors de la suppression';
      });
    }
  }
}
