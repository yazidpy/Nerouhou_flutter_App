import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'message_service.dart';
import 'messages_page.dart' as msg_page;

class MessagesListPage extends StatefulWidget {
  const MessagesListPage({super.key});

  @override
  State<MessagesListPage> createState() => _MessagesListPageState();
}

class _MessagesListPageState extends State<MessagesListPage> {
  int? _userId;
  bool _isLoading = true;
  List<Map<String, dynamic>> _conversations = [];

  @override
  void initState() {
    super.initState();
    _loadUserIdAndConversations();
  }

  Future<void> _loadUserIdAndConversations() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getInt('user_id');
    if (_userId != null) {
      await _fetchConversations();
    }
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _fetchConversations() async {
    try {
      final conversations = await MessageService.fetchConversations(
        userId: _userId!,
      );
      if (mounted) {
        setState(() {
          _conversations = conversations;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la récupération des conversations'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Messages', style: TextStyle(color: Colors.green)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.green,
        elevation: 1,
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _userId == null
              ? const Center(child: Text('Utilisateur non connecté'))
              : _conversations.isEmpty
              ? const Center(child: Text('Aucune conversation'))
              : ListView.builder(
                itemCount: _conversations.length,
                itemBuilder: (context, index) {
                  final conv = _conversations[index];
                  final destinataireId = conv['other_user_id'];
                  final destinataireNom =
                      conv['other_user_name'] ?? 'Utilisateur';
                  final lastMessage = conv['last_message'] ?? '';
                  final lastDate = conv['last_date'] ?? '';
                  return Container(
                    margin: EdgeInsets.symmetric(
                      vertical: mq.size.width * 0.012,
                      horizontal: mq.size.width * 0.01,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.09),
                          blurRadius: 10,
                          spreadRadius: 1,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(
                        destinataireNom,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        lastMessage,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing:
                          lastDate.isNotEmpty
                              ? Text(
                                lastDate,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              )
                              : null,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder:
                                (_) => msg_page.MessagesPage(
                                  destinataireId: destinataireId,
                                  destinataireNom: destinataireNom,
                                ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
    );
  }
}
