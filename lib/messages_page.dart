import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'message_service.dart';

class MessagesPage extends StatefulWidget {
  final int destinataireId;
  final String destinataireNom;

  const MessagesPage({
    super.key,
    required this.destinataireId,
    required this.destinataireNom,
  });

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  final TextEditingController _messageController = TextEditingController();
  bool _sending = false;
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _loadUserIdAndMessages();
  }

  Future<void> _loadUserIdAndMessages() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt('user_id');
    if (_userId != null) {
      await _fetchMessages();
    }
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchMessages() async {
    try {
      final messages = await MessageService.fetchMessages(
        expediteurId: _userId!,
        destinataireId: widget.destinataireId,
      );
      if (mounted) {
        setState(() {
          _messages = messages;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la récupération des messages'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.green),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Messages Avec ${widget.destinataireNom}',
          style: const TextStyle(color: Colors.green),
        ),
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Expanded(
            child:
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _userId == null
                    ? const Center(child: Text('Utilisateur non connecté'))
                    : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _messages.length,
                      itemBuilder: (context, index) {
                        final msg = _messages[index];
                        final isMe =
                            msg['expediteur_id'].toString() ==
                            _userId.toString();
                        return Align(
                          alignment:
                              isMe
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                          child: Container(
                            margin: EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal:
                                  MediaQuery.of(context).size.width * 0.08,
                            ),
                            padding: EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal:
                                  MediaQuery.of(context).size.width * 0.05,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  isMe ? Colors.green[100] : Colors.grey[100],
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(18),
                                topRight: const Radius.circular(18),
                                bottomLeft: Radius.circular(isMe ? 18 : 6),
                                bottomRight: Radius.circular(isMe ? 6 : 18),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              msg['contenu'] ?? '',
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                        );
                      },
                    ),
          ),
          if (_userId != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      enabled: !_sending,
                      decoration: const InputDecoration(
                        hintText: "Écrire un message...",
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _sending
                      ? const CircularProgressIndicator(strokeWidth: 2)
                      : IconButton(
                        icon: const Icon(Icons.send),
                        color: Colors.green,
                        onPressed: _sendMessage,
                      ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty || _userId == null || _sending) return;
    if (mounted) setState(() => _sending = true);
    try {
      await MessageService.sendMessage(
        expediteurId: _userId!,
        destinataireId: widget.destinataireId,
        contenu: text,
      );
      _messageController.clear();
      await _fetchMessages();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur lors de l'envoi du message")),
        );
      }
    }
    if (mounted) setState(() => _sending = false);
  }
}
