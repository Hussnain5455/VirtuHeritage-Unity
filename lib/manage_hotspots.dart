import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'services/firebase_service.dart';

class ManageHotspotsScreen extends StatefulWidget {
  const ManageHotspotsScreen({super.key});

  @override
  State<ManageHotspotsScreen> createState() => _ManageHotspotsScreenState();
}

class _ManageHotspotsScreenState extends State<ManageHotspotsScreen>
    with SingleTickerProviderStateMixin {
  final FirebaseService _firebaseService = FirebaseService();

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  String? _selectedMonumentId;
  String? _selectedMonumentName;

  // Heritage color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepMaroon = Color(0xFF800020);
  static const Color darkBg = Color(0xFF1a1a2e);
  static const Color cardBg = Color(0xFF16213e);
  static const Color accentBlue = Color(0xFF0f3460);

  // Hotspot type options
  static const List<Map<String, dynamic>> hotspotTypes = [
    {'value': 'info', 'label': 'Information', 'icon': Icons.info_outline, 'color': Color(0xFF4facfe)},
    {'value': 'audio', 'label': 'Audio Narration', 'icon': Icons.headphones, 'color': Color(0xFFf093fb)},
    {'value': 'video', 'label': 'Video', 'icon': Icons.videocam, 'color': Color(0xFFf5576c)},
    {'value': '3d', 'label': '3D Artifact', 'icon': Icons.view_in_ar, 'color': Color(0xFF38ef7d)},
    {'value': 'navigation', 'label': 'Navigation', 'icon': Icons.navigation, 'color': Color(0xFFfee140)},
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error : Icons.check_circle,
              color: Colors.white,
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? deepMaroon : const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showAddHotspotDialog({Map<String, dynamic>? existingData, String? hotspotId}) {
    final titleCtrl = TextEditingController(text: existingData?['title'] ?? '');
    final descCtrl = TextEditingController(text: existingData?['description'] ?? '');
    final posXCtrl = TextEditingController(text: (existingData?['positionX'] ?? 0.0).toString());
    final posYCtrl = TextEditingController(text: (existingData?['positionY'] ?? 0.0).toString());
    String selectedType = existingData?['type'] ?? 'info';
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: cardBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFfa709a), Color(0xFFfee140)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      hotspotId != null ? Icons.edit_location_alt : Icons.add_location_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      hotspotId != null ? 'Edit Hotspot' : 'Add New Hotspot',
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Monument name display
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: primaryGold.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: primaryGold.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.account_balance, color: primaryGold, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _selectedMonumentName ?? 'Unknown Monument',
                              style: const TextStyle(color: primaryGold, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Title
                    _buildDialogTextField(titleCtrl, 'Hotspot Title', 'e.g., Main Entrance', Icons.title),
                    const SizedBox(height: 12),

                    // Description
                    _buildDialogTextField(descCtrl, 'Description', 'What does this hotspot show?', Icons.description, maxLines: 3),
                    const SizedBox(height: 16),

                    // Type selector
                    const Text('Hotspot Type', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: hotspotTypes.map((type) {
                        final isSelected = selectedType == type['value'];
                        return GestureDetector(
                          onTap: () => setDialogState(() => selectedType = type['value']),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? (type['color'] as Color).withValues(alpha: 0.2) : darkBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isSelected ? type['color'] as Color : Colors.white24,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(type['icon'] as IconData, size: 16, color: isSelected ? type['color'] as Color : Colors.white54),
                                const SizedBox(width: 6),
                                Text(
                                  type['label'] as String,
                                  style: TextStyle(
                                    color: isSelected ? type['color'] as Color : Colors.white54,
                                    fontSize: 12,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Position fields
                    const Text('Position Coordinates', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _buildDialogTextField(posXCtrl, 'X Position', '0.0', Icons.swap_horiz, keyboardType: TextInputType.number)),
                        const SizedBox(width: 12),
                        Expanded(child: _buildDialogTextField(posYCtrl, 'Y Position', '0.0', Icons.swap_vert, keyboardType: TextInputType.number)),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : () => Navigator.pop(ctx),
                  child: Text('Cancel', style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
                ),
                ElevatedButton(
                  onPressed: isLoading
                      ? null
                      : () async {
                          if (titleCtrl.text.trim().isEmpty) {
                            _showSnackBar('Please enter a title', isError: true);
                            return;
                          }
                          setDialogState(() => isLoading = true);

                          Map<String, dynamic> result;
                          if (hotspotId != null) {
                            result = await _firebaseService.updateHotspot(
                              hotspotId: hotspotId,
                              title: titleCtrl.text.trim(),
                              description: descCtrl.text.trim(),
                              type: selectedType,
                              positionX: double.tryParse(posXCtrl.text) ?? 0.0,
                              positionY: double.tryParse(posYCtrl.text) ?? 0.0,
                            );
                          } else {
                            result = await _firebaseService.saveHotspot(
                              monumentId: _selectedMonumentId!,
                              title: titleCtrl.text.trim(),
                              description: descCtrl.text.trim(),
                              type: selectedType,
                              positionX: double.tryParse(posXCtrl.text) ?? 0.0,
                              positionY: double.tryParse(posYCtrl.text) ?? 0.0,
                            );
                          }

                          setDialogState(() => isLoading = false);
                          Navigator.pop(ctx);
                          _showSnackBar(result['message'], isError: !result['success']);
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold,
                    foregroundColor: darkBg,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(hotspotId != null ? 'Update' : 'Create'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeleteHotspot(String hotspotId, String title) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Color(0xFFf5576c), size: 28),
              SizedBox(width: 12),
              Text('Delete Hotspot', style: TextStyle(color: Colors.white, fontSize: 18)),
            ],
          ),
          content: Text(
            'Are you sure you want to delete "$title"? This action cannot be undone.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                final result = await _firebaseService.deleteHotspot(hotspotId);
                _showSnackBar(result['message'], isError: !result['success']);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFf5576c),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDialogTextField(
    TextEditingController controller,
    String label,
    String hint,
    IconData icon, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13),
        hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 13),
        prefixIcon: Icon(icon, color: primaryGold, size: 20),
        filled: true,
        fillColor: darkBg,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: primaryGold.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: primaryGold, width: 1.5),
        ),
      ),
    );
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
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: _selectedMonumentId == null
                        ? _buildMonumentSelector()
                        : _buildHotspotsList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _selectedMonumentId != null
          ? FloatingActionButton.extended(
              onPressed: () => _showAddHotspotDialog(),
              backgroundColor: primaryGold,
              foregroundColor: darkBg,
              icon: const Icon(Icons.add_location),
              label: const Text('Add Hotspot', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          : null,
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (_selectedMonumentId != null) {
                setState(() {
                  _selectedMonumentId = null;
                  _selectedMonumentName = null;
                });
              } else {
                Navigator.pop(context);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryGold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: primaryGold.withValues(alpha: 0.3)),
              ),
              child: const Icon(Icons.arrow_back_ios_new, color: primaryGold, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Manage Hotspots",
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                ),
                if (_selectedMonumentName != null)
                  Text(
                    _selectedMonumentName!,
                    style: TextStyle(color: primaryGold.withValues(alpha: 0.8), fontSize: 13),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFfa709a), Color(0xFFfee140)]),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.location_on, color: Colors.white, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildMonumentSelector() {
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primaryGold.withValues(alpha: 0.2), cardBg],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: primaryGold.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFfa709a), Color(0xFFfee140)]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.touch_app, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Select a Monument",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Choose a monument to manage its interactive hotspots",
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Monuments list
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: _firebaseService.getMonumentsStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: primaryGold));
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.account_balance, size: 64, color: Colors.white.withValues(alpha: 0.3)),
                      const SizedBox(height: 16),
                      Text(
                        'No monuments found',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add monuments first from the dashboard',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 13),
                      ),
                    ],
                  ),
                );
              }

              final monuments = snapshot.data!.docs;
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: monuments.length,
                itemBuilder: (context, index) {
                  final data = monuments[index].data() as Map<String, dynamic>;
                  final id = monuments[index].id;
                  final name = data['name'] ?? 'Unnamed Monument';

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedMonumentId = id;
                        _selectedMonumentName = name;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: primaryGold.withValues(alpha: 0.2)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFFfa709a), Color(0xFFfee140)]),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.account_balance, color: Colors.white, size: 24),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  (data['description'] ?? 'No description').toString().length > 60
                                      ? '${data['description'].toString().substring(0, 60)}...'
                                      : data['description'] ?? 'No description',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.5),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right, color: primaryGold.withValues(alpha: 0.6)),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHotspotsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firebaseService.getHotspotsForMonumentStream(_selectedMonumentId!),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: primaryGold));
        }

        final hotspots = snapshot.data?.docs ?? [];

        if (hotspots.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: primaryGold.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.location_off, size: 64, color: primaryGold.withValues(alpha: 0.5)),
                ),
                const SizedBox(height: 20),
                Text(
                  'No hotspots yet',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add interactive hotspots to this monument',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 14),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: hotspots.length,
          itemBuilder: (context, index) {
            final data = hotspots[index].data() as Map<String, dynamic>;
            final id = hotspots[index].id;
            final typeInfo = hotspotTypes.firstWhere(
              (t) => t['value'] == data['type'],
              orElse: () => hotspotTypes[0],
            );
            final isActive = data['isActive'] ?? true;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isActive ? (typeInfo['color'] as Color).withValues(alpha: 0.3) : Colors.white12,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Main content
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Type icon
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: (typeInfo['color'] as Color).withValues(alpha: isActive ? 0.2 : 0.05),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            typeInfo['icon'] as IconData,
                            color: isActive ? typeInfo['color'] as Color : Colors.white24,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        // Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      data['title'] ?? 'Untitled',
                                      style: TextStyle(
                                        color: isActive ? Colors.white : Colors.white38,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  // Active toggle
                                  Transform.scale(
                                    scale: 0.8,
                                    child: Switch(
                                      value: isActive,
                                      onChanged: (value) async {
                                        await _firebaseService.toggleHotspotActive(id, value);
                                      },
                                      activeColor: primaryGold,
                                      inactiveThumbColor: Colors.white30,
                                    ),
                                  ),
                                ],
                              ),
                              if (data['description'] != null && data['description'].toString().isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    data['description'],
                                    style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 13),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              const SizedBox(height: 8),
                              // Meta info
                              Row(
                                children: [
                                  _buildInfoChip(typeInfo['label'] as String, typeInfo['color'] as Color),
                                  const SizedBox(width: 8),
                                  _buildInfoChip(
                                    'X: ${(data['positionX'] ?? 0).toStringAsFixed(1)}, Y: ${(data['positionY'] ?? 0).toStringAsFixed(1)}',
                                    Colors.white38,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Action buttons
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: darkBg.withValues(alpha: 0.5),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () => _showAddHotspotDialog(existingData: data, hotspotId: id),
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text('Edit', style: TextStyle(fontSize: 13)),
                          style: TextButton.styleFrom(foregroundColor: primaryGold),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () => _confirmDeleteHotspot(id, data['title'] ?? 'Untitled'),
                          icon: const Icon(Icons.delete_outline, size: 16),
                          label: const Text('Delete', style: TextStyle(fontSize: 13)),
                          style: TextButton.styleFrom(foregroundColor: const Color(0xFFf5576c)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildInfoChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w600),
      ),
    );
  }
}
