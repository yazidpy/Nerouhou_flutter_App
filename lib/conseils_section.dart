import 'package:flutter/material.dart';

class ConseilsSection extends StatelessWidget {
  const ConseilsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final conseils = [
      {
        'icon': Icons.masks,
        'title': 'Port du masque',
        'desc': 'Portez un masque si vous ou d’autres passagers le souhaitent.',
      },
      {
        'icon': Icons.access_time,
        'title': 'Ponctualité',
        'desc': 'Soyez à l’heure au point de rendez-vous.',
      },
      {
        'icon': Icons.handshake,
        'title': 'Respect',
        'desc': 'Respectez les autres passagers et le conducteur.',
      },
      {
        'icon': Icons.clean_hands,
        'title': 'Propreté',
        'desc': 'Laissez la voiture propre après votre trajet.',
      },
      {
        'icon': Icons.security,
        'title': 'Sécurité',
        'desc':
            'Attachez votre ceinture et suivez les consignes du conducteur.',
      },
      {
        'icon': Icons.phone_android,
        'title': 'Communication',
        'desc': 'Prévenez en cas de retard ou d’annulation.',
      },
    ];

    return SingleChildScrollView(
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
            // Section d'aide pour expliquer comment utiliser l'application
            Row(
              children: const [
                Icon(Icons.help_outline, color: Colors.blue, size: 18),
                SizedBox(width: 7),
                Text(
                  'Comment utiliser l’application ?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            SizedBox(height: 6),
            const Text(
              "1. Recherchez un trajet en saisissant la ville de départ, d'arrivée et la date, puis cliquez sur 'Rechercher'.\n"
              "2. Consultez la liste des trajets proposés et cliquez sur 'Détails' pour plus d'informations.\n"
              "3. Pour réserver, cliquez sur 'Réserver', choisissez le nombre de places, puis confirmez.\n"
              "4. Contactez le conducteur via l’icône message ou téléphone si besoin.\n"
              "5. Retrouvez vos réservations dans l’onglet 'Mes Réservations'.\n"
              "6. Gérez votre profil et vos informations dans l’onglet 'Profil'.",
              style: TextStyle(fontSize: 15, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            Row(
              children: const [
                Icon(Icons.lightbulb, color: Colors.amber, size: 28),
                SizedBox(width: 10),
                Text(
                  'Bon à savoir',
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
    );
  }
}
