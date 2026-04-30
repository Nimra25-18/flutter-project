import 'package:flutter/material.dart';
import 'package:figma_project/screens/sleep.dart';
import 'package:figma_project/screens/profile.dart';
import 'package:figma_project/screens/home.dart';
import 'package:figma_project/screens/course_details.dart';
import 'package:figma_project/services/firestore_service.dart';

class Mediate extends StatefulWidget {
  const Mediate({super.key});

  @override
  State<Mediate> createState() => _MediateState();
}

class _MediateState extends State<Mediate> {
  final FirestoreService _store = FirestoreService();

  String selectedCategory = "All";
  List<String> _userFavorites = [];
  bool _loadingFavorites = false;

  final List<Map<String, dynamic>> categories = [
    {"name": "All",     "icon": Icons.grid_view,                  "activeColor": const Color(0xFF8E97FD)},
    {"name": "My",      "icon": Icons.favorite_border,            "activeColor": const Color(0xFFFF6B8A)},
    {"name": "Anxious", "icon": Icons.sentiment_dissatisfied,     "activeColor": const Color(0xFFFFC97E)},
    {"name": "Sleep",   "icon": Icons.bedtime_outlined,           "activeColor": const Color(0xFF333242)},
    {"name": "Kids",    "icon": Icons.child_care_outlined,        "activeColor": const Color(0xFF98E2D5)},
    {"name": "Relax",   "icon": Icons.spa_outlined,               "activeColor": const Color(0xFFC0A3E5)},
    {"name": "Focus",   "icon": Icons.center_focus_strong_outlined,"activeColor": const Color(0xFF64B5F6)},
  ];

  final List<Map<String, dynamic>> allCards = [
    {
      "title": "7 Days of Calm",
      "category": "All",
      "height": 210.0,
      "colors": [const Color(0xFF8E97FD), const Color(0xFF5A66D4)],
      "icon": Icons.cloud_outlined,
    },
    {
      "title": "Anxiety Release",
      "category": "Anxious",
      "height": 160.0,
      "colors": [const Color(0xFFFFC97E), const Color(0xFFE29B42)],
      "icon": Icons.park_outlined,
    },
    {
      "title": "Morning Wakeup",
      "category": "All",
      "height": 160.0,
      "colors": [const Color(0xFFABE5A1), const Color(0xFF67B55D)],
      "icon": Icons.wb_sunny_outlined,
    },
    {
      "title": "Deep Sleep",
      "category": "Sleep",
      "height": 180.0,
      "colors": [const Color(0xFF333242), const Color(0xFF1F1E2A)],
      "icon": Icons.dark_mode_outlined,
    },
    {
      "title": "Kids Dream",
      "category": "Kids",
      "height": 160.0,
      "colors": [const Color(0xFF98E2D5), const Color(0xFF5ABCAE)],
      "icon": Icons.toys_outlined,
    },
    {
      "title": "Relaxing Sounds",
      "category": "Relax",
      "height": 190.0,
      "colors": [const Color(0xFFC0A3E5), const Color(0xFF8E6ABD)],
      "icon": Icons.waves,
    },
    {
      "title": "Focus Session",
      "category": "Focus",
      "height": 160.0,
      "colors": [const Color(0xFF64B5F6), const Color(0xFF1976D2)],
      "icon": Icons.psychology,
    },
    {
      "title": "Quick Calm",
      "category": "Anxious",
      "height": 180.0,
      "colors": [const Color(0xFFFFAB91), const Color(0xFFD87858)],
      "icon": Icons.self_improvement,
    },
    {
      "title": "Bedtime Story",
      "category": "Sleep",
      "height": 160.0,
      "colors": [const Color(0xFFBCAAA4), const Color(0xFF8D6E63)],
      "icon": Icons.menu_book,
    },
    {
      "title": "Daily Calm",
      "category": "Relax",
      "height": 170.0,
      "colors": [const Color(0xFFF1D4CD), const Color(0xFFF5B888)],
      "icon": Icons.play_circle_outline,
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  /// Loads the user's favorites from Firestore.
  /// Called on init and whenever user taps the "My" tab.
  Future<void> _loadFavorites() async {
    setState(() => _loadingFavorites = true);
    try {
      final favs = await _store.getFavorites();
      if (mounted) setState(() => _userFavorites = favs);
    } catch (_) {
      // silently fail
    } finally {
      if (mounted) setState(() => _loadingFavorites = false);
    }
  }

  /// Toggle favorite for a card and refresh the list
  Future<void> _toggleFavorite(String title) async {
    if (_userFavorites.contains(title)) {
      await _store.removeFavorite(title);
      setState(() => _userFavorites.remove(title));
    } else {
      await _store.addFavorite(title);
      setState(() => _userFavorites.add(title));
    }
  }

  /// Returns the color for a card by its title (for the My tab display)
  Map<String, dynamic>? _getCardData(String title) {
    try {
      return allCards.firstWhere((c) => c["title"] == title);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Build the filtered list
    List<Map<String, dynamic>> filteredCards;

    if (selectedCategory == "My") {
      // Show cards from allCards that are in user favorites
      // Plus show any favorited items that aren't in allCards as generic cards
      filteredCards = [];
      for (final fav in _userFavorites) {
        final card = _getCardData(fav);
        if (card != null) {
          filteredCards.add(card);
        } else {
          // Favorited from another screen (e.g. course details) — show as generic
          filteredCards.add({
            "title": fav,
            "category": "My",
            "height": 160.0,
            "colors": [const Color(0xFF8E97FD), const Color(0xFF5A66D4)],
            "icon": Icons.bookmark,
          });
        }
      }
    } else if (selectedCategory == "All") {
      filteredCards = allCards;
    } else {
      filteredCards = allCards
          .where((c) => c["category"] == selectedCategory)
          .toList();
    }

    // Split into 2-column staggered layout
    List<Map<String, dynamic>> leftColumn  = [];
    List<Map<String, dynamic>> rightColumn = [];
    for (int i = 0; i < filteredCards.length; i++) {
      if (i % 2 == 0) {
        leftColumn.add(filteredCards[i]);
      } else {
        rightColumn.add(filteredCards[i]);
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const Home()),
                    (route) => false);
          } else if (index == 1) {
            Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SleepPage()));
          } else if (index == 4) {
            Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ProfilePage()));
          }
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF8E97FD),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled),         label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.bedtime_outlined),    label: "Sleep"),
          BottomNavigationBarItem(icon: Icon(Icons.self_improvement),    label: "Meditate"),
          BottomNavigationBarItem(icon: Icon(Icons.music_note_outlined), label: "Music"),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline),      label: "Profile"),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                const Text("Meditate",
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87)),
                const SizedBox(height: 15),
                const Text(
                  "we can learn how to recognize when our minds\nare doing their normal everyday acrobatics.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey, height: 1.4),
                ),
                const SizedBox(height: 30),

                // ── Category Tabs ───────────────────────────────────────────
                SizedBox(
                  height: 90,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final bool isSelected = selectedCategory == cat["name"];

                      return GestureDetector(
                        onTap: () {
                          setState(() => selectedCategory = cat["name"]);
                          // Reload favorites when switching to My tab
                          if (cat["name"] == "My") _loadFavorites();
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(right: 15.0),
                          child: Column(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? cat["activeColor"]
                                      : const Color(0xFFA0A3B1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Icon(cat["icon"],
                                    color: Colors.white, size: 28),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                cat["name"],
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? Colors.black87
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 25),

                // ── Daily Calm Banner ───────────────────────────────────────
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CourseDetailsPage(
                          title: "Daily Calm",
                          subtitle: "PAUSE PRACTICE • 10 MIN",
                          themeColor: Color(0xFFF5B888),
                          headerIcon: Icons.play_circle_outline,
                        ),
                      ),
                    ).then((_) => _loadFavorites()); // refresh on return
                  },
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFF1D4CD), Color(0xFFF5B888)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text("Daily Calm",
                                style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87)),
                            SizedBox(height: 8),
                            Text("APR 30 • PAUSE PRACTICE",
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black54,
                                    letterSpacing: 1.0)),
                          ],
                        ),
                        Container(
                          width: 45,
                          height: 45,
                          decoration: const BoxDecoration(
                            color: Color(0xFF333242),
                            shape: BoxShape.circle,
                          ),
                          child:
                          const Icon(Icons.play_arrow, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // ── Grid ────────────────────────────────────────────────────
                if (selectedCategory == "My" && _loadingFavorites)
                  const Padding(
                    padding: EdgeInsets.all(40.0),
                    child: CircularProgressIndicator(color: Color(0xFF8E97FD)),
                  )
                else if (filteredCards.isEmpty)
                  _buildEmptyState()
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children:
                          leftColumn.map((c) => _buildCard(c)).toList(),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          children:
                          rightColumn.map((c) => _buildCard(c)).toList(),
                        ),
                      ),
                    ],
                  ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Empty state for My tab ──────────────────────────────────────────────
  Widget _buildEmptyState() {
    if (selectedCategory == "My") {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 50.0),
        child: Column(
          children: [
            Icon(Icons.favorite_border,
                size: 70, color: Colors.grey.shade300),
            const SizedBox(height: 20),
            const Text(
              "No favorites yet",
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54),
            ),
            const SizedBox(height: 10),
            const Text(
              "Tap the ♡ icon on any course\nor session to save it here.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(40.0),
      child: Text("No items available.",
          style: TextStyle(color: Colors.grey)),
    );
  }

  // ── Card widget ─────────────────────────────────────────────────────────
  Widget _buildCard(Map<String, dynamic> card) {
    final isFav = _userFavorites.contains(card["title"]);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CourseDetailsPage(
              title: card["title"],
              subtitle:
              "${card["category"].toString().toUpperCase()} • 3-10 MIN",
              themeColor: card["colors"][0],
              headerIcon: card["icon"],
            ),
          ),
        ).then((_) => _loadFavorites()); // refresh when returning
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        height: card["height"],
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: card["colors"],
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            // Background icon
            Positioned(
              top: -20,
              right: -20,
              child: Icon(card["icon"],
                  size: 100, color: Colors.white.withOpacity(0.2)),
            ),
            // Favorite button (top-left)
            Positioned(
              top: 10,
              right: 10,
              child: GestureDetector(
                onTap: () => _toggleFavorite(card["title"]),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.pinkAccent : Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
            // Title
            Positioned(
              bottom: 20,
              left: 15,
              right: 15,
              child: Text(
                card["title"],
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
