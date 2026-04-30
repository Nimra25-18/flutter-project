import 'package:figma_project/screens/music.dart';
import 'package:flutter/material.dart';
import 'package:figma_project/screens/sleep.dart';
import 'package:figma_project/screens/profile.dart';
import 'package:figma_project/screens/mediate.dart';
import 'package:figma_project/screens/course_details.dart';
import 'package:figma_project/services/firestore_service.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // ─── State ──────────────────────────────────────────────────────────────
  String selectedEmoji = "";
  int _selectedIndex = 0;

  // Real user data fetched from Firestore
  String _userName = "there";
  bool _isLoadingUser = true;

  final FirestoreService _firestore = FirestoreService();

  final List<Map<String, String>> moods = [
    {"name": "Calm",    "emoji": "😌"},
    {"name": "Sad",     "emoji": "😢"},
    {"name": "Tired",   "emoji": "🥱"},
    {"name": "Anxious", "emoji": "😬"},
    {"name": "Panicked","emoji": "😫"},
    {"name": "Unsure",  "emoji": "😕"},
  ];

  // ─── Lifecycle ───────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final data = await _firestore.getUserDataOnce();
      if (data != null && mounted) {
        setState(() {
          _userName    = data["name"]      ?? "there";
          selectedEmoji = data["moodEmoji"] ?? "";
          _isLoadingUser = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingUser = false);
    }
  }

  // ─── Helpers ─────────────────────────────────────────────────────────────
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return "Good Morning";
    if (hour < 17) return "Good Afternoon";
    return "Good Evening";
  }

  void _onItemTapped(int index) {
    if (index == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const SleepPage()));
    } else if (index == 2) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const Mediate()));
    } else if (index == 3) {
      // ADD THIS BLOCK — navigate to a music page
      Navigator.push(context, MaterialPageRoute(builder: (_) => const MusicPage()));
    } else if (index == 4) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
    } else {
      setState(() => _selectedIndex = index);
    }
  }

  void _navigateToCourse(
      String title, String subtitle, Color color, IconData icon) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CourseDetailsPage(
          title: title,
          subtitle: subtitle,
          themeColor: color,
          headerIcon: icon,
        ),
      ),
    );
  }

  // ─── Mood Bottom Sheet ───────────────────────────────────────────────────
  void _showMoodBottomSheet() {
    String tempSelected = selectedEmoji;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.65,
              padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.black54),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Center(
                    child: Text(
                      "How are you feeling?",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Expanded(
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 1.8,
                        crossAxisSpacing: 15,
                        mainAxisSpacing: 15,
                      ),
                      itemCount: moods.length,
                      itemBuilder: (context, index) {
                        final mood = moods[index];
                        final isSelected = tempSelected == mood["emoji"];
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              tempSelected = mood["emoji"]!;
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF8E97FD).withAlpha(51)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF8E97FD)
                                    : Colors.grey.shade300,
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(mood["emoji"]!,
                                    style: const TextStyle(fontSize: 32)),
                                const SizedBox(height: 8),
                                Text(
                                  mood["name"]!,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey.shade200,
                        foregroundColor: Colors.black87,
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () async {
                        // Save to Firestore
                        if (tempSelected.isNotEmpty) {
                          await _firestore.saveMoodEmoji(tempSelected);
                        }
                        setState(() => selectedEmoji = tempSelected);
                        Navigator.pop(context);
                      },
                      child: const Text(
                        "Continue",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ─── Build ───────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF8E97FD),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_filled), label: "Home"),
          BottomNavigationBarItem(
              icon: Icon(Icons.bedtime_outlined), label: "Sleep"),
          BottomNavigationBarItem(
              icon: Icon(Icons.self_improvement), label: "Meditate"),
          BottomNavigationBarItem(
              icon: Icon(Icons.music_note_outlined), label: "Music"),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: "Profile"),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // ── Logo ──────────────────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Silent",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(Icons.water_drop, color: Color(0xFF8E97FD)),
                    const SizedBox(width: 8),
                    Text(
                      "Moon",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),

                // ── Emoji (if selected) ───────────────────────────────────
                if (selectedEmoji.isNotEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20.0),
                      child: Text(selectedEmoji,
                          style: const TextStyle(fontSize: 80)),
                    ),
                  ),

                const SizedBox(height: 30),

                // ── Greeting (real name from Firestore) ───────────────────
                _isLoadingUser
                    ? const SizedBox(
                  height: 36,
                  child: Center(
                    child: LinearProgressIndicator(
                      color: Color(0xFF8E97FD),
                      backgroundColor: Color(0xFFE8EAFF),
                    ),
                  ),
                )
                    : Text(
                  "${_getGreeting()}, $_userName",
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "We Wish you have a good day",
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),

                const SizedBox(height: 30),

                // ── Main Action Cards ─────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _navigateToCourse(
                          "Basics Course",
                          "COURSE • 3-10 MIN",
                          const Color(0xFF8E97FD),
                          Icons.self_improvement,
                        ),
                        child: Container(
                          height: 200,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF8E97FD),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              const Align(
                                alignment: Alignment.topRight,
                                child: Icon(Icons.self_improvement,
                                    size: 60, color: Colors.white54),
                              ),
                              const Spacer(),
                              const Text("Basics",
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white)),
                              const Text("COURSE",
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.white70)),
                              const Spacer(),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text("3-10 MIN",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500)),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      foregroundColor: Colors.black,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(20)),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 0),
                                      minimumSize: const Size(60, 30),
                                    ),
                                    onPressed: () => _navigateToCourse(
                                      "Basics Course",
                                      "COURSE • 3-10 MIN",
                                      const Color(0xFF8E97FD),
                                      Icons.self_improvement,
                                    ),
                                    child: const Text("START",
                                        style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _navigateToCourse(
                          "Relaxation Music",
                          "MUSIC • 3-10 MIN",
                          const Color(0xFFFFC97E),
                          Icons.headphones,
                        ),
                        child: Container(
                          height: 200,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFC97E),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Align(
                                alignment: Alignment.topRight,
                                child: Icon(Icons.headphones,
                                    size: 60, color: Colors.black12),
                              ),
                              const Spacer(),
                              const Text("Relaxation",
                                  style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87)),
                              const Text("MUSIC",
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.black54)),
                              const Spacer(),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text("3-10 MIN",
                                      style: TextStyle(
                                          color: Colors.black87,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500)),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.black87,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                          BorderRadius.circular(20)),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 10, vertical: 0),
                                      minimumSize: const Size(60, 30),
                                    ),
                                    onPressed: () => _navigateToCourse(
                                      "Relaxation Music",
                                      "MUSIC • 3-10 MIN",
                                      const Color(0xFFFFC97E),
                                      Icons.headphones,
                                    ),
                                    child: const Text("START",
                                        style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // ── Daily Thought banner ──────────────────────────────────
                GestureDetector(
                  onTap: () => _navigateToCourse(
                    "Daily Thought Video",
                    "MEDITATION • 3-10 MIN",
                    const Color(0xFF333242),
                    Icons.play_circle_outline,
                  ),
                  child: Container(
                    height: 100,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF333242),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Text("Daily Thought",
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                            SizedBox(height: 8),
                            Text("MEDITATION • 3-10 MIN",
                                style: TextStyle(
                                    fontSize: 12, color: Colors.white70)),
                          ],
                        ),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(
                              color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.play_arrow,
                              color: Color(0xFF333242)),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // ── Recommended ───────────────────────────────────────────
                const Text(
                  "Recommended for you",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 180,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildRecommendCard("Focus", "MEDITATION • 3-10 MIN",
                          const Color(0xFF98E2D5), Icons.self_improvement_outlined),
                      const SizedBox(width: 15),
                      _buildRecommendCard("Happiness", "MEDITATION • 3-10 MIN",
                          const Color(0xFFFFDBA6), Icons.emoji_emotions_outlined),
                      const SizedBox(width: 15),
                      _buildRecommendCard("Focus", "MEDITATION • 3-10 MIN",
                          const Color(0xFF98E2D5), Icons.self_improvement_outlined),
                      const SizedBox(width: 15),
                      _buildRecommendCard("Rain", "NATURE • 3-10 MIN",
                          const Color(0xFF8E97FD), Icons.water_drop_outlined),
                      const SizedBox(width: 15),
                      _buildRecommendCard("Deep Sleep", "SLEEP • 3-10 MIN",
                          const Color(0xFF333242), Icons.nights_stay_outlined),
                      const SizedBox(width: 15),
                      _buildRecommendCard("Anxiety", "MEDITATION • 3-10 MIN",
                          const Color(0xFFFFC97E), Icons.psychology_outlined),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // ── Personalise ───────────────────────────────────────────
                const Text(
                  "Personalize Your Recommendations",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87),
                ),
                const SizedBox(height: 15),
                GestureDetector(
                  onTap: _showMoodBottomSheet,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 15, vertical: 15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: Colors.grey.shade300, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 45,
                          height: 45,
                          decoration: BoxDecoration(
                            color: const Color(0xFF8E97FD).withAlpha(51),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              selectedEmoji.isEmpty ? "🙂" : selectedEmoji,
                              style: const TextStyle(fontSize: 24),
                            ),
                          ),
                        ),
                        const SizedBox(width: 15),
                        const Expanded(
                          child: Text(
                            "How are you feeling?",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios,
                            color: Colors.black54, size: 18),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ─── Recommend Card ──────────────────────────────────────────────────────
  Widget _buildRecommendCard(
      String title, String subtitle, Color color, IconData icon) {
    return GestureDetector(
      onTap: () => _navigateToCourse(title, subtitle, color, icon),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 160,
            height: 110,
            decoration: BoxDecoration(
                color: color, borderRadius: BorderRadius.circular(20)),
            child: Center(
                child: Icon(icon, size: 60, color: Colors.black26)),
          ),
          const SizedBox(height: 10),
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87)),
          const SizedBox(height: 5),
          Text(subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}