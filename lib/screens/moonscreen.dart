import 'package:figma_project/screens/timedayscreen.dart';
import 'package:figma_project/services/firestore_service.dart';
import 'package:flutter/material.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  int selectedIndex = -1;
  bool isLoading = false;

  final List<Map<String, dynamic>> items = [
    {"title": "Reduce Stress", "color": Colors.blue, "image": "assets/images/reducestress.png"},
    {"title": "Improve Performance", "color": Colors.red, "image": "assets/images/improve.png"},
    {"title": "Increase Happiness", "color": Colors.orange, "image": "assets/images/increase.png"},
    {"title": "Reduce Anxiety", "color": Colors.amber, "image": "assets/images/reduce.png"},
    {"title": "Personal Growth", "color": Colors.green, "image": "assets/images/personal.png"},
    {"title": "Better Sleep", "color": Colors.indigo, "image": "assets/images/better.png"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// Background
          Positioned.fill(
            child: Image.asset(
              "assets/images/Union.png",
              fit: BoxFit.cover,
            ),
          ),

          /// Main Content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),

                const Text(
                  "What Brings you",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const Text(
                  "to Silent Moon?",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                const Text(
                  "choose a topic to focus on:",
                  style: TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 20),

                /// Grid
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: items.length,
                    gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.9,
                    ),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final isSelected = selectedIndex == index;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedIndex = index;
                          });
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: item["color"],
                            borderRadius: BorderRadius.circular(20),
                            border: isSelected
                                ? Border.all(color: Colors.black, width: 3)
                                : null,
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Image.asset(
                                item["image"],
                                height: 130,
                              ),
                              const Spacer(),
                              Text(
                                item["title"],
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                /// Continue Button
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton(
                    onPressed: selectedIndex == -1 || isLoading
                        ? null
                        : () async {
                      setState(() => isLoading = true);

                      String selectedMood =
                      items[selectedIndex]["title"];

                      await FirestoreService()
                          .saveMood(selectedMood);

                      setState(() => isLoading = false);

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                          const TimeDayScreen(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      minimumSize: const Size(double.infinity, 60),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                        : const Text(
                      "CONTINUE",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}