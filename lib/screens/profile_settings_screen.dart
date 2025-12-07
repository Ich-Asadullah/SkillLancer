import 'package:flutter/material.dart';
import '../services/json_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';

class ProfileSettingsScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  const ProfileSettingsScreen({super.key, required this.user});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  late TextEditingController _emailController;
  final _formKey = GlobalKey<FormState>();
  bool _isEditingEmail = false;

  final _passFormKey = GlobalKey<FormState>();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.user['email']);
  }
  
  @override
  void dispose() {
    _emailController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _saveEmail() async {
    if (!_formKey.currentState!.validate()) return;
    
    final newEmail = _emailController.text.trim();
    if (newEmail != widget.user['email']) {
      if (await JsonService.isIdentifierTakenByAnotherUser(newEmail, widget.user['username'])) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email is already in use.'), backgroundColor: Colors.red));
        return;
      }
      await JsonService.updateUserEmail(widget.user['username'], newEmail);
      widget.user['email'] = newEmail;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Email updated successfully!'), backgroundColor: Colors.green));
    }
    setState(() { _isEditingEmail = false; });
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text("Change Password", style: TextStyle(color: Colors.white)),
          content: Form(
            key: _passFormKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomTextField(controller: _oldPasswordController, hintText: "Old Password", icon: Icons.lock, isPassword: true),
                const SizedBox(height: 12),
                CustomTextField(controller: _newPasswordController, hintText: "New Password", icon: Icons.lock_outline, isPassword: true),
                const SizedBox(height: 12),
                CustomTextField(controller: _confirmPasswordController, hintText: "Confirm New Password", icon: Icons.lock_outline, isPassword: true,
                  validator: (value) {
                    if (value != _newPasswordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            TextButton(
              onPressed: () async {
                if (_passFormKey.currentState!.validate()) {
                  bool success = await JsonService.changePassword(
                    widget.user['username'],
                    _oldPasswordController.text,
                    _newPasswordController.text,
                  );
                  Navigator.pop(context); 
                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password changed successfully!'), backgroundColor: Colors.green));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to change password. Please check your old password.'), backgroundColor: Colors.red));
                  }
                }
              },
              child: const Text("Submit"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Profile Settings", style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.person, color: Colors.grey[400]),
              title: Text("Username", style: TextStyle(color: Colors.grey[400], fontSize: 12)),
              subtitle: Text(widget.user['username'], style: const TextStyle(color: Colors.white, fontSize: 16)),
            ),
            const Divider(color: Colors.white24),
            _isEditingEmail ? _buildEmailEditor() : _buildEmailDisplay(),
            const Divider(color: Colors.white24),
            const SizedBox(height: 30),
            CustomButton(
              text: "CHANGE PASSWORD",
              onPressed: _showChangePasswordDialog,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailDisplay() {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.email, color: Colors.grey[400]),
      title: Text("Email", style: TextStyle(color: Colors.grey[400], fontSize: 12)),
      subtitle: Text(_emailController.text, style: const TextStyle(color: Colors.white, fontSize: 16)),
      trailing: IconButton(
        icon: const Icon(Icons.edit, color: Colors.blueAccent),
        onPressed: () => setState(() => _isEditingEmail = true),
      ),
    );
  }

  Widget _buildEmailEditor() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("  Edit Email", style: TextStyle(color: Colors.grey[400], fontSize: 12)),
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  controller: _emailController,
                  hintText: "Email Address",
                  icon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.check, color: Colors.green),
                onPressed: _saveEmail,
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red),
                onPressed: () {
                  _emailController.text = widget.user['email'];
                  setState(() => _isEditingEmail = false);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}