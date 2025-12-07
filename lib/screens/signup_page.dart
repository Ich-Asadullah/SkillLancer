
import 'package:flutter/material.dart';
import '../services/json_service.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/custom_button.dart';
import 'login_page.dart';

class SignupPage extends StatefulWidget {
  final String userType;

  const SignupPage({super.key, required this.userType});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage>
    with SingleTickerProviderStateMixin {
  final usernameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );
    _animationController.forward();
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _createAccount() async {
    // 1. Validate that all fields are filled
    if (usernameController.text.isEmpty || emailController.text.isEmpty || passwordController.text.isEmpty || confirmController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields'), backgroundColor: Colors.orange));
      return;
    }

    // 2. Validate email format
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(emailController.text)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // 3. Validate that passwords match
    if (passwordController.text != confirmController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // 4. Check if the username or email already exists
    bool userAlreadyExists = await JsonService.userExists(
      usernameController.text,
      emailController.text,
    );
    if (userAlreadyExists) {
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Username or Email is already taken'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Map<String, dynamic> newUser = {
      'username': usernameController.text,
      'email': emailController.text,
      'password': passwordController.text,
      'userType': widget.userType,
    };

    await JsonService.saveUser(newUser);

    if (widget.userType == 'Freelancer') {
      await JsonService.createFreelancerProfile(usernameController.text);
    } else if (widget.userType == 'Client') {
      await JsonService.createClientProfile(usernameController.text);
    }

    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created successfully! Please log in.'), backgroundColor: Colors.green));
    Navigator.pushReplacement(context, PageRouteBuilder(pageBuilder: (_, __, ___) => LoginPage(userType: widget.userType), transitionsBuilder: (_, animation, __, child) => FadeTransition(opacity: animation, child: child)));
  }

  @override
  Widget build(BuildContext context) {
    final userType = widget.userType;
    final screenTitle =
        "${userType[0].toUpperCase()}${userType.substring(1)} Sign Up";

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          screenTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                color: Colors.blueAccent,
                                blurRadius: 15.0,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),
                        Container(
                          padding: const EdgeInsets.all(24.0),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade900.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.blueAccent.withOpacity(0.4),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blueAccent.withOpacity(0.25),
                                blurRadius: 25,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              CustomTextField(
                                controller: usernameController,
                                hintText: 'Username',
                                icon: Icons.person_outline, keyboardType: TextInputType.text,
                              ),
                              const SizedBox(height: 16),
                              CustomTextField(
                                controller: emailController,
                                hintText: 'Email',
                                icon: Icons.email_outlined, keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 16),
                              CustomTextField(
                                controller: passwordController,
                                hintText: 'Password',
                                icon: Icons.lock_outline,
                                isPassword: true, keyboardType: TextInputType.visiblePassword,
                              ),
                              const SizedBox(height: 16),
                              CustomTextField(
                                controller: confirmController,
                                hintText: 'Confirm Password',
                                icon: Icons.lock_outline,
                                isPassword: true, keyboardType: TextInputType.visiblePassword,
                              ),
                              const SizedBox(height: 25),
                              CustomButton(
                                text: "CREATE ACCOUNT",
                                onPressed: _createAccount,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            "Already have an account? Log in",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 10,
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 30,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
