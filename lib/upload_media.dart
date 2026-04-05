import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:typed_data';
import 'services/firebase_service.dart';

class UploadMediaScreen extends StatefulWidget {
  const UploadMediaScreen({super.key});

  @override
  State<UploadMediaScreen> createState() => _UploadMediaScreenState();
}

class _UploadMediaScreenState extends State<UploadMediaScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _documentNameCtrl = TextEditingController();
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _panoFilenameCtrl = TextEditingController();

  final FirebaseService _firebaseService = FirebaseService();
  final ImagePicker _picker = ImagePicker();

  XFile? _selectedImage;
  Uint8List? _webImageBytes;
  bool _isLoading = false;
  String? _message;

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
    _documentNameCtrl.dispose();
    _nameCtrl.dispose();
    _panoFilenameCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        if (kIsWeb) {
          final bytes = await image.readAsBytes();
          setState(() {
            _selectedImage = image;
            _webImageBytes = bytes;
          });
        } else {
          setState(() {
            _selectedImage = image;
          });
        }
      }
    } catch (e) {
      setState(() {
        _message = 'Error picking image: $e';
      });
    }
  }

  Future<void> _uploadMedia() async {
    final documentName = _documentNameCtrl.text.trim();
    final name = _nameCtrl.text.trim();
    final panoFilename = _panoFilenameCtrl.text.trim();

    if (documentName.isEmpty || name.isEmpty || panoFilename.isEmpty) {
      setState(() {
        _message =
            'Please fill all fields (Document Name, Name, Pano Filename)';
      });
      return;
    }

    if (_selectedImage == null) {
      setState(() {
        _message = 'Please select an image to upload';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = null;
    });

    try {
      Map<String, dynamic> result;

      if (kIsWeb) {
        result = await _firebaseService.uploadMediaWeb(
          documentName: documentName,
          name: name,
          panoFilename: panoFilename,
          imageBytes: _webImageBytes!,
          imageName: _selectedImage!.name,
        );
      } else {
        result = await _firebaseService.uploadMedia(
          documentName: documentName,
          name: name,
          panoFilename: panoFilename,
          imageFile: File(_selectedImage!.path),
        );
      }

      if (result['success']) {
        setState(() {
          _message = 'Upload successful!';
          _documentNameCtrl.clear();
          _nameCtrl.clear();
          _panoFilenameCtrl.clear();
          _selectedImage = null;
          _webImageBytes = null;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 10),
                Text('Media uploaded successfully!'),
              ],
            ),
            backgroundColor: const Color(0xFF2E7D32),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      } else {
        setState(() {
          _message = 'Error: ${result['message']}';
        });
      }
    } catch (e) {
      setState(() {
        _message = 'Upload failed: $e';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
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
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeaderCard(),
                          const SizedBox(height: 24),
                          _buildFormCard(),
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
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryGold.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: primaryGold.withOpacity(0.3)),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: primaryGold,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          const Text(
            "Upload Media",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Icon(Icons.cloud_upload, color: primaryGold, size: 28),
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
            child: const Icon(Icons.panorama, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Add Panorama Location",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Upload 360° images for heritage sites",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: primaryGold.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Message display
          if (_message != null)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: _message!.contains('successful')
                    ? const Color(0xFF2E7D32).withOpacity(0.2)
                    : deepMaroon.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _message!.contains('successful')
                      ? const Color(0xFF2E7D32)
                      : deepMaroon,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _message!.contains('successful')
                        ? Icons.check_circle
                        : Icons.error,
                    color: _message!.contains('successful')
                        ? const Color(0xFF2E7D32)
                        : deepMaroon,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _message!,
                      style: TextStyle(
                        color: _message!.contains('successful')
                            ? const Color(0xFF81C784)
                            : const Color(0xFFEF9A9A),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Form Fields
          _buildTextField(
            controller: _documentNameCtrl,
            label: "Document Name",
            hint: "e.g., Document0, Document1",
            icon: Icons.folder_outlined,
          ),
          const SizedBox(height: 16),

          _buildTextField(
            controller: _nameCtrl,
            label: "Location Name",
            hint: "e.g., Badshahi Masjid",
            icon: Icons.label_outlined,
          ),
          const SizedBox(height: 16),

          _buildTextField(
            controller: _panoFilenameCtrl,
            label: "Pano Filename",
            hint: "e.g., 1.JPG, badshahi.jpg",
            icon: Icons.insert_photo_outlined,
          ),
          const SizedBox(height: 24),

          // Image Picker
          const Text(
            "Select Panorama Image",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 12),

          GestureDetector(
            onTap: _isLoading ? null : _pickImage,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                color: darkBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _selectedImage != null
                      ? primaryGold
                      : primaryGold.withOpacity(0.3),
                  width: _selectedImage != null ? 2 : 1,
                ),
              ),
              child: _selectedImage != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          kIsWeb
                              ? Image.memory(_webImageBytes!, fit: BoxFit.cover)
                              : Image.file(
                                  File(_selectedImage!.path),
                                  fit: BoxFit.cover,
                                ),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withOpacity(0.7),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 12,
                            left: 12,
                            right: 12,
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle,
                                  color: primaryGold,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _selectedImage!.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: primaryGold.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.cloud_upload_outlined,
                            size: 40,
                            color: primaryGold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Tap to select panorama image",
                          style: TextStyle(color: Colors.white60, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Supports JPG, PNG formats",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
            ),
          ),

          const SizedBox(height: 28),

          // Upload Button
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _uploadMedia,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGold,
                foregroundColor: darkBg,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 5,
              ),
              child: _isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(darkBg),
                        strokeWidth: 2,
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.cloud_upload, size: 22),
                        SizedBox(width: 10),
                        Text(
                          "Upload Media",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      enabled: !_isLoading,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.7)),
        hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
        prefixIcon: Icon(icon, color: primaryGold),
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
    );
  }
}
