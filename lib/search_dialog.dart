import 'package:flutter/material.dart';

class SearchDialog extends StatefulWidget {
  final TextEditingController departController;
  final TextEditingController arriveeController;
  final DateTime? initialDate;
  final void Function(String, String, DateTime?) onSearch;
  final VoidCallback onReset;

  const SearchDialog({
    super.key,
    required this.departController,
    required this.arriveeController,
    required this.initialDate,
    required this.onSearch,
    required this.onReset,
  });

  @override
  State<SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<SearchDialog> {
  late TextEditingController _departController;
  late TextEditingController _arriveeController;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _departController = TextEditingController(
      text: widget.departController.text,
    );
    _arriveeController = TextEditingController(
      text: widget.arriveeController.text,
    );
    _selectedDate = widget.initialDate;
  }

  @override
  void dispose() {
    _departController.dispose();
    _arriveeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Material(
        color: Colors.white,
        elevation: 16,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Recherche de trajets',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 44,
                child: TextField(
                  controller: _departController,
                  decoration: const InputDecoration(
                    labelText: 'Départ',
                    prefixIcon: Icon(Icons.location_on, color: Colors.green),
                    border: OutlineInputBorder(),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                child: TextField(
                  controller: _arriveeController,
                  decoration: const InputDecoration(
                    labelText: 'Arrivée',
                    prefixIcon: Icon(Icons.flag, color: Colors.red),
                    border: OutlineInputBorder(),
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 44,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate ?? DateTime.now(),
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 1),
                      ),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      setState(() {
                        _selectedDate = picked;
                      });
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date',
                      prefixIcon: Icon(Icons.date_range, color: Colors.blue),
                      border: OutlineInputBorder(),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 10,
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _selectedDate == null
                            ? 'Choisir une date'
                            : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                        style: TextStyle(
                          color:
                              _selectedDate == null
                                  ? Colors.grey
                                  : Colors.black,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 8,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  textStyle: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  widget.onSearch(
                    _departController.text,
                    _arriveeController.text,
                    _selectedDate,
                  );
                  Navigator.of(context).pop();
                },
                child: const Text(
                  'Rechercher',
                  style: TextStyle(color: Colors.white),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 36,
                width: 80,
                child: ElevatedButton(
                  onPressed: () {
                    _departController.clear();
                    _arriveeController.clear();
                    setState(() {
                      _selectedDate = null;
                    });
                    widget.onReset();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade200,
                    foregroundColor: Colors.red,
                    padding: EdgeInsets.zero,
                    textStyle: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    minimumSize: const Size(60, 36),
                  ),
                  child: const Text('Effacer'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
