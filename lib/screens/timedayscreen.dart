import 'package:flutter/material.dart';
import 'package:figma_project/services/firestore_service.dart';
import 'package:figma_project/screens/home.dart';

class TimeDayScreen extends StatefulWidget {
  const TimeDayScreen({super.key});

  @override
  State<TimeDayScreen> createState() => _TimeDayScreenState();
}

class _TimeDayScreenState extends State<TimeDayScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  int selectedHour = 11;
  int selectedMinute = 30;
  String period = "AM";

  List<String> days = ["SU", "M", "T", "W", "TH", "F", "S"];
  Set<int> selectedDays = {};

  /// 🔹 Convert time to readable format
  String _formatTime() {
    String minute = selectedMinute.toString().padLeft(2, '0');
    return "$selectedHour:$minute $period";
  }

  /// 🔹 Convert selected days to list
  List<String> _getSelectedDays() {
    return selectedDays.map((index) => days[index]).toList();
  }

  /// 🔥 SAVE TO FIREBASE
  Future<void> _saveSchedule() async {
    String time = _formatTime();
    List<String> selected = _getSelectedDays();

    if (selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select at least one day")),
      );
      return;
    }

    await _firestoreService.saveSchedule(
      time: time,
      days: selected,
    );

    /// Go to Home after saving
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const Home()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// TITLE
              const Text(
                "What time would you\nlike to meditate?",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              const Text(
                "Any time you can choose but we recommend morning.",
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 26),

              /// TIME PICKER
              Container(
                height: 210,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Row(
                  children: [
                    /// HOURS
                    Expanded(
                      child: ListWheelScrollView.useDelegate(
                        itemExtent: 40,
                        onSelectedItemChanged: (index) {
                          setState(() {
                            selectedHour = index + 1;
                          });
                        },
                        childDelegate: ListWheelChildBuilderDelegate(
                          childCount: 12,
                          builder: (context, index) {
                            int value = index + 1;
                            return Center(
                              child: Text(
                                value.toString(),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: selectedHour == value
                                      ? Colors.black
                                      : Colors.grey,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    /// MINUTES
                    Expanded(
                      child: ListWheelScrollView.useDelegate(
                        itemExtent: 40,
                        onSelectedItemChanged: (index) {
                          setState(() {
                            selectedMinute = index;
                          });
                        },
                        childDelegate: ListWheelChildBuilderDelegate(
                          childCount: 60,
                          builder: (context, index) {
                            return Center(
                              child: Text(
                                index.toString().padLeft(2, '0'),
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: selectedMinute == index
                                      ? Colors.black
                                      : Colors.grey,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    /// AM / PM
                    Expanded(
                      child: ListWheelScrollView(
                        itemExtent: 40,
                        onSelectedItemChanged: (index) {
                          setState(() {
                            period = index == 0 ? "AM" : "PM";
                          });
                        },
                        children: ["AM", "PM"]
                            .map(
                              (e) => Center(
                            child: Text(
                              e,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: period == e
                                    ? Colors.black
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        )
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              /// DAY TITLE
              const Text(
                "Which day would you\nlike to meditate?",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 15),

              const Text(
                "Pick at least one day.",
                style: TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 25),

              /// DAYS
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(days.length, (index) {
                  final isSelected = selectedDays.contains(index);

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          selectedDays.remove(index);
                        } else {
                          selectedDays.add(index);
                        }
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.black
                            : Colors.grey.shade200,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          days[index],
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),

              const Spacer(),

              /// SAVE BUTTON
              ElevatedButton(
                onPressed: _saveSchedule,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text("SAVE", style: TextStyle(color: Colors.white)),
              ),

              const SizedBox(height: 10),

              /// SKIP
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const Home()),
                    );
                  },
                  child: const Text("NO THANKS"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}