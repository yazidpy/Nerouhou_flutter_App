import 'package:flutter/material.dart';

class DriverConseilsPage extends StatelessWidget {
  const DriverConseilsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final conseils = [
      {
        'icon': Icons.car_repair,
        'title': 'Vérifiez votre véhicule',
        'desc':
            'Assurez-vous que votre véhicule est en bon état avant chaque trajet (freins, lumières, niveaux...).',
      },
      {
        'icon': Icons.access_time,
        'title': 'Soyez ponctuel',
        'desc':
            'Arrivez à l’heure au point de rendez-vous pour éviter de retarder vos passagers.',
      },
      {
        'icon': Icons.phone_android,
        'title': 'Communiquez avec vos passagers',
        'desc':
            'Prévenez les passagers en cas de retard ou de changement d’itinéraire.',
      },
      {
        'icon': Icons.traffic,
        'title': 'Respectez le code de la route',
        'desc': 'Conduisez prudemment pour la sécurité de tous.',
      },
      {
        'icon': Icons.cleaning_services,
        'title': 'Gardez votre véhicule propre',
        'desc':
            'Offrez une expérience agréable à vos passagers avec un habitacle propre.',
      },
      {
        'icon': Icons.do_not_disturb_on,
        'title': 'Limitez les distractions',
        'desc':
            'Évitez d’utiliser votre téléphone ou de faire autre chose en conduisant.',
      },
      {
        'icon': Icons.music_note,
        'title': 'Choisissez une bonne musique',
        'desc':
            'Optez pour une musique douce ou demandez aux passagers s’ils ont des préférences.',
      },
      {
        'icon': Icons.map,
        'title': 'Planifiez votre itinéraire',
        'desc':
            'Vérifiez les conditions de circulation avant le départ pour optimiser le trajet.',
      },
      {
        'icon': Icons.assignment_turned_in,
        'title': 'Ayez vos papiers à jour',
        'desc':
            'Carte grise, assurance, permis : tout doit être valide en cas de contrôle.',
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Conseils pour conducteurs'),
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.10),
                blurRadius: 12,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.help_outline, color: Colors.blue, size: 20),
                  SizedBox(width: 10),
                  Text(
                    'Comment utiliser l’application ?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                "1. Ajouter un trajet : Depuis l’accueil, cliquez sur '+ Ajouter un trajet' pour proposer un nouveau trajet.\n"
                "2. Gérer vos véhicules : Accédez à la section 'Mes véhicules' pour ajouter ou modifier vos véhicules.\n"
                "3. Consulter vos réservations : Visualisez les réservations reçues pour vos trajets et gérez-les.\n"
                "4. Messagerie : Utilisez l’onglet 'Messages' pour communiquer avec vos passagers.\n"
                "5. Profil : Accédez à votre profil pour consulter ou modifier vos informations personnelles.\n"
                "6. Conseils : Lisez cette page pour des astuces et bonnes pratiques pour vos trajets.",
                style: TextStyle(fontSize: 15, color: Colors.black87),
              ),
              const SizedBox(height: 20),
              Row(
                children: const [
                  Icon(Icons.lightbulb, color: Colors.amber, size: 28),
                  SizedBox(width: 10),
                  Text(
                    'Conseils pour conducteurs',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...conseils.map(
                (c) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        c['icon'] as IconData,
                        color: Colors.blueGrey,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c['title'] as String,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              c['desc'] as String,
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
