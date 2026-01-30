import 'package:flutter/material.dart';

class CustomMessageDialog extends StatefulWidget {
  final String conducteurNom;
  final Function(String) onSend;

  const CustomMessageDialog({
    super.key,
    required this.conducteurNom,
    required this.onSend,
  });

  @override
  State<CustomMessageDialog> createState() => _CustomMessageDialogState();
}

class _CustomMessageDialogState extends State<CustomMessageDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;
  bool _sending = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          const Icon(Icons.message, color: Colors.blue, size: 16),
          const SizedBox(width: 8),
          Text(
            'Message à ${widget.conducteurNom}',
            style: const TextStyle(fontSize: 16),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Votre message... (min. 2 caractères)',
              errorText: _error,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onChanged: (_) {
              setState(() => _error = null);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          onPressed:
              _sending
                  ? null
                  : () async {
                    final text = _controller.text.trim();
                    if (text.length < 2) {
                      setState(() => _error = 'Entrer au moins 2 caractères.');
                      return;
                    }
                    setState(() => _sending = true);
                    await widget.onSend(text);
                    if (mounted) {
                      setState(() => _sending = false);
                      Navigator.pop(context);
                    }
                  },
          child:
              _sending
                  ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : const Text('Envoyer'),
        ),
      ],
    );
  }
}
