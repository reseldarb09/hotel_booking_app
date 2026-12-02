import 'package:flutter/material.dart';

// Login page. StatefulWidget because the show/hide password toggle changes state.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controllers hold the text in each field. Pre-filled with sample values
  // so the screenshot shows a filled-in login form.
  final _emailController =
  TextEditingController(text: 'reselda@herapalacehotel.com');
  final _passwordController = TextEditingController(text: '••••••••');

  // true = password is hidden (dots). Toggled by the eye icon.
  bool _obscurePassword = true;

  // Free the controllers' memory when the page is removed.
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Shortcut to the app theme defined in main.dart.
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea( // Keeps content clear of the notch and status bar
        child: Center(
          // Scrollable so the form isn't cut off when the keyboard opens
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            // Limits the form width for tablets/web
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                // Makes children (banner, fields, buttons) fill the full width
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Hotel banner with rounded corners.
                  // ClipRRect crops the image and overlays to the rounded shape.
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    // Stack layers widgets on top of each other:
                    // 1) photo, 2) dark gradient, 3) text
                    child: Stack(
                      alignment: Alignment.bottomLeft,
                      children: [
                        // Layer 1: hotel photo loaded from the internet
                        Image.network(
                          'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=900&q=80',
                          height: 185,
                          width: double.infinity,
                          fit: BoxFit.cover, // Fill the area, cropping if needed
                          // Fallback shown if there is no internet or the
                          // image fails to load: blue box with a building icon
                          errorBuilder: (_, __, ___) => Container(
                            height: 185,
                            color: theme.colorScheme.primary,
                            child: const Center(
                              child: Icon(Icons.apartment,
                                  size: 64, color: Colors.white),
                            ),
                          ),
                        ),

                        // Layer 2: gradient from transparent (top) to dark (bottom)
                        // so the white text stays readable over the photo
                        Container(
                          height: 185,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.72),
                              ],
                            ),
                          ),
                        ),

                        // Layer 3: hotel name and welcome text, bottom-left
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Small pink brand label with wide letter spacing
                              Text(
                                'HERA PALACE HOTEL',
                                style: TextStyle(
                                  color: Color(0xFFF472B6),
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.5,
                                  fontSize: 12,
                                ),
                              ),
                              // Main greeting
                              Text(
                                'Welcome Back',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28), // Vertical spacing

                  // Email/username field. The "next" action moves focus
                  // to the password field.
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Email or Username',
                      prefixIcon: Icon(Icons.alternate_email),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Password field with a show/hide toggle in the suffix icon
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword, // Hides the text when true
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

                  // "Forgot Password?" aligned to the right.
                  // Empty onPressed because no real logic is needed in this lab.
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text('Forgot Password?'),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Login button. UI only, so it goes straight to the dashboard.
                  // pushReplacementNamed removes the login page from the back
                  // stack so the user can't press "back" to return to it.
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/dashboard');
                    },
                    child: const Text('Log In'),
                  ),
                  const SizedBox(height: 20),

                  // "Don't have an account?" row with a link to Signup
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account?",
                        style: TextStyle(color: Colors.grey.shade700),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacementNamed(context, '/signup');
                        },
                        child: Text(
                          'Sign Up',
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