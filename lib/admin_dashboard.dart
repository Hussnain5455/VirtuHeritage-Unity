import 'package:flutter/material.dart';
import 'seed_data.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  // Heritage color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepMaroon = Color(0xFF800020);
  static const Color darkBg = Color(0xFF1a1a2e);
  static const Color cardBg = Color(0xFF16213e);
  static const Color accentBlue = Color(0xFF0f3460);

  bool _seeded = false;

  @override
  void initState() {
    super.initState();
    _runSeeder();
  }

  Future<void> _runSeeder() async {
    if (_seeded) return;
    _seeded = true;
    try {
      final seeder = DataSeeder();
      final result = await seeder.seedAllData();
      print('[Dashboard] Seed result: ${result['message']}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  result['success'] ? Icons.check_circle : Icons.error,
                  color: Colors.white,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(result['message'])),
              ],
            ),
            backgroundColor: result['success'] ? const Color(0xFF2E7D32) : deepMaroon,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('[Dashboard] Seeder error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [darkBg, cardBg, accentBlue],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: 25),

                // Section Title
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 24,
                      decoration: BoxDecoration(
                        color: primaryGold,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Management Console",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Grid of action cards
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.0,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                    _buildActionCard(
                      icon: Icons.account_balance,
                      title: "Manage\nMonuments",
                      subtitle: "Add & Edit Sites",
                      gradientColors: [const Color(0xFF11998e), const Color(0xFF38ef7d)],
                      onTap: () => Navigator.pushNamed(context, "/managemonuments"),
                    ),
                    _buildActionCard(
                      icon: Icons.quiz_outlined,
                      title: "Manage\nQuiz",
                      subtitle: "Create Questions",
                      gradientColors: [const Color(0xFFf093fb), const Color(0xFFf5576c)],
                      onTap: () => Navigator.pushNamed(context, "/managequiz"),
                    ),
                    _buildActionCard(
                      icon: Icons.cloud_upload_outlined,
                      title: "Upload\nMedia",
                      subtitle: "Add Panoramas",
                      gradientColors: [const Color(0xFF4facfe), const Color(0xFF00f2fe)],
                      onTap: () => Navigator.pushNamed(context, "/uploadMedia"),
                    ),
                    _buildActionCard(
                      icon: Icons.location_on,
                      title: "Manage\nHotspots",
                      subtitle: "Interactive Points",
                      gradientColors: [const Color(0xFFfa709a), const Color(0xFFfee140)],
                      onTap: () => Navigator.pushNamed(context, "/managehotspots"),
                    ),
                    _buildActionCard(
                      icon: Icons.publish,
                      title: "Publish/\nUnpublish",
                      subtitle: "Content Status",
                      gradientColors: [const Color(0xFF667eea), const Color(0xFF764ba2)],
                      onTap: () => Navigator.pushNamed(context, "/publishcontent"),
                    ),
                    _buildActionCard(
                      icon: Icons.settings,
                      title: "Admin\nSettings",
                      subtitle: "App Configuration",
                      gradientColors: [const Color(0xFFf5af19), const Color(0xFFf12711)],
                      onTap: () => Navigator.pushNamed(context, "/adminsettings"),
                    ),
                  ],
                ),

                const SizedBox(height: 25),

                // Featured Heritage Sites Section
                Row(
                  children: [
                    Container(
                      width: 4,
                      height: 24,
                      decoration: BoxDecoration(
                        color: primaryGold,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      "Featured Heritage Sites",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 15),

                // Heritage sites cards
                SizedBox(
                  height: 140,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _buildHeritageCard(
                        "Badshahi Masjid",
                        "Lahore",
                        Icons.mosque,
                        const Color(0xFFD4AF37),
                      ),
                      _buildHeritageCard(
                        "Lahore Fort",
                        "Lahore",
                        Icons.castle,
                        const Color(0xFF800020),
                      ),
                      _buildHeritageCard(
                        "Shalimar Gardens",
                        "Lahore",
                        Icons.park,
                        const Color(0xFF2E7D32),
                      ),
                      _buildHeritageCard(
                        "Minar-e-Pakistan",
                        "Lahore",
                        Icons.account_balance,
                        const Color(0xFF1565C0),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Footer
                Center(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.mosque, color: primaryGold.withValues(alpha: 0.5), size: 16),
                          const SizedBox(width: 8),
                          Text(
                            "Preserving Pakistan's Heritage",
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 12,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.mosque, color: primaryGold.withValues(alpha: 0.5), size: 16),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primaryGold.withValues(alpha: 0.2),
            cardBg,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryGold.withValues(alpha: 0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: primaryGold, width: 2),
            ),
            child: CircleAvatar(
              radius: 30,
              backgroundColor: primaryGold,
              child: const Icon(
                Icons.admin_panel_settings,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Welcome, Admin",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Manage VirtuHeritage Content",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.pushReplacementNamed(context, "/signin");
            },
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: deepMaroon.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.logout, color: Colors.white70, size: 22),
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.info_outline, color: Colors.white),
            const SizedBox(width: 10),
            Text('$feature - Coming Soon!'),
          ],
        ),
        backgroundColor: primaryGold,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: primaryGold.withValues(alpha: 0.2), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Gradient accent
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: gradientColors),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(20),
                    bottomLeft: Radius.circular(60),
                  ),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: gradientColors),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: gradientColors[0].withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(icon, size: 28, color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeritageCard(String name, String location, IconData icon, Color color) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 1),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -20,
            right: -20,
            child: Icon(
              icon,
              size: 80,
              color: color.withValues(alpha: 0.1),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(icon, color: color, size: 30),
                const SizedBox(height: 10),
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.location_on, color: color.withValues(alpha: 0.7), size: 12),
                    const SizedBox(width: 4),
                    Text(
                      location,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 11,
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
  }
}