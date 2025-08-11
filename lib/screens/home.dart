import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'exercise.dart';

// Función para parsear distancia (ej. "4,5" o "4.5") a double
double parseDistance(String distance) {
  final normalized = distance.replaceAll(',', '.');
  return double.tryParse(normalized) ?? 0;
}

// Función para convertir duración String a minutos en double
double parseDurationToMinutes(String duration) {
  if (RegExp(r'^\d+(\.\d+)?$').hasMatch(duration)) {
    return double.tryParse(duration) ?? 0;
  }

  final parts = duration.split(':').map((e) => int.tryParse(e) ?? 0).toList();

  if (parts.length == 3) {
    return parts[0] * 60 + parts[1] + parts[2] / 60;
  } else if (parts.length == 2) {
    return parts[0] + parts[1] / 60;
  }
  return 0;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final int totalDays = 7;
  final int totalMinutes = 1000;
  final int totalKilometers = 10000;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            'No has iniciado sesión',
            style: TextStyle(color: Colors.white),
          ),
        ),
        backgroundColor: Colors.black,
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('sessions')
              .where('uid', isEqualTo: user.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                  child: CircularProgressIndicator(color: Colors.cyan));
            }

            final docs = snapshot.data!.docs;

            double totalMin = 0;
            double totalKm = 0;
            Set<String> uniqueDays = {};

            for (var doc in docs) {
              final data = doc.data() as Map<String, dynamic>;
              totalMin += parseDurationToMinutes(data['duration'].toString());
              totalKm += parseDistance(data['distance'].toString());

              if (data['date'] is Timestamp) {
                final dt = (data['date'] as Timestamp).toDate();
                uniqueDays.add('${dt.year}-${dt.month}-${dt.day}');
              }
            }

            final int totalDaysCount = uniqueDays.length;

            return ListView(
              padding: const EdgeInsets.all(12),
              children: [
                const Text(
                  '¡Hola, Atleta!',
                  style: TextStyle(
                    fontSize: 25,
                    color: Colors.white,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                const Text(
                  '¡Vas increíble! 💪🏽',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _miniProgress('Días', totalDaysCount, totalDays),
                    _miniProgress('Min', totalMin.toInt(), totalMinutes),
                    _miniProgress('Km', totalKm.toInt(), totalKilometers),
                  ],
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const WatchExercisePage()),
                    );
                  },
                  icon: const Icon(
                    Icons.directions_run,
                    size: 20,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Ejercicio',
                    style: TextStyle(
                      color: Colors.white,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    textStyle: const TextStyle(fontSize: 16),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  '“Sé mejor que ayer.”',
                  style: TextStyle(
                    fontSize: 18,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _miniProgress(String label, int current, int total) {
    final percent = (current / total).clamp(0.0, 1.0);
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              height: 40,
              width: 40,
              child: CircularProgressIndicator(
                value: percent,
                strokeWidth: 5,
                backgroundColor: Colors.grey.shade800,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.cyan),
              ),
            ),
            Text(
              '$current',
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white70)),
      ],
    );
  }
}
