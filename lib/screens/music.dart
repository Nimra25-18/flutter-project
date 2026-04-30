import 'package:flutter/material.dart';
import 'package:figma_project/screens/course_details.dart';

class MusicPage extends StatelessWidget {
  const MusicPage({super.key});

  final List<Map<String, dynamic>> tracks = const [
    {"title": "Rain Sounds", "mood": "Calm", "color": Color(0xFF8E97FD), "icon": Icons.water_drop_outlined},
    {"title": "Forest Morning", "mood": "Focus", "color": Color(0xFF98E2D5), "icon": Icons.park_outlined},
    {"title": "Ocean Waves", "mood": "Relax", "color": Color(0xFF64B5F6), "icon": Icons.waves},
    {"title": "White Noise", "mood": "Sleep", "color": Color(0xFF333242), "icon": Icons.nights_stay_outlined},
    {"title": "Tibetan Bowls", "mood": "Meditate", "color": Color(0xFFC0A3E5), "icon": Icons.self_improvement},
    {"title": "Soft Piano", "mood": "Anxiety", "color": Color(0xFFFFC97E), "icon": Icons.piano_outlined},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
                color: Color(0xFFF2F2F2), shape: BoxShape.circle),
            child: const Icon(Icons.arrow_back, color: Colors.black87),
          ),
        ),
        title: const Text("Music",
            style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 22)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Ambient Sounds",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            const SizedBox(height: 6),
            const Text("Curated soundscapes to match your mood",
                style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.1,
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                ),
                itemCount: tracks.length,
                itemBuilder: (context, index) {
                  final t = tracks[index];
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CourseDetailsPage(
                          title: t["title"],
                          subtitle: "${t["mood"]} • MUSIC",
                          themeColor: t["color"],
                          headerIcon: t["icon"],
                        ),
                      ),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: t["color"],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(t["icon"], size: 55, color: Colors.white54),
                          const SizedBox(height: 12),
                          Text(t["title"],
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(t["mood"],
                              style: const TextStyle(
                                  fontSize: 12, color: Colors.white70)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}