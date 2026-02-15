import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/user_model.dart';
import '../../services/user_service.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  final TextEditingController _nameController = TextEditingController();
  final List<TextEditingController> _contactControllers = [];
  bool _isLoading = false;
  // While editing contacts, avoid overwriting local state from stream updates
  bool _isEditingContacts = false;

  @override
  void dispose() {
    _nameController.dispose();
    for (var controller in _contactControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    
    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: const Center(
          child: Text('Please sign in to view your profile'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: StreamBuilder<UserModel?>(
        stream: _userService.streamUser(currentUser.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading profile',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final user = snapshot.data;
          if (user == null) {
            return const Center(
              child: Text('Profile not found. Please try again.'),
            );
          }

          // Update controllers when user data changes
          _updateControllers(user);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildProfileHeader(user),
                const SizedBox(height: 32),
                _buildNameField(),
                const SizedBox(height: 24),
                _buildEmailField(user.email),
                const SizedBox(height: 32),
                _buildEmergencyContactsSection(),
                const SizedBox(height: 32),
                _buildSaveButton(user.id),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProfileHeader(UserModel user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: Text(
            user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
            style: TextStyle(
              fontSize: 28,
              color: Theme.of(context).colorScheme.onPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Profile',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Manage your personal information',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNameField() {
    return CustomTextField(
      controller: _nameController,
      hintText: 'Your full name',
      prefixIcon: Icons.person_outline,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter your name';
        }
        return null;
      },
    );
  }

  Widget _buildEmailField(String email) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        initialValue: email,
        readOnly: true,
        decoration: InputDecoration(
          hintText: 'Email address',
          hintStyle: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          prefixIcon: Icon(
            Icons.email_outlined,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.primary,
              width: 2,
            ),
          ),
          filled: true,
          fillColor: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildEmergencyContactsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.emergency,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 8),
            Text(
              'Emergency Contacts',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Add contacts to notify in case of emergency',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        if (_contactControllers.isEmpty)
          _buildEmptyContactsState()
        else
          _buildContactsList(),
        const SizedBox(height: 16),
        _buildAddContactButton(),
      ],
    );
  }

  Widget _buildEmptyContactsState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withOpacity(0.5),
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.contact_emergency,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            'No emergency contacts yet',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap "Add Contact" to get started',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactsList() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _contactControllers.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _buildContactField(index),
    );
  }

  Widget _buildContactField(int index) {
    return Row(
      children: [
        Expanded(
          child: CustomTextField(
            controller: _contactControllers[index],
            hintText: 'Contact ${index + 1} (name or phone)',
            prefixIcon: Icons.contact_phone_outlined,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Contact cannot be empty';
              }
              return null;
            },
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          onPressed: () => _removeContact(index),
          icon: Icon(
            Icons.delete_outline,
            color: Theme.of(context).colorScheme.error,
          ),
          tooltip: 'Remove contact',
        ),
      ],
    );
  }

  Widget _buildAddContactButton() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: _addContact,
        icon: const Icon(Icons.add),
        label: const Text('Add Contact'),
      ),
    );
  }

  Widget _buildSaveButton(String userId) {
    return SizedBox(
      width: double.infinity,
      child: CustomButton(
        text: 'Save Profile',
        onPressed: () => _saveProfile(userId),
        isLoading: _isLoading,
      ),
    );
  }

  void _updateControllers(UserModel user) {
    // Update name controller if different
    if (_nameController.text != user.name) {
      _nameController.text = user.name;
    }

    // If user is currently editing contacts (added/removed/changed locally),
    // do not override the local controllers from the stream snapshot.
    if (_isEditingContacts) return;

    // Update contact controllers if different (when not editing)
    if (_contactControllers.length != user.emergencyContacts.length ||
        !_controllersMatchContacts(user.emergencyContacts)) {
      // Dispose existing controllers
      for (var controller in _contactControllers) {
        controller.dispose();
      }
      _contactControllers.clear();

      // Create new controllers for contacts
      for (var contact in user.emergencyContacts) {
        _contactControllers.add(TextEditingController(text: contact));
      }
    }
  }

  bool _controllersMatchContacts(List<String> contacts) {
    if (_contactControllers.length != contacts.length) return false;
    for (int i = 0; i < contacts.length; i++) {
      if (_contactControllers[i].text != contacts[i]) return false;
    }
    return true;
  }

  void _addContact() {
    setState(() {
      _contactControllers.add(TextEditingController());
      _isEditingContacts = true;
    });
  }

  void _removeContact(int index) {
    setState(() {
      _contactControllers[index].dispose();
      _contactControllers.removeAt(index);
      _isEditingContacts = true;
    });
  }

  Future<void> _saveProfile(String userId) async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Validate and get non-empty contacts
      final contacts = _contactControllers
          .map((controller) => controller.text.trim())
          .where((contact) => contact.isNotEmpty)
          .toList();

      // Check if any field has empty contacts when controllers exist
      final hasEmptyFields = _contactControllers.any((controller) => controller.text.trim().isEmpty);
      if (hasEmptyFields) {
        throw Exception('Please fill in all contact fields or remove empty ones');
      }

      // Update emergency contacts
      await _userService.updateEmergencyContacts(userId, contacts);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Profile saved successfully!'),
            backgroundColor: Theme.of(context).colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
        // Reset editing flag; controllers will refresh from the stream
        _isEditingContacts = false;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save profile: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}