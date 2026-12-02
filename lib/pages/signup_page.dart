import 'package:flutter/material.dart';

// Signup page. StatefulWidget because the page has changing state
// (the show/hide password toggles).
class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  // Controllers read and control the text typed in each field.
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // true = password is hidden (dots). Toggled by the eye icon.
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  // Called when the page is removed. Controllers must be disposed
  // to free memory and avoid leaks.
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Shortcut to the theme defined in main.dart (colors, text styles).
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea( // Keeps content clear of the notch and status bar
        child: Center(
          // Scrollable so the form isn't cut off when the keyboard opens
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            // Limits the form width so it looks good on tablets/web too
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                // Makes children (fields, buttons) fill the full width
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Circular logo badge: light pink circle with a hotel icon
                  Container(
                    height: 76,
                    width: 76,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.hotel_class_rounded,
                      size: 38,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(height: 20), // Vertical spacing

                  // Page title
                  Text(
                    'Create Account',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Subtitle / tagline
                  Text(
                    'Join Hera Palace Hotel for exclusive stays and member perks',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Full name field. The "next" action moves focus to the next field.
                  TextField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      hintText: 'e.g. Reselda Anak Robie',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Email field. The email keyboard type shows the @ key.
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email Address',
                      hintText: 'name@example.com',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Password field with a show/hide toggle in the suffix icon
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword, // Hides the text when true
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        // Icon changes depending on the current state
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        // setState rebuilds the page with the flipped value
                        onPressed: () {
                          setState(() => _obscurePassword = !_obscurePassword);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Confirm password field (has its own separate toggle)
                  TextField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirm,
                    decoration: InputDecoration(
                      labelText: 'Confirm Password',
                      prefixIcon: const Icon(Icons.verified_user_outlined),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscureConfirm
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                        onPressed: () {
                          setState(() => _obscureConfirm = !_obscureConfirm);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Signup button. UI only for this lab, so it goes straight to
                  // the dashboard. pushReplacementNamed removes this page from
                  // the back stack so the user can't go "back" to signup.
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/dashboard');
                    },
                    child: const Text('Sign Up'),
                  ),
                  const SizedBox(height: 16),

                  // "Already have an account?" row with a link to Login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account?',
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacementNamed(context, '/login');
                        },
                        child: Text(
                          'Log In',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}