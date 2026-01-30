import 'package:flutter/material.dart';
import 'api_service.dart';
import 'map_picker_dialog.dart';

class AddRideDialog extends StatefulWidget {
  final int conducteurId;
  final VoidCallback onRideAdded;
  const AddRideDialog({
    super.key,
    required this.conducteurId,
    required this.onRideAdded,
  });

  @override
  State<AddRideDialog> createState() => _AddRideDialogState();
}

class _AddRideDialogState extends State<AddRideDialog> {
  // Distance estimée en km (pour contrôle du prix)
  double? _distanceEstimee;
  // Prix estimé récupéré depuis la carte
  int? _prixEstime;

  List<Map<String, dynamic>> _vehicles = [];
  int? selectedVehiculeId;
  final villeDepartCtrl = TextEditingController();
  final villeArriveeCtrl = TextEditingController();
  final prixCtrl = TextEditingController();
  final placesCtrl = TextEditingController();
  final preferencesCtrl = TextEditingController();
  DateTime? dateDepart;
  TimeOfDay? heureDepart;
  bool _loading = true;
  String? _error;
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _fetchVehicles();
  }

  Future<void> _fetchVehicles() async {
    setState(() {
      _loading = true;
    });
    try {
      final vehs = await ApiService.fetchVehiclesByDriver(widget.conducteurId);
      setState(() {
        _vehicles = vehs;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Erreur lors de la récupération des véhicules';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: const [
          Icon(Icons.add_road, color: Colors.white),
          SizedBox(width: 8),
          Text(
            'Ajouter un trajet',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content:
          _loading
              ? const SizedBox(
                height: 60,
                child: Center(child: CircularProgressIndicator()),
              )
              : _error != null
              ? SizedBox(
                height: 120,
                child: Center(
                  child: Text(_error!, style: TextStyle(color: Colors.red)),
                ),
              )
              : Form(
                key: formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<int>(
                        decoration: InputDecoration(
                          labelText: 'Véhicule',
                          labelStyle: const TextStyle(color: Colors.white70),
                          prefixIcon: const Icon(
                            Icons.directions_car,
                            color: Colors.white,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade900,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        dropdownColor: Colors.grey[900],
                        items:
                            _vehicles
                                .map(
                                  (v) => DropdownMenuItem<int>(
                                    value: v['id'] as int,
                                    child: Text(
                                      '${v['marque']} ${v['modele']} (${v['annee'] ?? ''})',
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                        value: selectedVehiculeId,
                        onChanged:
                            (val) => setState(() => selectedVehiculeId = val),
                        validator:
                            (v) =>
                                v == null ? 'Sélectionnez un véhicule' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: villeDepartCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Départ',
                          labelStyle: const TextStyle(color: Colors.white70),
                          prefixIcon: const Icon(
                            Icons.location_on,
                            color: Colors.white,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade900,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator:
                            (v) =>
                                v == null || v.isEmpty ? 'Champ requis' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: villeArriveeCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: "Arrivée",
                          labelStyle: const TextStyle(color: Colors.white70),
                          prefixIcon: const Icon(
                            Icons.location_on,
                            color: Colors.white,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade900,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator:
                            (v) =>
                                v == null || v.isEmpty ? 'Champ requis' : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              readOnly: true,
                              controller: TextEditingController(
                                text:
                                    dateDepart != null
                                        ? "${dateDepart!.year}-${dateDepart!.month.toString().padLeft(2, '0')}-${dateDepart!.day.toString().padLeft(2, '0')}"
                                        : '',
                              ),
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: 'Date',
                                labelStyle: const TextStyle(
                                  color: Colors.white70,
                                ),
                                prefixIcon: const Icon(
                                  Icons.date_range,
                                  color: Colors.white,
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade900,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator:
                                  (v) =>
                                      dateDepart == null
                                          ? 'Champ requis'
                                          : null,
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: DateTime.now(),
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 365),
                                  ),
                                );
                                if (picked != null) {
                                  setState(() => dateDepart = picked);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              readOnly: true,
                              controller: TextEditingController(
                                text:
                                    heureDepart != null
                                        ? heureDepart!.format(context)
                                        : '',
                              ),
                              style: const TextStyle(color: Colors.white),
                              decoration: InputDecoration(
                                labelText: 'Heure',
                                labelStyle: const TextStyle(
                                  color: Colors.white70,
                                ),
                                prefixIcon: const Icon(
                                  Icons.access_time,
                                  color: Colors.white,
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade900,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              validator:
                                  (v) =>
                                      heureDepart == null
                                          ? 'Champ requis'
                                          : null,
                              onTap: () async {
                                final picked = await showTimePicker(
                                  context: context,
                                  initialTime: TimeOfDay.now(),
                                );
                                if (picked != null) {
                                  setState(() => heureDepart = picked);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: prixCtrl,
                        style: const TextStyle(color: Colors.white),
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Prix (DA)',
                          labelStyle: const TextStyle(color: Colors.white70),
                          prefixIcon: const Icon(
                            Icons.attach_money,
                            color: Colors.white,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade900,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.map, color: Colors.green),
                            tooltip: "Estimer le prix avec la carte",
                            onPressed: () async {
                              final result = await showDialog(
                                context: context,
                                builder: (ctx) => MapPickerDialog(),
                              );
                              if (result != null && result['prix'] != null) {
                                _prixEstime = int.tryParse(result['prix']);
                                prixCtrl.text = _prixEstime?.toString() ?? '';
                                setState(() {});
                              }
                            },
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Champ requis';
                          final prixSaisi = int.tryParse(v);
                          if (prixSaisi != null &&
                              _prixEstime != null &&
                              prixSaisi > _prixEstime!) {
                            return 'Supérieur au prix estimé ($_prixEstime DA)';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: placesCtrl,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Places disponibles',
                          labelStyle: const TextStyle(color: Colors.white70),
                          prefixIcon: const Icon(
                            Icons.event_seat,
                            color: Colors.white,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade900,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        validator:
                            (v) =>
                                v == null || v.isEmpty ? 'Champ requis' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: preferencesCtrl,
                        maxLines: 2,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Préférences (optionnel)',
                          labelStyle: const TextStyle(color: Colors.white70),
                          prefixIcon: const Icon(
                            Icons.tune,
                            color: Colors.white,
                          ),
                          filled: true,
                          fillColor: Colors.grey.shade900,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      actions: [
        TextButton(
          child: const Text('Annuler', style: TextStyle(color: Colors.white70)),
          onPressed: () => Navigator.pop(context, false),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Ajouter', style: TextStyle(color: Colors.white)),
          onPressed: () async {
            if (!(formKey.currentState?.validate() ?? false)) return;
            if (selectedVehiculeId == null ||
                dateDepart == null ||
                heureDepart == null) {
              return;
            }
            try {
              final success = await ApiService.addRide(
                conducteurId: widget.conducteurId,
                vehiculeId: selectedVehiculeId!,
                villeDepart: villeDepartCtrl.text,
                villeArrivee: villeArriveeCtrl.text,
                dateDepart:
                    "${dateDepart!.year}-${dateDepart!.month.toString().padLeft(2, '0')}-${dateDepart!.day.toString().padLeft(2, '0')}",
                heureDepart:
                    "${heureDepart!.hour.toString().padLeft(2, '0')}:${heureDepart!.minute.toString().padLeft(2, '0')}:00",
                prix: double.tryParse(prixCtrl.text) ?? 0,
                placesDisponibles: int.tryParse(placesCtrl.text) ?? 0,
                preferences:
                    preferencesCtrl.text.isNotEmpty
                        ? preferencesCtrl.text
                        : null,
              );
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Trajet ajouté avec succès !'),
                    backgroundColor: Colors.green,
                  ),
                );
                widget.onRideAdded();
                Navigator.pop(context, true);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Erreur lors de l\'ajout du trajet.'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            } catch (e) {
              print(e.toString());
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Erreur lors de l\'ajout du trajet.'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
      ],
    );
  }
}
