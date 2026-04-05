import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'services/firebase_service.dart';

class ManageQuizScreen extends StatefulWidget {
  const ManageQuizScreen({super.key});

  @override
  State<ManageQuizScreen> createState() => _ManageQuizScreenState();
}

class _ManageQuizScreenState extends State<ManageQuizScreen>
    with SingleTickerProviderStateMixin {
  final FirebaseService _firebaseService = FirebaseService();

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Heritage color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepMaroon = Color(0xFF800020);
  static const Color darkBg = Color(0xFF1a1a2e);
  static const Color cardBg = Color(0xFF16213e);
  static const Color accentBlue = Color(0xFF0f3460);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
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

  // ===== SECTION MANAGEMENT =====

  void _showCreateSectionDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryGold.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.add_location_alt, color: primaryGold, size: 24),
            ),
            const SizedBox(width: 12),
            const Text(
              'New Monument Section',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Create a section to organize quizzes for a specific monument.',
              style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: controller,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Monument Name',
                labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
                hintText: 'e.g. Faisal Mosque',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                prefixIcon: const Icon(Icons.account_balance, color: primaryGold),
                filled: true,
                fillColor: darkBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: primaryGold.withOpacity(0.3)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: primaryGold, width: 2),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: Colors.white.withOpacity(0.7))),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              final name = controller.text.trim();
              if (name.isEmpty) return;
              Navigator.pop(ctx);
              final result = await _firebaseService.createQuizSection(sectionName: name);
              final errorCode = result['code']?.toString();
              final message = (!result['success'] && errorCode != null && errorCode.isNotEmpty)
                  ? '${result['message']} (code: $errorCode)'
                  : result['message'].toString();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(children: [
                      Icon(
                        result['success'] ? Icons.check_circle : Icons.error,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(message)),
                    ]),
                    backgroundColor: result['success'] ? const Color(0xFF2E7D32) : deepMaroon,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Create'),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGold,
              foregroundColor: darkBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteSection(String sectionId, String sectionName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: deepMaroon, size: 28),
            const SizedBox(width: 10),
            const Expanded(
              child: Text('Delete Section', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
        content: RichText(
          text: TextSpan(
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
            children: [
              const TextSpan(text: 'Are you sure you want to delete '),
              TextSpan(
                text: '"$sectionName"',
                style: const TextStyle(fontWeight: FontWeight.bold, color: primaryGold),
              ),
              const TextSpan(text: ' and all its quizzes? This action cannot be undone.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: Colors.white.withOpacity(0.7))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final result = await _firebaseService.deleteQuizSection(sectionId);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(children: [
                      Icon(
                        result['success'] ? Icons.check_circle : Icons.error,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(result['message'])),
                    ]),
                    backgroundColor: result['success'] ? const Color(0xFF2E7D32) : deepMaroon,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: deepMaroon,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ===== BUILD =====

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
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeaderCard(),
                          const SizedBox(height: 20),
                          _buildSectionsArea(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateSectionDialog,
        backgroundColor: primaryGold,
        foregroundColor: darkBg,
        icon: const Icon(Icons.add_location_alt),
        label: const Text(
          'Add Section',
          style: TextStyle(fontWeight: FontWeight.bold),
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
                color: primaryGold.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: primaryGold.withOpacity(0.3)),
              ),
              child: const Icon(Icons.arrow_back_ios_new, color: primaryGold, size: 20),
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            "Manage Quizzes",
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryGold.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.quiz, color: primaryGold, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryGold.withOpacity(0.2), cardBg],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryGold.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryGold,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.account_balance, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Monument Quiz Manager",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  "Create sections for each monument and manage their quizzes separately",
                  style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionsArea() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firebaseService.getQuizSectionsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: CircularProgressIndicator(color: primaryGold),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptySections();
        }

        final sections = snapshot.data!.docs;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.category, color: primaryGold, size: 22),
                const SizedBox(width: 8),
                Text(
                  'Monument Sections (${sections.length})',
                  style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...sections.map((section) {
              final data = section.data() as Map<String, dynamic>;
              return _buildSectionCard(section.id, data);
            }),
          ],
        );
      },
    );
  }

  Widget _buildEmptySections() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryGold.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: primaryGold.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.account_balance, color: primaryGold.withOpacity(0.5), size: 48),
          ),
          const SizedBox(height: 20),
          Text(
            'No Monument Sections Yet',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap "Add Section" to create your first monument section\nand start adding quizzes!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(String sectionId, Map<String, dynamic> sectionData) {
    final sectionName = sectionData['name'] ?? 'Unnamed Section';
    final quizCount = sectionData['quizCount'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryGold.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          childrenPadding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primaryGold.withOpacity(0.3), primaryGold.withOpacity(0.1)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.account_balance, color: primaryGold, size: 24),
          ),
          title: Text(
            sectionName,
            style: const TextStyle(
              color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: accentBlue.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$quizCount quiz${quizCount == 1 ? '' : 'zes'}',
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Add quiz to this section
              IconButton(
                tooltip: 'Add Quiz',
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: primaryGold.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.add, color: primaryGold, size: 18),
                ),
                onPressed: () => _showAddQuizDialog(sectionId, sectionName),
              ),
              // Delete section
              IconButton(
                tooltip: 'Delete Section',
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: deepMaroon.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.delete_outline, color: deepMaroon, size: 18),
                ),
                onPressed: () => _confirmDeleteSection(sectionId, sectionName),
              ),
              const Icon(Icons.expand_more, color: Colors.white54),
            ],
          ),
          iconColor: Colors.white54,
          collapsedIconColor: Colors.white54,
          children: [
            _buildQuizzesForSection(sectionId, sectionName),
          ],
        ),
      ),
    );
  }

  // ===== QUIZZES WITHIN A SECTION =====

  Widget _buildQuizzesForSection(String sectionId, String sectionName) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firebaseService.getQuizzesForSectionStream(sectionId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator(color: primaryGold)),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: darkBg.withOpacity(0.5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: primaryGold.withOpacity(0.1)),
            ),
            child: Column(
              children: [
                Icon(Icons.quiz_outlined, color: primaryGold.withOpacity(0.4), size: 36),
                const SizedBox(height: 10),
                Text(
                  'No quizzes in this section yet',
                  style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 14),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => _showAddQuizDialog(sectionId, sectionName),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add First Quiz'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold.withOpacity(0.2),
                    foregroundColor: primaryGold,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    side: BorderSide(color: primaryGold.withOpacity(0.3)),
                  ),
                ),
              ],
            ),
          );
        }

        final quizzes = snapshot.data!.docs;

        return Column(
          children: quizzes.asMap().entries.map((entry) {
            final quiz = entry.value;
            final data = quiz.data() as Map<String, dynamic>;
            return _buildQuizCard(sectionId, quiz.id, data, entry.key);
          }).toList(),
        );
      },
    );
  }

  Widget _buildQuizCard(
      String sectionId, String quizId, Map<String, dynamic> data, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: darkBg.withOpacity(0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: primaryGold.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question header
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: primaryGold.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Q${index + 1}',
                  style: const TextStyle(
                    color: primaryGold, fontWeight: FontWeight.bold, fontSize: 12,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  data['question'] ?? 'No Question',
                  style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => _showEditQuizDialog(sectionId, quizId, data),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accentBlue.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.edit_outlined, color: primaryGold, size: 16),
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: () => _confirmDeleteQuiz(sectionId, quizId),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: deepMaroon.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.delete_outline, color: deepMaroon, size: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Options
          if (data['options'] != null)
            ...List.generate(
              (data['options'] as List).length,
              (idx) {
                final isCorrect = idx == data['correctIndex'];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: isCorrect ? primaryGold : darkBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isCorrect ? primaryGold : Colors.white24,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            String.fromCharCode(65 + idx),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isCorrect ? darkBg : Colors.white54,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${data['options'][idx]}',
                          style: TextStyle(
                            fontSize: 13,
                            color: isCorrect ? primaryGold : Colors.white60,
                            fontWeight: isCorrect ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                      if (isCorrect)
                        const Icon(Icons.check_circle, color: primaryGold, size: 16),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  void _confirmDeleteQuiz(String sectionId, String quizId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: deepMaroon, size: 28),
            SizedBox(width: 10),
            Text('Delete Quiz', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Text(
          'Are you sure you want to delete this quiz?',
          style: TextStyle(color: Colors.white.withOpacity(0.8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: Colors.white.withOpacity(0.7))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final result = await _firebaseService.deleteQuizFromSection(
                sectionId: sectionId,
                quizId: quizId,
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Row(children: [
                      Icon(
                        result['success'] ? Icons.check_circle : Icons.error,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 10),
                      Text(result['message']),
                    ]),
                    backgroundColor: result['success'] ? const Color(0xFF2E7D32) : deepMaroon,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: deepMaroon,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ===== EDIT QUIZ DIALOG =====

  void _showEditQuizDialog(String sectionId, String quizId, Map<String, dynamic> data) {
    final questionCtrl = TextEditingController(text: data['question'] ?? '');
    final answerCtrl = TextEditingController(text: data['answer'] ?? '');
    final existingOptions = (data['options'] as List?)?.cast<String>() ?? ['', ''];
    final List<TextEditingController> optionCtrls =
        existingOptions.map((o) => TextEditingController(text: o)).toList();
    int correctIndex = data['correctIndex'] ?? 0;
    if (correctIndex >= optionCtrls.length) correctIndex = 0;
    bool saving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: cardBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Dialog Header
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: primaryGold.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.edit_note, color: primaryGold, size: 24),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Edit Quiz',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: saving ? null : () {
                                Navigator.pop(ctx);
                              },
                              icon: const Icon(Icons.close, color: Colors.white54),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Question
                        TextField(
                          controller: questionCtrl,
                          enabled: !saving,
                          maxLines: 2,
                          style: const TextStyle(color: Colors.white),
                          decoration: _inputDecoration(
                            label: 'Question',
                            hint: 'Enter quiz question',
                            icon: Icons.help_outline,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Answer
                        TextField(
                          controller: answerCtrl,
                          enabled: !saving,
                          style: const TextStyle(color: Colors.white),
                          decoration: _inputDecoration(
                            label: 'Answer',
                            hint: 'Enter the correct answer',
                            icon: Icons.check_circle,
                            iconColor: const Color(0xFF4CAF50),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Options Label
                        Row(
                          children: [
                            const Icon(Icons.list_alt, color: primaryGold, size: 18),
                            const SizedBox(width: 8),
                            const Text(
                              'Options (Select correct):',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: saving
                                  ? null
                                  : () {
                                      setDialogState(() {
                                        optionCtrls.add(TextEditingController());
                                      });
                                    },
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Add', style: TextStyle(fontSize: 12)),
                              style: TextButton.styleFrom(foregroundColor: primaryGold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Options
                        ...List.generate(optionCtrls.length, (idx) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                Radio<int>(
                                  value: idx,
                                  groupValue: correctIndex,
                                  activeColor: primaryGold,
                                  fillColor: WidgetStateProperty.resolveWith<Color>((states) {
                                    if (states.contains(WidgetState.selected)) return primaryGold;
                                    return Colors.white54;
                                  }),
                                  onChanged: saving
                                      ? null
                                      : (v) {
                                          if (v == null) return;
                                          setDialogState(() => correctIndex = v);
                                        },
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: optionCtrls[idx],
                                    enabled: !saving,
                                    style: const TextStyle(color: Colors.white, fontSize: 14),
                                    decoration: InputDecoration(
                                      labelText: 'Option ${idx + 1}',
                                      labelStyle: TextStyle(
                                        color: Colors.white.withOpacity(0.6),
                                        fontSize: 13,
                                      ),
                                      filled: true,
                                      fillColor: darkBg,
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(color: primaryGold.withOpacity(0.2)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(color: primaryGold, width: 2),
                                      ),
                                    ),
                                  ),
                                ),
                                if (optionCtrls.length > 2)
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline, color: deepMaroon, size: 20),
                                    onPressed: saving
                                        ? null
                                        : () {
                                            setDialogState(() {
                                              optionCtrls.removeAt(idx);
                                              if (correctIndex >= optionCtrls.length) {
                                                correctIndex = 0;
                                              }
                                            });
                                          },
                                  )
                                else
                                  const SizedBox(width: 48),
                              ],
                            ),
                          );
                        }),

                        const SizedBox(height: 24),

                        // Update Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: saving
                                ? null
                                : () async {
                                    var dialogClosed = false;
                                    try {
                                      final q = questionCtrl.text.trim();
                                      final typedAnswer = answerCtrl.text.trim();
                                      final rawOptions = optionCtrls
                                          .map((c) => c.text.trim())
                                          .toList();

                                      final nonEmptyCount = rawOptions
                                          .where((s) => s.isNotEmpty)
                                          .length;

                                      if (q.isEmpty || nonEmptyCount < 2) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: const Text('Provide a question and at least 2 options.'),
                                              backgroundColor: deepMaroon,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                          );
                                        }
                                        return;
                                      }

                                      if (correctIndex < 0 || correctIndex >= rawOptions.length) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: const Text('Select a valid correct option.'),
                                              backgroundColor: deepMaroon,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                          );
                                        }
                                        return;
                                      }

                                      if (rawOptions[correctIndex].isEmpty) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: const Text('The selected correct option cannot be empty.'),
                                              backgroundColor: deepMaroon,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                          );
                                        }
                                        return;
                                      }

                                      final List<String> options = [];
                                      var remappedCorrectIndex = -1;
                                      for (int i = 0; i < rawOptions.length; i++) {
                                        final option = rawOptions[i];
                                        if (option.isEmpty) continue;
                                        if (i == correctIndex) {
                                          remappedCorrectIndex = options.length;
                                        }
                                        options.add(option);
                                      }

                                      if (remappedCorrectIndex == -1 || remappedCorrectIndex >= options.length) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: const Text('Please select a non-empty option as correct answer.'),
                                              backgroundColor: deepMaroon,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                          );
                                        }
                                        return;
                                      }

                                      final answer = options[remappedCorrectIndex];

                                      setDialogState(() => saving = true);

                                      final result = await _firebaseService.updateQuizInSection(
                                        sectionId: sectionId,
                                        quizId: quizId,
                                        question: q,
                                        options: options,
                                        answer: answer,
                                        correctIndex: remappedCorrectIndex,
                                      );

                                      if (!mounted) return;

                                      if (result['success']) {
                                        
                                        if (context.mounted) {
                                          final messenger = ScaffoldMessenger.of(context);
                                          dialogClosed = true;
                                          Navigator.pop(ctx);
                                          Future.delayed(const Duration(milliseconds: 300), () {
                                            if (mounted) {
                                              messenger.showSnackBar(
                                                SnackBar(
                                                  content: const Row(children: [
                                                    Icon(Icons.check_circle, color: Colors.white),
                                                    SizedBox(width: 10),
                                                    Text('Quiz updated successfully!'),
                                                  ]),
                                                  backgroundColor: const Color(0xFF2E7D32),
                                                  behavior: SnackBarBehavior.floating,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                  duration: const Duration(seconds: 3),
                                                ),
                                              );
                                            }
                                          });
                                        }
                                      } else {
                                        final errorCode = result['code']?.toString();
                                        final message = (errorCode != null && errorCode.isNotEmpty)
                                            ? 'Error: ${result['message']} (code: $errorCode)'
                                            : 'Error: ${result['message']}';
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(message),
                                              backgroundColor: deepMaroon,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              duration: const Duration(seconds: 4),
                                            ),
                                          );
                                        }
                                      }
                                    } catch (e) {
                                      if (mounted && context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Error: ${e.toString()}'),
                                            backgroundColor: deepMaroon,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            duration: const Duration(seconds: 4),
                                          ),
                                        );
                                      }
                                    } finally {
                                      if (mounted && ctx.mounted && !dialogClosed) {
                                        setDialogState(() => saving = false);
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGold,
                              foregroundColor: darkBg,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 5,
                            ),
                            child: saving
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(darkBg),
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.save, size: 20),
                                      SizedBox(width: 8),
                                      Text(
                                        'Update Quiz',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ===== ADD QUIZ DIALOG =====

  void _showAddQuizDialog(String sectionId, String sectionName) {
    final questionCtrl = TextEditingController();
    final answerCtrl = TextEditingController();
    final List<TextEditingController> optionCtrls = [
      TextEditingController(),
      TextEditingController(),
      TextEditingController(),
      TextEditingController(),
    ];
    int correctIndex = 0;
    bool saving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: cardBg,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Dialog Header
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: primaryGold.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.add_circle_outline, color: primaryGold, size: 24),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Add New Quiz',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Section: $sectionName',
                                    style: TextStyle(
                                      color: primaryGold.withOpacity(0.8),
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: saving ? null : () {
                                Navigator.pop(ctx);
                              },
                              icon: const Icon(Icons.close, color: Colors.white54),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Question
                        TextField(
                          controller: questionCtrl,
                          enabled: !saving,
                          maxLines: 2,
                          style: const TextStyle(color: Colors.white),
                          decoration: _inputDecoration(
                            label: 'Question',
                            hint: 'Enter quiz question about this monument',
                            icon: Icons.help_outline,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Answer
                        TextField(
                          controller: answerCtrl,
                          enabled: !saving,
                          style: const TextStyle(color: Colors.white),
                          decoration: _inputDecoration(
                            label: 'Answer',
                            hint: 'Enter the correct answer',
                            icon: Icons.check_circle,
                            iconColor: const Color(0xFF4CAF50),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Options Label
                        Row(
                          children: [
                            const Icon(Icons.list_alt, color: primaryGold, size: 18),
                            const SizedBox(width: 8),
                            const Text(
                              'Options (Select correct):',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: saving
                                  ? null
                                  : () {
                                      setDialogState(() {
                                        optionCtrls.add(TextEditingController());
                                      });
                                    },
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Add', style: TextStyle(fontSize: 12)),
                              style: TextButton.styleFrom(foregroundColor: primaryGold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Options
                        ...List.generate(optionCtrls.length, (idx) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                Radio<int>(
                                  value: idx,
                                  groupValue: correctIndex,
                                  activeColor: primaryGold,
                                  fillColor: WidgetStateProperty.resolveWith<Color>((states) {
                                    if (states.contains(WidgetState.selected)) return primaryGold;
                                    return Colors.white54;
                                  }),
                                  onChanged: saving
                                      ? null
                                      : (v) {
                                          if (v == null) return;
                                          setDialogState(() => correctIndex = v);
                                        },
                                ),
                                Expanded(
                                  child: TextField(
                                    controller: optionCtrls[idx],
                                    enabled: !saving,
                                    style: const TextStyle(color: Colors.white, fontSize: 14),
                                    decoration: InputDecoration(
                                      labelText: 'Option ${idx + 1}',
                                      labelStyle: TextStyle(
                                        color: Colors.white.withOpacity(0.6),
                                        fontSize: 13,
                                      ),
                                      filled: true,
                                      fillColor: darkBg,
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 10,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide.none,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(color: primaryGold.withOpacity(0.2)),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: const BorderSide(color: primaryGold, width: 2),
                                      ),
                                    ),
                                  ),
                                ),
                                if (optionCtrls.length > 2)
                                  IconButton(
                                    icon: const Icon(Icons.remove_circle_outline, color: deepMaroon, size: 20),
                                    onPressed: saving
                                        ? null
                                        : () {
                                            setDialogState(() {
                                              optionCtrls.removeAt(idx);
                                              if (correctIndex >= optionCtrls.length) {
                                                correctIndex = 0;
                                              }
                                            });
                                          },
                                  )
                                else
                                  const SizedBox(width: 48),
                              ],
                            ),
                          );
                        }),

                        const SizedBox(height: 24),

                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: saving
                                ? null
                                : () async {
                                    var dialogClosed = false;
                                    try {
                                      final q = questionCtrl.text.trim();
                                      final typedAnswer = answerCtrl.text.trim();
                                      final rawOptions = optionCtrls
                                          .map((c) => c.text.trim())
                                          .toList();

                                      final nonEmptyCount = rawOptions
                                          .where((s) => s.isNotEmpty)
                                          .length;

                                      if (q.isEmpty || nonEmptyCount < 2) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: const Text('Provide a question and at least 2 options.'),
                                              backgroundColor: deepMaroon,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                          );
                                        }
                                        return;
                                      }

                                      if (correctIndex < 0 || correctIndex >= rawOptions.length) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: const Text('Select a valid correct option.'),
                                              backgroundColor: deepMaroon,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                          );
                                        }
                                        return;
                                      }

                                      if (rawOptions[correctIndex].isEmpty) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: const Text('The selected correct option cannot be empty.'),
                                              backgroundColor: deepMaroon,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                          );
                                        }
                                        return;
                                      }

                                      final List<String> options = [];
                                      var remappedCorrectIndex = -1;
                                      for (int i = 0; i < rawOptions.length; i++) {
                                        final option = rawOptions[i];
                                        if (option.isEmpty) continue;
                                        if (i == correctIndex) {
                                          remappedCorrectIndex = options.length;
                                        }
                                        options.add(option);
                                      }

                                      if (remappedCorrectIndex == -1 || remappedCorrectIndex >= options.length) {
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: const Text('Please select a non-empty option as correct answer.'),
                                              backgroundColor: deepMaroon,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                            ),
                                          );
                                        }
                                        return;
                                      }

                                      final answer = options[remappedCorrectIndex];

                                      setDialogState(() => saving = true);

                                      print('[Quiz Dialog] Attempting to save quiz...');
                                      print('[Quiz Dialog] Question: $q');
                                      print('[Quiz Dialog] Options: $options');
                                      print('[Quiz Dialog] Correct Index: $remappedCorrectIndex');
                                      if (typedAnswer.isNotEmpty && typedAnswer != answer) {
                                        print('[Quiz Dialog] Typed answer differs from selected option. Using selected option as source of truth.');
                                      }

                                      final result = await _firebaseService.saveQuizToSection(
                                        sectionId: sectionId,
                                        question: q,
                                        options: options,
                                        answer: answer,
                                        correctIndex: remappedCorrectIndex,
                                      );

                                      print('[Quiz Dialog] Save result: $result');

                                      if (!mounted) return;

                                      if (result['success']) {
                                        print('[Quiz Dialog] Quiz saved successfully!');
                                        
                                        if (context.mounted) {
                                          // Capture messenger BEFORE popping to avoid deactivated widget error
                                          final messenger = ScaffoldMessenger.of(context);
                                          dialogClosed = true;
                                          Navigator.pop(ctx);
                                          // Show success message after closing dialog
                                          Future.delayed(const Duration(milliseconds: 300), () {
                                            if (mounted) {
                                              messenger.showSnackBar(
                                                SnackBar(
                                                  content: const Row(children: [
                                                    Icon(Icons.check_circle, color: Colors.white),
                                                    SizedBox(width: 10),
                                                    Text('Quiz saved successfully!'),
                                                  ]),
                                                  backgroundColor: const Color(0xFF2E7D32),
                                                  behavior: SnackBarBehavior.floating,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                  duration: const Duration(seconds: 3),
                                                ),
                                              );
                                            }
                                          });
                                        }
                                      } else {
                                        print('[Quiz Dialog] Save failed: ${result['message']}');
                                        final errorCode = result['code']?.toString();
                                        final message = (errorCode != null && errorCode.isNotEmpty)
                                            ? 'Error: ${result['message']} (code: $errorCode)'
                                            : 'Error: ${result['message']}';
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(message),
                                              backgroundColor: deepMaroon,
                                              behavior: SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              duration: const Duration(seconds: 4),
                                            ),
                                          );
                                        }
                                      }
                                    } catch (e) {
                                      print('[Quiz Dialog] Exception during save: $e');
                                      if (mounted && context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Error: ${e.toString()}'),
                                            backgroundColor: deepMaroon,
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(10),
                                            ),
                                            duration: const Duration(seconds: 4),
                                          ),
                                        );
                                      }
                                    } finally {
                                      if (mounted && ctx.mounted && !dialogClosed) {
                                        setDialogState(() => saving = false);
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryGold,
                              foregroundColor: darkBg,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 5,
                            ),
                            child: saving
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(darkBg),
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.save, size: 20),
                                      SizedBox(width: 8),
                                      Text(
                                        'Save Quiz',
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required IconData icon,
    Color? iconColor,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
      hintText: hint,
      hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
      prefixIcon: Icon(icon, color: iconColor ?? primaryGold),
      filled: true,
      fillColor: darkBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primaryGold.withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primaryGold, width: 2),
      ),
    );
  }
}
