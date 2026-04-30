import 'package:flutter/material.dart';
import 'package:figma_project/screens/player.dart';

class SleepPage extends StatefulWidget {
  const SleepPage({super.key});

  @override
  State<SleepPage> createState() => _SleepPageState();
}

class _SleepPageState extends State<SleepPage> {
  bool isFemaleVoice = true;

  final List<Map<String, String>> maleRecordings = [
    {"title": "Focus Attention", "duration": "10 MIN"},
    {"title": "Body Scan", "duration": "5 MIN"},
    {"title": "Deep Sleep Training", "duration": "15 MIN"},
    {"title": "Alpha Waves", "duration": "20 MIN"},
    {"title": "Guided Imagery", "duration": "12 MIN"},
    {"title": "Stress Relief", "duration": "8 MIN"},
    {"title": "Progressive Muscle Relaxation", "duration": "25 MIN"},
    {"title": "Nighttime Stories", "duration": "30 MIN"},
  ];

  final List<Map<String, String>> femaleRecordings = [
    {"title": "Focus Attention", "duration": "10 MIN"},
    {"title": "Body Scan", "duration": "5 MIN"},
    {"title": "Making Happiness", "duration": "3 MIN"},
    {"title": "Deep Relaxation", "duration": "15 MIN"},
    {"title": "Breathing Exercises", "duration": "8 MIN"},
    {"title": "Calming the Mind", "duration": "12 MIN"},
    {"title": "Letting Go", "duration": "20 MIN"},
    {"title": "Peaceful Slumber", "duration": "45 MIN"},
  ];

  void _navigateToPlayer(String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PlayerPage(title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recordings = isFemaleVoice ? femaleRecordings : maleRecordings;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Image Placeholder
            Container(
              height: 300,
              decoration: const BoxDecoration(
                color: Color(0xFFF2C94C), // Sun color approximation
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Stack(
                children: [
                  // Abstract sun burst placeholder background
                  Center(
                    child: Icon(Icons.wb_sunny, size: 200, color: Colors.orange.withAlpha(128)),
                  ),
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: 50,
                              height: 50,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.arrow_back, color: Colors.black87),
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.favorite_border, color: Colors.white),
                              ),
                              const SizedBox(width: 15),
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.3),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.download, color: Colors.white),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Course Info
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Happy Morning", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 5),
                  const Text("COURSE", style: TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
                  const SizedBox(height: 20),
                  const Text(
                    "Ease the mind into a restful night's sleep with these deep, ambient tones.",
                    style: TextStyle(fontSize: 16, color: Colors.black54, height: 1.5),
                  ),
                  const SizedBox(height: 25),
                  
                  // Stats
                  Row(
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.favorite, color: Colors.pinkAccent, size: 20),
                          SizedBox(width: 8),
                          Text("0 Favorites", style: TextStyle(fontSize: 14, color: Colors.black54, fontWeight: FontWeight.w500)),
                        ],
                      ),
                      const SizedBox(width: 30),
                      Row(
                        children: const [
                          Icon(Icons.headphones, color: Colors.lightBlue, size: 20),
                          SizedBox(width: 8),
                          Text("34.234 Listening", style: TextStyle(fontSize: 14, color: Colors.black54, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // Pick a Narrator
                  const Text("Pick a Narrator", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              isFemaleVoice = false;
                            });
                          },
                          child: Column(
                            children: [
                              Text("MALE VOICE", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: !isFemaleVoice ? const Color(0xFF8E97FD) : Colors.grey)),
                              const SizedBox(height: 10),
                              Container(height: 2, color: !isFemaleVoice ? const Color(0xFF8E97FD) : Colors.transparent)
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              isFemaleVoice = true;
                            });
                          },
                          child: Column(
                            children: [
                              Text("FEMALE VOICE", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: isFemaleVoice ? const Color(0xFF8E97FD) : Colors.grey)),
                              const SizedBox(height: 10),
                              Container(height: 2, color: isFemaleVoice ? const Color(0xFF8E97FD) : Colors.transparent)
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Container(height: 1, color: Colors.grey.shade200), // Divider under tabs
                  
                  const SizedBox(height: 20),

                  // Recordings List
                  ListView.builder(
                    padding: const EdgeInsets.only(bottom: 40),
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: recordings.length,
                    itemBuilder: (context, index) {
                      final item = recordings[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: () => _navigateToPlayer(item["title"]!),
                        leading: Container(
                          width: 45,
                          height: 45,
                          decoration: BoxDecoration(
                            color: const Color(0xFF8E97FD).withAlpha(204), // Updated to avoid warning, or use transparent if error
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.play_arrow, color: Colors.white),
                        ),
                        title: Text(item["title"]!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
                        subtitle: Text(item["duration"]!, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      );
                    },
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
