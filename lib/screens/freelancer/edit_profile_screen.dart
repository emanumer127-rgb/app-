import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../state/auth_state.dart';
import '../services/auth_service.dart';
import 'package:provider/provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _roleController;
  late TextEditingController _bioController;
  late TextEditingController _expController;
  late TextEditingController _rateController;

  @override
  void initState() {
    super.initState();
    final state = AppState();
    _nameController = TextEditingController(text: state.userName);
    _roleController = TextEditingController(text: state.userRole);
    _bioController = TextEditingController(text: state.userBio);
    _expController = TextEditingController(text: state.userExperience);
    _rateController = TextEditingController(text: state.userHourlyRate);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _roleController.dispose();
    _bioController.dispose();
    _expController.dispose();
    _rateController.dispose();
    super.dispose();
  }

  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final authState = context.read<AuthState>();
      final user = authState.currentUser;

      if (user == null) return;

      // 1. Update AppState (Legacy support)
      AppState().updateProfile(
        name: _nameController.text,
        role: _roleController.text,
        bio: _bioController.text,
        experience: _expController.text,
        hourlyRate: _rateController.text,
      );

      // 2. Update Firestore
      await AuthService.updateUser(
        userId: user.id,
        data: {
          'name': _nameController.text,
          'role': _roleController.text,
          'bio': _bioController.text,
          'experience': _expController.text,
          'hourlyRate': _rateController.text,
          'lastUpdated': DateTime.now(),
        },
      );

      // 3. Refresh AuthState to reflect changes
      await authState.initializeAuth();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile Updated Successfully!")),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildField("Full Name", _nameController),
              _buildField("Professional Role", _roleController),
              _buildField("Bio", _bioController, maxLines: 3),
              _buildField("Experience (e.g., 2 Years)", _expController),
              _buildField("Hourly Rate (e.g., \$20/hr)", _rateController),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text("Save Changes"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        validator: (value) =>
            (value == null || value.isEmpty) ? "Required" : null,
      ),
    );
  }
}
