import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../cubits/crowd_cubit.dart';
import '../../../auth/presentation/cubits/auth_cubit.dart';

class UploadCrowdPage extends StatefulWidget {
  const UploadCrowdPage({super.key});

  @override
  State<UploadCrowdPage> createState() => _UploadCrowdPageState();
}

class _UploadCrowdPageState extends State<UploadCrowdPage> {
  final TextEditingController _captionController = TextEditingController();
  final TextEditingController _targetController = TextEditingController();

  Uint8List? _selectedMediaBytes;
  bool _isFileTypeVideo = false;

  bool _isUploading = false;
  bool _isDonationPost = false;

  // ===============================
  // 📷 PICK MEDIA
  // ===============================
  Future<void> _pickMedia(bool isVideo) async {
    if (_isUploading) return;

    final picker = ImagePicker();
    XFile? file;

    if (isVideo) {
      file = await picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(seconds: 30),
      );
    } else {
      file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        imageQuality: 70,
      );
    }

    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() {
        _selectedMediaBytes = bytes;
        _isFileTypeVideo = isVideo;
      });
    }
  }

  // ===============================
  // ⬆️ UPLOAD (ZERO LAG FIX)
  // ===============================
  Future<void> _upload() async {
    // 🔥 SHOW LOADING IMMEDIATELY
    setState(() => _isUploading = true);

    // ⏳ LET UI RENDER FIRST
    await Future.delayed(const Duration(milliseconds: 10));

    final user = context.read<AuthCubit>().currentUser;

    if (user == null) {
      _stopLoading("User not logged in");
      return;
    }

    if (_selectedMediaBytes == null) {
      _stopLoading("Please select an image or video");
      return;
    }

    double targetValue = 0;
    if (_isDonationPost) {
      targetValue = double.tryParse(_targetController.text) ?? 0;
      if (targetValue <= 0) {
        _stopLoading("Enter valid donation amount");
        return;
      }
    }

    String fileName = DateTime.now().millisecondsSinceEpoch.toString();
    fileName += _isFileTypeVideo ? ".mp4" : ".jpg";

    try {
      await context.read<CrowdCubit>().createCrowdPost(
            text: _captionController.text,
            imageBytes: _selectedMediaBytes!,
            target: targetValue,
            uId: user.uid,
            uName: user.username,
            customFileName: fileName,
          );

      if (mounted) Navigator.pop(context);
    } catch (e) {
      _stopLoading("Upload failed. Try again.");
    }
  }

  void _stopLoading(String message) {
    setState(() => _isUploading = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  // ===============================
  // 🖥 UI
  // ===============================
  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthCubit>().currentUser;
    // Default fallback if user is null (shouldn't happen if auth guarded)
    final username = user?.username ?? "User";

    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leadingWidth: 80,
            leading: TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Cancel",
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 16,
                ),
              ),
            ),
            title: const Text(
              "Create New Post",
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontFamily: 'Serif', // Using default serif or platform specific
                fontSize: 20,
              ),
            ),
            centerTitle: true,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: SizedBox(
                  height: 32,
                  child: ElevatedButton(
                    onPressed: _isUploading ? null : _upload,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF388E3C), // Green
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    child: const Text(
                      "Post",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 👤 USER HEADER
                StreamBuilder<List<Map<String, dynamic>>>(
                  stream: Supabase.instance.client
                      .from('profiles')
                      .stream(primaryKey: ['id']).eq('id', user?.uid ?? ''),
                  builder: (context, snapshot) {
                    String? profileUrl;
                    if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                      profileUrl = snapshot.data!.first['profile_image_url'];
                    }

                    return Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: (profileUrl != null &&
                                  profileUrl.isNotEmpty)
                              ? NetworkImage(
                                  "$profileUrl?v=${DateTime.now().millisecondsSinceEpoch}")
                              : null,
                          child: (profileUrl == null || profileUrl.isEmpty)
                              ? const Icon(Icons.person, color: Colors.grey)
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              username,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 20),

                // 📝 TEXT INPUT
                TextField(
                  controller: _captionController,
                  maxLines: null,
                  decoration: const InputDecoration(
                    hintText: "What's happening in your village?",
                    hintStyle: TextStyle(color: Colors.grey, fontSize: 18),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  style: const TextStyle(fontSize: 18, color: Colors.black87),
                ),

                const SizedBox(height: 30),

                // 📷 MEDIA PICKER (Dashed/Clean Container)
                if (_selectedMediaBytes != null)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: _isFileTypeVideo
                            ? Container(
                                color: Colors.black,
                                height: 250,
                                width: double.infinity,
                                child: const Center(
                                  child: Icon(Icons.videocam,
                                      color: Colors.white, size: 50),
                                ),
                              )
                            : Image.memory(
                                _selectedMediaBytes!,
                                fit: BoxFit.cover,
                                height: 300,
                                width: double.infinity,
                              ),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: IconButton(
                          onPressed: () {
                            setState(() {
                              _selectedMediaBytes = null;
                            });
                          },
                          icon: const Icon(Icons.close, color: Colors.white),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  )
                else
                  GestureDetector(
                    onTap: () => _pickMedia(
                        false), // Default to image, can add sheet for video
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA), // Very light grey
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          style: BorderStyle
                              .solid, // Or dashed if user used dashed package
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add_a_photo,
                                color: Color(0xFF388E3C), size: 24),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            "Add Photos or Videos",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Share a glimpse of your local life",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          const SizedBox(height: 20),
                          OutlinedButton(
                            onPressed: () {
                              // Show modal to pick Image or Video
                              showModalBottomSheet(
                                context: context,
                                builder: (ctx) => Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    ListTile(
                                      leading: const Icon(Icons.image),
                                      title: const Text("Photo"),
                                      onTap: () {
                                        Navigator.pop(ctx);
                                        _pickMedia(false);
                                      },
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.videocam),
                                      title: const Text("Video"),
                                      onTap: () {
                                        Navigator.pop(ctx);
                                        _pickMedia(true);
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.black87,
                              side: BorderSide(color: Colors.grey.shade300),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                            ),
                            child: const Text("Browse Files"),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 30),

                // Donation Toggle (Subtle)
                Row(
                  children: [
                    Text(
                      "Is this a donation request?",
                      style: TextStyle(
                          color: Colors.grey.shade700,
                          fontWeight: FontWeight.w500),
                    ),
                    const Spacer(),
                    Switch(
                      value: _isDonationPost,
                      onChanged: _isUploading
                          ? null
                          : (v) => setState(() => _isDonationPost = v),
                      activeColor: const Color(0xFF388E3C),
                    ),
                  ],
                ),

                if (_isDonationPost)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: TextField(
                      controller: _targetController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Target Amount (₹)",
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),

                const SizedBox(height: 40), // Bottom padding
              ],
            ),
          ),
        ),

        // LOAD OVERLAY
        if (_isUploading)
          Container(
            color: Colors.black.withOpacity(0.3),
            child: const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
          ),
      ],
    );
  }
}
