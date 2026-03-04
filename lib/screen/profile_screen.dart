// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class ProfileScreen extends StatefulWidget {
//   @override
//   _ProfileScreenState createState() => _ProfileScreenState();
// }

// class _ProfileScreenState extends State<ProfileScreen> {
//   final User? user = FirebaseAuth.instance.currentUser;
//   final ImagePicker _picker = ImagePicker();
//   File? _imageFile;
//   bool _isUploading = false;

//   // Function to Pick Image (Browse or Capture)
//   Future<void> _pickImage(ImageSource source) async {
//     final pickedFile = await _picker.pickImage(
//       source: source,
//       imageQuality: 50,
//     );
//     if (pickedFile != null) {
//       setState(() => _imageFile = File(pickedFile.path));
//       _uploadToFirebase();
//     }
//   }

//   // Function to Upload to Storage and Update Firestore
//   Future<void> _uploadToFirebase() async {
//     if (_imageFile == null || user == null) return;

//     setState(() => _isUploading = true);
//     try {
//       // 1. Upload to Firebase Storage
//       Reference ref = FirebaseStorage.instance.ref().child(
//         'user_profiles/${user!.uid}.jpg',
//       );
//       await ref.putFile(_imageFile!);
//       String downloadUrl = await ref.getDownloadURL();

//       // 2. Update Firestore and Auth Profile
//       await user!.updatePhotoURL(downloadUrl);
//       await FirebaseFirestore.instance.collection('users').doc(user!.uid).set({
//         'photoUrl': downloadUrl,
//         'lastUpdated': FieldValue.serverTimestamp(),
//       }, SetOptions(merge: true));

//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("Profile Updated!")));
//     } catch (e) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(SnackBar(content: Text("Upload Failed: $e")));
//     } finally {
//       setState(() => _isUploading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("My Profile")),
//       body: Center(
//         child: Column(
//           children: [
//             SizedBox(height: 30),
//             Stack(
//               children: [
//                 CircleAvatar(
//                   radius: 60,
//                   backgroundImage: _imageFile != null
//                       ? FileImage(_imageFile!)
//                       : (user?.photoURL != null
//                                 ? NetworkImage(user!.photoURL!)
//                                 : null)
//                             as ImageProvider?,
//                   child: user?.photoURL == null && _imageFile == null
//                       ? Icon(Icons.person, size: 60)
//                       : null,
//                 ),
//                 if (_isUploading) CircularProgressIndicator(),
//                 Positioned(
//                   bottom: 0,
//                   right: 0,
//                   child: IconButton(
//                     icon: Icon(Icons.camera_alt, color: Colors.deepPurple),
//                     onPressed: () => _showPickerOptions(),
//                   ),
//                 ),
//               ],
//             ),
//             SizedBox(height: 20),
//             Text(
//               user?.displayName ?? "User Name",
//               style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//             ),
//             Text(user?.email ?? "Email"),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showPickerOptions() {
//     showModalBottomSheet(
//       context: context,
//       builder: (context) => Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           ListTile(
//             leading: Icon(Icons.photo_library),
//             title: Text("Browse Gallery"),
//             onTap: () => _pickImage(ImageSource.gallery),
//           ),
//           ListTile(
//             leading: Icon(Icons.camera_alt),
//             title: Text("Capture Photo"),
//             onTap: () => _pickImage(ImageSource.camera),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final User? user = FirebaseAuth.instance.currentUser;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();

  File? _imageFile;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Fetch real-life verification details from Firestore
  _loadUserData() async {
    var doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user?.uid)
        .get();
    if (doc.exists) {
      setState(() {
        _nameController.text = doc['name'] ?? "";
        _addressController.text = doc['address'] ?? "";
        _ageController.text = doc['age'] ?? "";
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
      _uploadPhoto();
    }
  }

  Future<void> _uploadPhoto() async {
    if (_imageFile == null) return;
    setState(() => _isUploading = true);
    // Upload to Storage and update Auth PhotoURL
    Reference ref = FirebaseStorage.instance.ref().child(
      'profiles/${user!.uid}',
    );
    await ref.putFile(_imageFile!);
    String url = await ref.getDownloadURL();
    await user!.updatePhotoURL(url);
    await FirebaseFirestore.instance.collection('users').doc(user!.uid).update({
      'photoUrl': url,
    });
    setState(() => _isUploading = false);
  }

  Future<void> _saveDetails() async {
    await FirebaseFirestore.instance.collection('users').doc(user!.uid).set({
      'name': _nameController.text,
      'address': _addressController.text,
      'age': _ageController.text,
      'email': user?.email,
    }, SetOptions(merge: true));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Details Verified & Saved!")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Verification Profile")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: () => _showPickerOptions(),
              child: CircleAvatar(
                radius: 50,
                backgroundImage: _imageFile != null
                    ? FileImage(_imageFile!)
                    : (user?.photoURL != null
                              ? NetworkImage(user!.photoURL!)
                              : null)
                          as ImageProvider?,
                child: (user?.photoURL == null && _imageFile == null)
                    ? Icon(Icons.camera_alt, size: 40)
                    : null,
              ),
            ),
            if (_isUploading) LinearProgressIndicator(),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(labelText: "Full Name"),
            ),
            TextField(
              controller: _addressController,
              decoration: InputDecoration(labelText: "Address"),
            ),
            TextField(
              controller: _ageController,
              decoration: InputDecoration(labelText: "Age"),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveDetails,
              child: Text("Verify Details"),
            ),
          ],
        ),
      ),
    );
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(Icons.photo_library),
            title: Text("Browse"),
            onTap: () => _pickImage(ImageSource.gallery),
          ),
          ListTile(
            leading: Icon(Icons.photo_camera),
            title: Text("Capture"),
            onTap: () => _pickImage(ImageSource.camera),
          ),
        ],
      ),
    );
  }
}
