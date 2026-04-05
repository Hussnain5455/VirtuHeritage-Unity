import 'package:flutter/material.dart';
import 'services/firebase_service.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen>
    with SingleTickerProviderStateMixin {
  final FirebaseService _firebaseService = FirebaseService();

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Settings controllers
  final TextEditingController _appNameCtrl = TextEditingController();
  final TextEditingController _contactEmailCtrl = TextEditingController();
  final TextEditingController _aboutTextCtrl = TextEditingController();
  final TextEditingController _maxUploadCtrl = TextEditingController();

  bool _maintenanceMode = false;
  bool _allowRegistration = true;
  bool _enableNotifications = true;
  bool _enableAnalytics = true;
  String _defaultLanguage = 'English';

  bool _isLoading = true;
  bool _isSaving = false;
  bool _hasChanges = false;

  // Stats
  Map<String, dynamic>? _stats;

  // Heritage color palette
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color deepMaroon = Color(0xFF800020);
  static const Color darkBg = Color(0xFF1a1a2e);
  static const Color cardBg = Color(0xFF16213e);
  static const Color accentBlue = Color(0xFF0f3460);

  static const List<String> _languages = ['English', 'Urdu', 'Arabic', 'Hindi', 'Chinese', 'French', 'Spanish'];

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

    _loadSettings();
    _loadStats();
  }

  @override
  void dispose() {
    _animController.dispose();
    _appNameCtrl.dispose();
    _contactEmailCtrl.dispose();
    _aboutTextCtrl.dispose();
    _maxUploadCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final result = await _firebaseService.getAdminSettings();
    if (result['success'] && result['data'] != null) {
      final data = result['data'] as Map<String, dynamic>;
      setState(() {
        _appNameCtrl.text = data['appName'] ?? 'VirtuHeritage';
        _contactEmailCtrl.text = data['contactEmail'] ?? '';
        _aboutTextCtrl.text = data['aboutText'] ?? '';
        _maxUploadCtrl.text = (data['maxUploadSizeMB'] ?? 50).toString();
        _maintenanceMode = data['maintenanceMode'] ?? false;
        _allowRegistration = data['allowUserRegistration'] ?? true;
        _enableNotifications = data['enableNotifications'] ?? true;
        _enableAnalytics = data['enableAnalytics'] ?? true;
        _defaultLanguage = data['defaultLanguage'] ?? 'English';
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadStats() async {
    final result = await _firebaseService.getAppStatistics();
    if (result['success']) {
      setState(() => _stats = result['data'] as Map<String, dynamic>);
    }
  }

  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);

    final settings = {
      'appName': _appNameCtrl.text.trim(),
      'contactEmail': _contactEmailCtrl.text.trim(),
      'aboutText': _aboutTextCtrl.text.trim(),
      'maxUploadSizeMB': int.tryParse(_maxUploadCtrl.text) ?? 50,
      'maintenanceMode': _maintenanceMode,
      'allowUserRegistration': _allowRegistration,
      'enableNotifications': _enableNotifications,
      'enableAnalytics': _enableAnalytics,
      'defaultLanguage': _defaultLanguage,
    };

    final result = await _firebaseService.saveAdminSettings(settings);

    setState(() {
      _isSaving = false;
      _hasChanges = false;
    });

    _showSnackBar(result['message'], isError: !result['success']);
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
        backgroundColor: isError ? deepMaroon : const Color(0xFF2E7D32),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _markChanged() {
    if (!_hasChanges) setState(() => _hasChanges = true);
  }

  void _showResetConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: cardBg,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.restore, color: primaryGold, size: 28),
              SizedBox(width: 12),
              Text('Reset to Defaults?', style: TextStyle(color: Colors.white, fontSize: 18)),
            ],
          ),
          content: Text(
            'This will reset all settings to their default values. Your current settings will be lost.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text('Cancel', style: TextStyle(color: Colors.white.withValues(alpha: 0.6))),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  _appNameCtrl.text = 'VirtuHeritage';
                  _contactEmailCtrl.text = '';
                  _aboutTextCtrl.text = 'VirtuHeritage - Preserving Pakistan\'s Heritage through Virtual Reality';
                  _maxUploadCtrl.text = '50';
                  _maintenanceMode = false;
                  _allowRegistration = true;
                  _enableNotifications = true;
                  _enableAnalytics = true;
                  _defaultLanguage = 'English';
                  _hasChanges = true;
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGold,
                foregroundColor: darkBg,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Reset'),
            ),
          ],
        );
      },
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
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: primaryGold))
                    : FadeTransition(
                        opacity: _fadeAnimation,
                        child: SlideTransition(
                          position: _slideAnimation,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildHeaderCard(),
                                const SizedBox(height: 20),

                                if (_stats != null) ...[
                                  _buildStatsSection(),
                                  const SizedBox(height: 20),
                                ],

                                _buildSectionTitle('General Settings', Icons.tune),
                                const SizedBox(height: 12),
                                _buildGeneralSettingsCard(),
                                const SizedBox(height: 20),

                                _buildSectionTitle('Access & Security', Icons.security),
                                const SizedBox(height: 12),
                                _buildSecuritySettingsCard(),
                                const SizedBox(height: 20),

                                _buildSectionTitle('Features', Icons.featured_play_list),
                                const SizedBox(height: 12),
                                _buildFeatureSettingsCard(),
                                const SizedBox(height: 20),

                                _buildSectionTitle('About & Contact', Icons.info_outline),
                                const SizedBox(height: 12),
                                _buildAboutSettingsCard(),
                                const SizedBox(height: 24),

                                // Action buttons
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: _showResetConfirmation,
                                        icon: const Icon(Icons.restore, size: 20),
                                        label: const Text('Reset Defaults'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white54,
                                          side: const BorderSide(color: Colors.white24),
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      flex: 2,
                                      child: ElevatedButton.icon(
                                        onPressed: (_isSaving || !_hasChanges) ? null : _saveSettings,
                                        icon: _isSaving
                                            ? const SizedBox(
                                                height: 18,
                                                width: 18,
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : const Icon(Icons.save, size: 20),
                                        label: Text(
                                          _isSaving
                                              ? 'Saving...'
                                              : _hasChanges
                                                  ? 'Save Changes'
                                                  : 'No Changes',
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: _hasChanges ? primaryGold : Colors.white12,
                                          foregroundColor: _hasChanges ? darkBg : Colors.white38,
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(14),
                                          ),
                                          elevation: _hasChanges ? 5 : 0,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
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
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (_hasChanges) {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: cardBg,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    title: const Text('Unsaved Changes', style: TextStyle(color: Colors.white)),
                    content: Text(
                      'You have unsaved changes. Do you want to discard them?',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Stay', style: TextStyle(color: primaryGold)),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: deepMaroon,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('Discard'),
                      ),
                    ],
                  ),
                );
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
          const Expanded(
            child: Text(
              "Admin Settings",
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          if (_hasChanges)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: primaryGold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: primaryGold.withValues(alpha: 0.5)),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit, size: 14, color: primaryGold),
                  SizedBox(width: 4),
                  Text('Modified', style: TextStyle(color: primaryGold, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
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
              gradient: const LinearGradient(colors: [Color(0xFFf5af19), Color(0xFFf12711)]),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.settings, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "App Configuration",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  "Configure your VirtuHeritage application settings",
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryGold.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics, color: primaryGold, size: 20),
              const SizedBox(width: 8),
              const Text(
                'App Statistics',
                style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _loadStats,
                child: Icon(Icons.refresh, color: primaryGold.withValues(alpha: 0.7), size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildStatTile('Monuments', _stats?['totalMonuments'] ?? 0, Icons.account_balance, const Color(0xFF38ef7d)),
              const SizedBox(width: 12),
              _buildStatTile('Published', _stats?['publishedMonuments'] ?? 0, Icons.visibility, const Color(0xFF4facfe)),
              const SizedBox(width: 12),
              _buildStatTile('Hotspots', _stats?['totalHotspots'] ?? 0, Icons.location_on, const Color(0xFFfa709a)),
              const SizedBox(width: 12),
              _buildStatTile('Users', _stats?['totalUsers'] ?? 0, Icons.people, const Color(0xFFfee140)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatTile(String label, int value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value.toString(),
              style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: primaryGold,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icon, color: primaryGold, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildGeneralSettingsCard() {
    return _buildSettingsCard(
      children: [
        _buildTextField(_appNameCtrl, 'App Name', 'VirtuHeritage', Icons.apps),
        const SizedBox(height: 14),
        _buildDropdownField(),
        const SizedBox(height: 14),
        _buildTextField(
          _maxUploadCtrl,
          'Max Upload Size (MB)',
          '50',
          Icons.cloud_upload,
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildSecuritySettingsCard() {
    return _buildSettingsCard(
      children: [
        _buildSwitchTile(
          'Maintenance Mode',
          'Temporarily disable app access for users',
          Icons.build_circle,
          _maintenanceMode,
          (val) {
            setState(() => _maintenanceMode = val);
            _markChanged();
          },
          isWarning: _maintenanceMode,
        ),
        const Divider(color: Colors.white12, height: 24),
        _buildSwitchTile(
          'Allow User Registration',
          'Enable new user sign-ups',
          Icons.person_add,
          _allowRegistration,
          (val) {
            setState(() => _allowRegistration = val);
            _markChanged();
          },
        ),
      ],
    );
  }

  Widget _buildFeatureSettingsCard() {
    return _buildSettingsCard(
      children: [
        _buildSwitchTile(
          'Push Notifications',
          'Send notifications to users about new content',
          Icons.notifications_active,
          _enableNotifications,
          (val) {
            setState(() => _enableNotifications = val);
            _markChanged();
          },
        ),
        const Divider(color: Colors.white12, height: 24),
        _buildSwitchTile(
          'Analytics Tracking',
          'Collect anonymous usage data',
          Icons.analytics,
          _enableAnalytics,
          (val) {
            setState(() => _enableAnalytics = val);
            _markChanged();
          },
        ),
      ],
    );
  }

  Widget _buildAboutSettingsCard() {
    return _buildSettingsCard(
      children: [
        _buildTextField(_contactEmailCtrl, 'Contact Email', 'admin@virtuheritage.com', Icons.email),
        const SizedBox(height: 14),
        _buildTextField(_aboutTextCtrl, 'About Text', 'Describe your app...', Icons.info_outline, maxLines: 3),
      ],
    );
  }

  Widget _buildSettingsCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primaryGold.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildTextField(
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
      onChanged: (_) => _markChanged(),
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryGold.withValues(alpha: 0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryGold, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildDropdownField() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: darkBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryGold.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.language, color: primaryGold, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _defaultLanguage,
                dropdownColor: cardBg,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                isExpanded: true,
                hint: Text('Default Language', style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 13)),
                items: _languages.map((lang) {
                  return DropdownMenuItem<String>(
                    value: lang,
                    child: Text(lang),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _defaultLanguage = val);
                    _markChanged();
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    ValueChanged<bool> onChanged, {
    bool isWarning = false,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (isWarning ? deepMaroon : primaryGold).withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: isWarning ? deepMaroon : primaryGold, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: isWarning && value ? deepMaroon : Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontSize: 12),
              ),
            ],
          ),
        ),
        Transform.scale(
          scale: 0.85,
          child: Switch(
            value: value,
            onChanged: onChanged,
            activeColor: isWarning ? deepMaroon : primaryGold,
            inactiveThumbColor: Colors.white30,
          ),
        ),
      ],
    );
  }
}
