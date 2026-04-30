import 'package:flutter/material.dart';
import 'package:figma_project/screens/session_player.dart';

class CourseDetailsPage extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color themeColor;
  final IconData headerIcon;

  const CourseDetailsPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.themeColor,
    required this.headerIcon,
  });

  @override
  Widget build(BuildContext context) {
    // Generate some contextual mock data based on the title
    List<String> sessions = [
      "Introduction to $title",
      "Deep Dive into $title",
      "Applying it in daily life",
      "Mastering $title",
      "Reflecting on the Journey"
    ];

    String description = "Discover the power of $title with this expertly guided series. Perfect for everyone, this course is designed to help you unlock a deeper sense of peace, clarity, and relaxation everyday.";

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Image/Color Area
            Container(
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(
                color: themeColor,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Back button and top action icons
                    Padding(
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
                                  color: Colors.black.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.favorite_border, color: Colors.white),
                              ),
                              const SizedBox(width: 15),
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.download, color: Colors.white),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                    const Spacer(),
                    
                    // Large Center Icon matching the theme
                    Center(
                      child: Icon(headerIcon, size: 100, color: Colors.white.withOpacity(0.5)),
                    ),
                    
                    const Spacer(),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Content Area below the header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title.replaceAll("Recommended: ", ""), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 8),
                  Text(subtitle.toUpperCase(), style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
                  
                  const SizedBox(height: 25),
                  
                  Text(
                    description,
                    style: const TextStyle(fontSize: 16, color: Colors.black54, height: 1.5),
                  ),

                  const SizedBox(height: 35),
                  
                  // Statistics metrics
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
                          Text("1.2m Listening", style: TextStyle(fontSize: 14, color: Colors.black54, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  const Text("Course Sessions", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
                  const SizedBox(height: 20),

                  // Dynamic list of sessions
                  ListView.builder(
                    padding: EdgeInsets.zero,
                    physics: const NeverScrollableScrollPhysics(), // allow SingleChildScrollView to scroll
                    shrinkWrap: true,
                    itemCount: sessions.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 15.0),
                        child: ListTile(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => SessionPlayerPage(
                                  sessionTitle: sessions[index],
                                  courseTitle: title,
                                  themeColor: themeColor,
                                ),
                              ),
                            );
                          },
                          contentPadding: EdgeInsets.zero,
                          leading: Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              // Darken themeColor slightly or use generic blue, since themeColor could be very light
                              color: themeColor == const Color(0xFFFFDBA6) ? Colors.orangeAccent : themeColor.withAlpha(200),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.play_arrow, color: Colors.white),
                          ),
                          title: Text(sessions[index], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
                          subtitle: Text("Session ${index + 1} • 5-10 MIN", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                          trailing: Icon(Icons.more_horiz, color: Colors.grey.shade400),
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 40),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
