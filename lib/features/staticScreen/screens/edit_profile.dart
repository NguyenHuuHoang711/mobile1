import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/widgets.dart';
import 'change_password.dart';
import '../services/user_service.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final userService = Provider.of<UserService>(context, listen: false);
    final body = {
      'first_name': _firstNameController.text.trim(),
      'last_name': _lastNameController.text.trim(),
      'bio': null,
      'avatar_url': null,
      'country': null,
      'phone': null,
    };

    debugPrint('========== UPDATE PROFILE REQUEST ==========>');
    debugPrint(body.toString());

    setState(() => _isSaving = true);
    try {
      final updatedUser = await userService.updateProfile(
        firstName: body['first_name'] ?? '',
        lastName: body['last_name'],
        bio: body['bio'],
        avatarUrl: body['avatar_url'],
      );

      debugPrint('========== UPDATE PROFILE RESPONSE ==========>');
      debugPrint(updatedUser.toJson().toString());

      // refresh UI by setting controller values to returned data
      _firstNameController.text = updatedUser.firstName;
      _lastNameController.text = updatedUser.lastName;

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profile updated')));
      }
    } catch (error) {
      debugPrint('========== UPDATE PROFILE ERROR ==========>');
      debugPrint(error.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Update failed: ${error.toString()}')),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _handleSave,
            child: Text(
              _isSaving ? 'SAVING...' : 'SAVE',
              style: const TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundImage: NetworkImage(
                'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=200',
              ),
            ),
            const SizedBox(height: 30),
            Row(
              children: [
                Expanded(
                  child: CustomTextField(
                    labelText: 'First Name',
                    hintText: 'Yoo',
                    controller: _firstNameController,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: CustomTextField(
                    labelText: 'Last Name',
                    hintText: 'Jin',
                    controller: _lastNameController,
                  ),
                ),
              ],
            ),
            const CustomTextField(
              labelText: 'Password',
              hintText: '••••••',
              isPassword: true,
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ChangePasswordScreen(),
                  ),
                ),
                child: const Text(
                  'Change Password',
                  style: TextStyle(color: primaryColor),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
