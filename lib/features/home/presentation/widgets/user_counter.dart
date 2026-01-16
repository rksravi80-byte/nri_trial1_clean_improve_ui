import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserCounter extends StatelessWidget {
  const UserCounter({super.key});

  Future<int> _getUserCount() async {
    final supabase = Supabase.instance.client;
    final response = await supabase.from('profiles').select('id');
    return response.length;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<int>(
      future: _getUserCount(),
      builder: (context, snapshot) {
        final count = snapshot.data ?? 0;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          width: double.infinity,
          height: 160,
          decoration: BoxDecoration(
            color: const Color(0xFF2E7D32), // Custom official green
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.green.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            children: [
              // 🌊 WATERMARK ICON (Background Decoration)
              Positioned(
                right: -20,
                bottom: -20,
                child: Icon(
                  Icons.volunteer_activism, // Hand holding heart
                  size: 150,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),

              // 📄 CONTENT
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ROW 1: TAG & COUNT
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "LIVE COMMUNITY",
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.8),
                                fontSize: 11,
                                letterSpacing: 1.2,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const SizedBox(
                              width: 180, // Constrain text width
                              child: Text(
                                "Registered Volunteers",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22, // Larger
                                  fontWeight: FontWeight.bold,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          "$count",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 50, // Huge count
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const Spacer(),

                    // ROW 2: FOOTER
                    Row(
                      children: [
                        Icon(Icons.group_add,
                            color: Colors.white.withOpacity(0.9), size: 18),
                        const SizedBox(width: 8),
                        Text(
                          "Growing every day",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
