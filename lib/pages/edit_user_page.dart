import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/User.dart';
import '../providers/user_provider.dart';


class EditUserPage extends StatefulWidget {
  final UserModel user;
  const EditUserPage({super.key, required this.user});

  @override
  State<EditUserPage> createState() => _EditUserPageState();
}

class _EditUserPageState extends State<EditUserPage> {
  late TextEditingController name;
  late TextEditingController email;
  late TextEditingController phone;
  File? image;

  @override
  void initState() {
    super.initState();
    name = TextEditingController(text: widget.user.name);
    email = TextEditingController(text: widget.user.email);
    phone = TextEditingController(text: widget.user.phone);
  }

  Future<void> pickImage() async {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery);
    if (x != null) setState(() => image = File(x.path));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<UserProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Edit User")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickImage,
              child: CircleAvatar(
                radius: 40,
                backgroundImage: image != null
                    ? FileImage(image!)
                    : widget.user.imageFile != null
                    ? FileImage(widget.user.imageFile!)
                    : null,
                child: (image == null &&
                    widget.user.imageFile == null)
                    ? const Icon(Icons.camera_alt)
                    : null,
              ),
            ),
            TextField(controller: name, decoration: const InputDecoration(labelText: "Name")),
            TextField(controller: email, decoration: const InputDecoration(labelText: "Email")),
            TextField(controller: phone, decoration: const InputDecoration(labelText: "Phone")),
            const SizedBox(height: 20),
            ElevatedButton(
              child: const Text("UPDATE"),
              onPressed: () async {
                await provider.updateUser(
                  id: widget.user.id,
                  name: name.text,
                  email: email.text,
                  phone: phone.text,
                  image: image,
                );
                Navigator.pop(context);
              },
            )
          ],
        ),
      ),
    );
  }
}
