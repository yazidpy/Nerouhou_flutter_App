import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

class ApiService {
  static Future<Map<String, dynamic>> updateUserProfile(
    Map<String, dynamic> userData, {
    String? identityDocPath,
    String? licenseDocPath,
  }) async {
    final url = Uri.parse('${baseUrl}update_user_profile.php');
    final isMobile = !kIsWeb && (Platform.isAndroid || Platform.isIOS);
    http.Response response;
    if (isMobile && (identityDocPath != null || licenseDocPath != null)) {
      var request = http.MultipartRequest('POST', url);
      userData.forEach((key, value) {
        if (value != null) request.fields[key] = value.toString();
      });
      if (identityDocPath != null && identityDocPath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath('identity_doc', identityDocPath),
        );
      }
      if (licenseDocPath != null && licenseDocPath.isNotEmpty) {
        request.files.add(
          await http.MultipartFile.fromPath('license_doc', licenseDocPath),
        );
      }
      var streamedResponse = await request.send();
      response = await http.Response.fromStream(streamedResponse);
    } else {
      response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(userData),
      );
    }
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data;
    } else {
      throw Exception('Erreur lors de la mise à jour du profil');
    }
  }

  /// Récupère les réservations d'un trajet (pour le conducteur)
  static Future<List<Map<String, dynamic>>> fetchReservationsByRide(
    int trajetId,
  ) async {
    final url = Uri.parse(
      'https://nerouhou2025.alwaysdata.net/flutter_api/api/get_reservation_by_ride.php?trajet_id=$trajetId',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true && data['reservations'] != null) {
        return List<Map<String, dynamic>>.from(
          data['reservations'].map((item) => Map<String, dynamic>.from(item)),
        );
      } else {
        return [];
      }
    } else {
      throw Exception(
        "Erreur lors de la récupération des réservations du trajet",
      );
    }
  }

  /// Met à jour le statut d'une réservation ("Confirmée" ou "Refusée")
  static Future<bool> updateReservationStatus(
    int reservationId,
    String statut,
  ) async {
    final url = Uri.parse(
      'https://nerouhou2025.alwaysdata.net/flutter_api/api/update_reservation_status.php',
    );
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'reservation_id': reservationId, 'statut': statut}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return true;
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la mise à jour');
      }
    } else {
      throw Exception('Erreur lors de la mise à jour du statut');
    }
  }

  static Future<Map<String, dynamic>> fetchUserProfile(int userId) async {
    final url = Uri.parse('${baseUrl}profile_utilisateur.php');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'user_id': userId}),
    );
    if (response.body.isNotEmpty) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return data['user'];
      } else {
        throw Exception(
          data['message'] ?? "Erreur lors de la récupération du profil",
        );
      }
    } else {
      throw Exception(
        'Réponse vide du serveur lors de la récupération du profil',
      );
    }
  }

  static const String baseUrl = 'https://nerouhou2025.alwaysdata.net/flutter_api/api/';

  static Future<List<Map<String, dynamic>>> fetchRidesWithSearch({
    String? villeDepart,
    String? villeArrivee,
    String? dateDepart,
  }) async {
    final Map<String, String> params = {};
    if (villeDepart != null && villeDepart.isNotEmpty) {
      params['ville_depart'] = villeDepart;
    }
    if (villeArrivee != null && villeArrivee.isNotEmpty) {
      params['ville_arrivee'] = villeArrivee;
    }
    if (dateDepart != null && dateDepart.isNotEmpty) {
      params['date_depart'] = dateDepart;
    }

    final uri = Uri.parse(
      '${baseUrl}get_ride.php',
    ).replace(queryParameters: params);

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true && data['trajets'] != null) {
        return List<Map<String, dynamic>>.from(
          data['trajets'].map((item) => Map<String, dynamic>.from(item)),
        );
      } else if (data['success'] == false &&
          data['message'] == 'Aucun trajet trouvé.') {
        throw Exception('Aucun trajet trouvé');
      } else {
        throw Exception(data['message'] ?? 'Erreur inconnue');
      }
    } else {
      throw Exception('Erreur lors de la récupération des trajets');
    }
  }

  static Future<List<Map<String, dynamic>>> fetchRides() async {
    final url = Uri.parse('${baseUrl}get_ride.php');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true && data['trajets'] != null) {
        // On s'assure que chaque trajet est bien un Map<String, dynamic>
        return List<Map<String, dynamic>>.from(
          data['trajets'].map((item) => Map<String, dynamic>.from(item)),
        );
      } else {
        return [];
      }
    } else {
      throw Exception('Erreur lors de la récupération des trajets');
    }
  }

  /// Récupère les trajets d'un conducteur spécifique via son ID
  static Future<List<Map<String, dynamic>>> fetchRidesByDriver(
    int driverId,
  ) async {
    final url = Uri.parse('${baseUrl}get_ride.php?driver_id=$driverId');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true && data['trajets'] != null) {
        return List<Map<String, dynamic>>.from(
          data['trajets'].map((item) => Map<String, dynamic>.from(item)),
        );
      } else {
        return [];
      }
    } else {
      throw Exception(
        'Erreur lors de la récupération des trajets du conducteur',
      );
    }
  }

  static Future<bool> bookRide({
    required int trajetId,
    required int passagerId,
    required int nombrePlaces,
  }) async {
    final url = Uri.parse('${baseUrl}reservation.php');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'trajet_id': trajetId,
        'passager_id': passagerId,
        'nombre_places': nombrePlaces,
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return true;
      } else {
        throw Exception(data['message'] ?? "Erreur lors de la réservation");
      }
    } else {
      throw Exception("Erreur lors de la réservation");
    }
  }

  static Future<bool> cancelReservation(String reservationId) async {
    final url = Uri.parse('${baseUrl}annuler_reservation.php');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'reservation_id': reservationId}),
    );
    final data = jsonDecode(response.body);
    if (data['success'] == true) {
      return true;
    } else {
      throw Exception(data['message'] ?? "Erreur lors de l'annulation");
    }
  }

  /// Récupère les véhicules d'un conducteur
  static Future<List<Map<String, dynamic>>> fetchVehiclesByDriver(
    int conducteurId,
  ) async {
    final url = Uri.parse('${baseUrl}get_vehicle.php?driver_id=$conducteurId');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'conducteur_id': conducteurId}),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true &&
          (data['vehicules'] != null || data['vehicule'] != null)) {
        final veh = data['vehicules'] ?? data['vehicule'];
        if (veh is List) {
          return List<Map<String, dynamic>>.from(
            veh.map((v) => Map<String, dynamic>.from(v)),
          );
        } else if (veh is Map) {
          return [Map<String, dynamic>.from(veh)];
        } else {
          return [];
        }
      } else {
        return [];
      }
    } else {
      throw Exception('Erreur lors de la récupération des véhicules');
    }
  }

  /// Supprime un véhicule
  static Future<bool> deleteVehicle(int conducteurId, int vehiculeId) async {
    final url = Uri.parse('${baseUrl}get_vehicle.php?driver_id=$conducteurId');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'action': 'delete',
        'vehicule_id': vehiculeId,
        'conducteur_id': conducteurId,
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return true;
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la suppression');
      }
    } else {
      throw Exception('Erreur lors de la suppression du véhicule');
    }
  }

  static Future<dynamic> deleteRide(int trajetId) async {
    final url = Uri.parse('${baseUrl}manage_ride.php');
    final response = await http.post(
      url,
      body: {'action': 'delete', 'trajet_id': trajetId.toString()},
    );
    final data = jsonDecode(response.body);
    if (data['success'] == true) {
      return true;
    } else {
      return data['message'] ?? 'Erreur lors de la suppression';
    }
  }

  static Future<bool> editVehicle(
    int conducteurId,
    Map<String, dynamic> vehicule,
  ) async {
    final url = Uri.parse('${baseUrl}get_vehicle.php?driver_id=$conducteurId');
    final body = {
      'action': 'edit_submit',
      'id': vehicule['id'],
      'marque': vehicule['marque'],
      'modele': vehicule['modele'],
      'couleur': vehicule['couleur'],
      'immatriculation': vehicule['immatriculation'],
      'conducteur_id': conducteurId,
    };
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return true;
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la modification');
      }
    } else {
      throw Exception('Erreur lors de la modification du véhicule');
    }
  }

  /// Ajoute un véhicule
  static Future<bool> addVehicle({
    required int conducteurId,
    required String marque,
    required String modele,
    required int annee,
    required String couleur,
    required String immatriculation,
    required int nombrePlaces,
  }) async {
    final url = Uri.parse('${baseUrl}add_vehicle.php');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'conducteur_id': conducteurId,
        'marque': marque,
        'modele': modele,
        'annee': annee,
        'couleur': couleur,
        'immatriculation': immatriculation,
        'nombre_places': nombrePlaces,
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        return true;
      } else {
        throw Exception(data['message'] ?? "Erreur lors de l'ajout");
      }
    } else {
      throw Exception("Erreur lors de l'ajout du véhicule");
    }
  }

  static Future<bool> addRide({
    required int conducteurId,
    required int vehiculeId,
    required String villeDepart,
    required String villeArrivee,
    required String dateDepart,
    required String heureDepart,
    required double prix,
    required int placesDisponibles,
    String? preferences,
  }) async {
    final url = Uri.parse('${baseUrl}add_ride.php');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'conducteur_id': conducteurId,
        'vehicule_id': vehiculeId,
        'ville_depart': villeDepart,
        'ville_arrivee': villeArrivee,
        'date_depart': dateDepart,
        'heure_depart': heureDepart,
        'prix': prix,
        'places_disponibles': placesDisponibles,
        'preferences': preferences,
      }),
    );
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true) return true;
      throw Exception(data['message'] ?? "Erreur lors de l'ajout du trajet");
    } else {
      throw Exception('Erreur réseau');
    }
  }
}
