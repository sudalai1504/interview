import 'dart:io';
import 'package:fget/providers/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';


class AddUserPage extends StatefulWidget {
  const AddUserPage({super.key});

  @override
  State<AddUserPage> createState() => _AddUserPageState();
}

class _AddUserPageState extends State<AddUserPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final phone = TextEditingController();
  File? image;

  Future<void> pickImage() async {
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (x != null) setState(() => image = File(x.path));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<UserProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("Add User")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: pickImage,
              child: CircleAvatar(
                radius: 40,
                backgroundImage:
                image != null ? FileImage(image!) : null,
                child:
                image == null ? const Icon(Icons.camera_alt) : null,
              ),
            ),
            TextField(controller: name, decoration: const InputDecoration(labelText: "Name")),
            TextField(controller: email, decoration: const InputDecoration(labelText: "Email")),
            TextField(controller: phone, decoration: const InputDecoration(labelText: "Phone")),
            ElevatedButton(
              child: const Text("ADD"),
              onPressed: () {
                if (image == null) return;
                provider.addUser(
                  name: name.text,
                  email: email.text,
                  phone: phone.text,
                  image: image!,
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
