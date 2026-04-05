import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'services/firebase_service.dart';

class PublishContentScreen extends StatefulWidget {
  const PublishContentScreen({super.key});

  @override
  State<PublishContentScreen> createState() => _PublishContentScreenState();
}

class _PublishContentScreenState extends State<PublishContentScreen>
    with SingleTickerProviderStateMixin {
  final FirebaseService _firebaseService = FirebaseService();

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Filter
  String _filter = 'all'; // 'all', 'published', 'unpublished'
  final Set<String> _selectedIds = {};
  bool _isSelectMode = false;
  bool _isBulkLoading = false;

  // Heritage color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepMaroon = Color(0xFF800020);
  static const Color darkBg = Color(0xFF1a1a2e);
  static const Color cardBg = Color(0xFF16213e);
  static const Color accentBlue = Color(0xFF0f3460);
  static const Color publishedGreen = Color(0xFF2E7D32);
  static const Color unpublishedRed = Color(0xFFf5576c);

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
            Icon(isError ? Icons.error : Icons.check_circle, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isError ? deepMaroon : publishedGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _togglePublish(String monumentId, bool currentStatus) async {
    final result = await _firebaseService.toggleMonumentPublishStatus(monumentId, !currentStatus);
    _showSnackBar(result['message'], isError: !result['success']);
  }

  Future<void> _bulkAction(bool publish) async {
    if (_selectedIds.isEmpty) {
      _showSnackBar('No items selected', isError: true);
      return;
    }

    setState(() => _isBulkLoading = true);
    final result = await _firebaseService.bulkTogglePublishStatus(
      _selectedIds.toList(),
      publish,
    );
    setState(() {
      _isBulkLoading = false;
      _selectedIds.clear();
      _isSelectMode = false;
    });
    _showSnackBar(result['message'], isError: !result['success']);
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
                    child: Column(
                      children: [
                        _buildHeaderCard(),
                        const SizedBox(height: 12),
                        _buildFilterBar(),
                        const SizedBox(height: 8),
                        if (_isSelectMode) _buildBulkActionBar(),
                        Expanded(child: _buildContentList()),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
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
          const Expanded(
            child: Text(
              "Publish / Unpublish",
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          // Select mode toggle
          GestureDetector(
            onTap: () {
              setState(() {
                _isSelectMode = !_isSelectMode;
                if (!_isSelectMode) _selectedIds.clear();
              });
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _isSelectMode ? primaryGold.withValues(alpha: 0.3) : primaryGold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _isSelectMode ? primaryGold : primaryGold.withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                _isSelectMode ? Icons.checklist : Icons.checklist_rtl,
                color: primaryGold,
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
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
                gradient: const LinearGradient(colors: [Color(0xFF667eea), Color(0xFF764ba2)]),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.publish, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Content Status Manager",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Control which monument content is visible to app users",
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _buildFilterChip('All', 'all', Icons.list),
          const SizedBox(width: 10),
          _buildFilterChip('Published', 'published', Icons.visibility),
          const SizedBox(width: 10),
          _buildFilterChip('Hidden', 'unpublished', Icons.visibility_off),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value, IconData icon) {
    final isSelected = _filter == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _filter = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? primaryGold.withValues(alpha: 0.2) : cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? primaryGold : Colors.white12,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: isSelected ? primaryGold : Colors.white38),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? primaryGold : Colors.white38,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBulkActionBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: primaryGold.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: primaryGold.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Text(
              '${_selectedIds.length} selected',
              style: const TextStyle(color: primaryGold, fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const Spacer(),
            if (_isBulkLoading)
              const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: primaryGold),
              )
            else ...[
              _buildBulkButton('Publish All', Icons.visibility, publishedGreen, () => _bulkAction(true)),
              const SizedBox(width: 8),
              _buildBulkButton('Hide All', Icons.visibility_off, unpublishedRed, () => _bulkAction(false)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBulkButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildContentList() {
    return StreamBuilder<QuerySnapshot>(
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
                Icon(Icons.inbox, size: 64, color: Colors.white.withValues(alpha: 0.3)),
                const SizedBox(height: 16),
                Text(
                  'No content available',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  'Add monuments to manage their publish status',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 13),
                ),
              ],
            ),
          );
        }

        List<QueryDocumentSnapshot> docs = snapshot.data!.docs;

        // Apply filters
        if (_filter == 'published') {
          docs = docs.where((d) => (d.data() as Map<String, dynamic>)['isPublished'] == true).toList();
        } else if (_filter == 'unpublished') {
          docs = docs.where((d) => (d.data() as Map<String, dynamic>)['isPublished'] != true).toList();
        }

        if (docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.filter_list_off, size: 48, color: Colors.white.withValues(alpha: 0.3)),
                const SizedBox(height: 12),
                Text(
                  'No items match this filter',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
                ),
              ],
            ),
          );
        }

        // Stats
        int publishedCount = snapshot.data!.docs.where((d) => (d.data() as Map<String, dynamic>)['isPublished'] == true).length;
        int totalCount = snapshot.data!.docs.length;

        return Column(
          children: [
            // Stats bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  _buildStatBadge('$totalCount Total', Colors.white38),
                  const SizedBox(width: 8),
                  _buildStatBadge('$publishedCount Live', publishedGreen),
                  const SizedBox(width: 8),
                  _buildStatBadge('${totalCount - publishedCount} Hidden', unpublishedRed),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final id = docs[index].id;
                  final name = data['name'] ?? 'Unnamed';
                  final description = data['description'] ?? '';
                  final isPublished = data['isPublished'] == true;
                  final isSelected = _selectedIds.contains(id);

                  return GestureDetector(
                    onTap: _isSelectMode
                        ? () {
                            setState(() {
                              if (isSelected) {
                                _selectedIds.remove(id);
                              } else {
                                _selectedIds.add(id);
                              }
                            });
                          }
                        : null,
                    onLongPress: () {
                      if (!_isSelectMode) {
                        setState(() {
                          _isSelectMode = true;
                          _selectedIds.add(id);
                        });
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isSelected ? primaryGold.withValues(alpha: 0.1) : cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? primaryGold
                              : isPublished
                                  ? publishedGreen.withValues(alpha: 0.3)
                                  : Colors.white12,
                          width: isSelected ? 2 : 1,
                        ),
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
                          // Checkbox or status indicator
                          if (_isSelectMode)
                            Container(
                              margin: const EdgeInsets.only(right: 12),
                              child: Icon(
                                isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                                color: isSelected ? primaryGold : Colors.white30,
                                size: 24,
                              ),
                            ),

                          // Status indicator dot
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isPublished ? publishedGreen : unpublishedRed,
                              boxShadow: [
                                BoxShadow(
                                  color: (isPublished ? publishedGreen : unpublishedRed).withValues(alpha: 0.5),
                                  blurRadius: 6,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Content info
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
                                if (description.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      description.length > 60 ? '${description.substring(0, 60)}...' : description,
                                      style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: (isPublished ? publishedGreen : unpublishedRed).withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    isPublished ? '● Published' : '● Hidden from users',
                                    style: TextStyle(
                                      color: isPublished ? publishedGreen : unpublishedRed,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Toggle button
                          if (!_isSelectMode)
                            GestureDetector(
                              onTap: () => _togglePublish(id, isPublished),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isPublished
                                      ? unpublishedRed.withValues(alpha: 0.15)
                                      : publishedGreen.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isPublished
                                        ? unpublishedRed.withValues(alpha: 0.5)
                                        : publishedGreen.withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isPublished ? Icons.visibility_off : Icons.visibility,
                                      size: 16,
                                      color: isPublished ? unpublishedRed : publishedGreen,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      isPublished ? 'Hide' : 'Publish',
                                      style: TextStyle(
                                        color: isPublished ? unpublishedRed : publishedGreen,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
