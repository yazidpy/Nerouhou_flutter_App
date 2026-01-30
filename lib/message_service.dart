import 'dart:convert';
import 'package:http/http.dart' as http;

class MessageService {
  static const String baseUrl = 'https://nerouhou2025.alwaysdata.net/flutter_api/api/';

  static Future<void> sendMessage({
    required int expediteurId,
    required int destinataireId,
    required String contenu,
  }) async {
    final url = Uri.parse('${baseUrl}add_msg.php');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'expediteur_id': expediteurId,
        'destinataire_id': destinataireId,
        'contenu': contenu,
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] != true) {
        throw Exception(
          data['message'] ?? 'Erreur lors de l\'envoi du message',
        );
      }
    } else {
      throw Exception('Erreur lors de l\'envoi du message');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchConversations({
    required int userId,
  }) async {
    final url = Uri.parse('${baseUrl}conversations.php?user_id=$userId');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true && data['conversations'] != null) {
        return List<Map<String, dynamic>>.from(data['conversations']);
      } else {
        return [];
      }
    } else {
      throw Exception('Erreur lors de la récupération des conversations');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchMessages({
    required int expediteurId,
    required int destinataireId,
  }) async {
    final url = Uri.parse(
      '${baseUrl}get_msg.php?expediteur_id=$expediteurId&destinataire_id=$destinataireId',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true && data['messages'] != null) {
        return List<Map<String, dynamic>>.from(data['messages']);
      } else {
        return [];
      }
    } else {
      throw Exception('Erreur lors de la récupération des messages');
    }
  }
}
