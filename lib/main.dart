import 'package:bhumigold/aboutus.dart';
import 'package:bhumigold/adminscreen.dart';
import 'package:bhumigold/bank_payment.dart';
import 'package:bhumigold/mpin.dart';
import 'package:bhumigold/product_details.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'utils/screen_security.dart';
import 'providers/cart_provider.dart';
import 'package:marquee/marquee.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

class GlobalData {
  static String? userEmail;
}

class UserSession {
  static String? email;

  static void setEmail(String userEmail) {
    email = userEmail;
  }

  static String? getEmail() {
    return email;
  }

  static void clear() {
    email = null;
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Prevent screenshots and screen recording
  // await ScreenSecurity.enableProtection();
  await ScreenSecurity.disableProtection();

  await Firebase.initializeApp(
      options: const FirebaseOptions(
          apiKey: "AIzaSyAH5rTugH6aOSWNcPAIkfmc7_c6e5Nzn4U",
          authDomain: "bhumobileapp.firebaseapp.com",
          projectId: "bhumobileapp",
          storageBucket: "bhumobileapp.firebasestorage.app",
          messagingSenderId: "45494962654",
          appId: "1:45494962654:web:fefa9b7781f6aed18e354f",
          measurementId: "G-7PZBX9YC9X"));
  runApp(
    ChangeNotifierProvider(
      create: (context) => CartProvider()..loadCart(),
      child: MaterialApp(
        home: checkLogin() ? const AuthWrapper() : LoginPage(),
        debugShowCheckedModeBanner: false,
      ),
    ),
  );
}

bool checkLogin() {
  final user = FirebaseAuth.instance.currentUser;
  if (user != null && user.email != null) {
    UserSession.setEmail(user.email!);
    GlobalData.userEmail = user.email!;
    return true;
  }
  return false;
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _isMpinSet = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _checkMpinStatus();
  }

  Future<void> _checkMpinStatus() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isMpinSet = prefs.getString('mpin') != null;
      _isLoading = false;
    });
  }

  void _handleVerificationComplete(bool success) {
    if (success) {
      // On successful MPIN verification, navigate to UserScreen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => UserScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!_isMpinSet) {
      // If MPIN is not set, show MPIN setup page
      return MPinSetupPage(
        mode: MPinPageMode.setup,
        onVerificationComplete: (success) {
          if (success) {
            // After setting up MPIN, go to UserScreen
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => UserScreen()),
            );
          }
        },
      );
    }

    // If MPIN is set, show verification page
    return MPinSetupPage(
      mode: MPinPageMode.verify,
      onVerificationComplete: _handleVerificationComplete,
    );
  }
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login Page',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class UserForm extends StatefulWidget {
  @override
  _UserFormState createState() => _UserFormState();
}

class _UserFormState extends State<UserForm> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final numberController = TextEditingController();
  final addressController = TextEditingController();
  final panController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Create Account",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/1.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Page title
                  Text(
                    "Register for BhumiGold App",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: const Color.fromARGB(255, 191, 89, 0),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  Text(
                    "Please fill in your details",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 30),
                  // Full Name
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        labelStyle: TextStyle(color: Colors.amber[100]),
                        prefixIcon:
                            Icon(Icons.person, color: Colors.amber[100]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.5),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.amber[600]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: Colors.amber[400]!, width: 2),
                        ),
                      ),
                      style: TextStyle(color: Colors.white),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter your name'
                          : null,
                    ),
                  ),
                  SizedBox(height: 16), // Phone Number
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: numberController,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        labelStyle: TextStyle(color: Colors.amber[100]),
                        prefixIcon: Icon(Icons.phone, color: Colors.amber[100]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.5),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.amber[600]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: Colors.amber[400]!, width: 2),
                        ),
                      ),
                      style: TextStyle(color: Colors.white),
                      keyboardType: TextInputType.phone,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter your phone number'
                          : null,
                    ),
                  ),
                  SizedBox(height: 16), // Email Address
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: 'Email Address',
                        labelStyle: TextStyle(color: Colors.amber[100]),
                        prefixIcon: Icon(Icons.email, color: Colors.amber[100]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.5),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.amber[600]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: Colors.amber[400]!, width: 2),
                        ),
                      ),
                      style: TextStyle(color: Colors.white),
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) =>
                          value == null || value.isEmpty || !value.contains('@')
                              ? 'Please enter a valid email'
                              : null,
                    ),
                  ),
                  const SizedBox(height: 16), // Password
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        labelStyle: TextStyle(color: Colors.amber[100]),
                        prefixIcon: Icon(Icons.lock, color: Colors.amber[100]),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.amber[100],
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.5),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.amber[600]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: Colors.amber[400]!, width: 2),
                        ),
                      ),
                      style: TextStyle(color: Colors.white),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters long';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(height: 16), // Confirm Password
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: confirmPasswordController,
                      obscureText: _obscureConfirmPassword,
                      decoration: InputDecoration(
                        labelText: 'Confirm Password',
                        labelStyle: TextStyle(color: Colors.amber[100]),
                        prefixIcon:
                            Icon(Icons.lock_outline, color: Colors.amber[100]),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: Colors.amber[100],
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureConfirmPassword =
                                  !_obscureConfirmPassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.5),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.amber[600]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: Colors.amber[400]!, width: 2),
                        ),
                      ),
                      style: const TextStyle(color: Colors.white),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please confirm your password';
                        }
                        if (value != passwordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(height: 16), // Address
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: addressController,
                      decoration: InputDecoration(
                        labelText: 'Address',
                        labelStyle: TextStyle(color: Colors.amber[100]),
                        prefixIcon: Icon(Icons.home, color: Colors.amber[100]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.5),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.amber[600]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: Colors.amber[400]!, width: 2),
                        ),
                      ),
                      style: TextStyle(color: Colors.white),
                      maxLines: 2,
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter your address'
                          : null,
                    ),
                  ),
                  SizedBox(height: 16), // PAN Card Number
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: panController,
                      decoration: InputDecoration(
                        labelText: 'PAN Card Number',
                        labelStyle: TextStyle(color: Colors.amber[100]),
                        prefixIcon: Icon(Icons.card_membership,
                            color: Colors.amber[100]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        filled: true,
                        fillColor: Colors.black.withOpacity(0.5),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.amber[600]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              BorderSide(color: Colors.amber[400]!, width: 2),
                        ),
                      ),
                      style: TextStyle(color: Colors.white),
                      textCapitalization: TextCapitalization.characters,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your PAN number';
                        }
                        // Basic PAN validation (10 characters)
                        if (value.length != 10) {
                          return 'PAN number must be 10 characters';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(height: 24),
                  // Register Button
                  ElevatedButton(
                    onPressed: _isLoading ? null : _registerUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber[800],
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'CREATE ACCOUNT',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),

                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => AboutPage()),
                      );
                    },
                    child: const Text("View About Us"),
                  ),

                  // Back to Login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Already have an account?",
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text(
                          "Log In",
                          style: TextStyle(
                            color: Colors.amber[800],
                            fontWeight: FontWeight.bold,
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

  Future<void> _registerUser() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Create user in Firebase Auth

      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      // Save user data to Firestore
      await FirebaseFirestore.instance
          .collection('UserData')
          .doc(emailController.text)
          .set({
        'name': nameController.text,
        'number': numberController.text,
        'email': emailController.text,
        'address': addressController.text,
        'panCard': panController.text,
        'balance': 0,
        'gold': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Account created successfully!')),
      );

      // Navigate back to login page
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Registration failed. Please try again.';

      if (e.code == 'weak-password') {
        errorMessage = 'The password provided is too weak.';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'This email is already in use.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
}

// Placeholder for your user and admin screens
class LoginPage extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _loading = false;
  bool _obscurePassword = true;

  // Animation Controller
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      // Define admin credentials
      const aeu = "admin123@gmail.com";
      const apu = "admin@123";

      String email = emailController.text.trim();
      String password = passwordController.text.trim();

      // Check if admin credentials were used
      bool isAdmin = (email == aeu && password == apu);

      // Skip Firebase authentication for admin
      if (!isAdmin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }

      // Set session data
      UserSession.setEmail(email);
      GlobalData.userEmail = email;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                isAdmin ? "Admin login successful!" : "Login successful!")),
      );

      // Navigate based on user type
      if (isAdmin) {
        print("Navigating to AdminScreen");
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const AdminScreen()));
      } else {
        print("Navigating to UserScreen");
        // await Navigator.push(
        //     context,
        //     MaterialPageRoute(
        //       builder: (context) => MPinSetupPage(
        //         firstTimeSetup: true,
        //       ),
        //     ));
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => UserScreen()));
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = "Login failed. Please try again.";

      if (e.code == 'user-not-found') {
        errorMessage = 'No user found with this email.';
      } else if (e.code == 'wrong-password') {
        errorMessage = 'Incorrect password.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error during login: ${e.toString()}")),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/1.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        IconButton(
                            onPressed: () {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AboutPage(),
                                  ));
                            },
                            icon: Icon(Icons.help)),
                        // App logo or icon - Wrap with ScaleTransition for extra effect
                        ScaleTransition(
                          scale:
                              _fadeAnimation, // Reuse fade animation for simplicity
                          child: Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 15,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Container(
                              child: Image.asset(
                                'assets/images/logo.png',
                                width: 80,
                                height: 80,
                                color: Colors.amber[600], // Optional
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 24),

                        // App title
                        Text(
                          "Bhumi Gold App",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            shadows: [
                              Shadow(
                                offset: Offset(1, 1),
                                blurRadius: 3.0,
                                color: Colors.black.withOpacity(0.5),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 40),

                        // Email field
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextFormField(
                            controller: emailController,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              labelStyle: TextStyle(color: Colors.amber[100]),
                              prefixIcon:
                                  Icon(Icons.email, color: Colors.amber[100]),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.black.withOpacity(0.5),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.amber[600]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: Colors.amber[400]!, width: 2),
                              ),
                            ),
                            style: TextStyle(color: Colors.white),
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) => value == null ||
                                    value.isEmpty ||
                                    !value.contains('@')
                                ? 'Please enter a valid email'
                                : null,
                          ),
                        ),
                        SizedBox(height: 20),

                        // Password field
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: TextFormField(
                            controller: passwordController,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              labelStyle: TextStyle(color: Colors.amber[100]),
                              prefixIcon:
                                  Icon(Icons.lock, color: Colors.amber[100]),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.amber[100],
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              filled: true,
                              fillColor: Colors.black.withOpacity(0.5),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide:
                                    BorderSide(color: Colors.amber[600]!),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                    color: Colors.amber[400]!, width: 2),
                              ),
                            ),
                            style: TextStyle(color: Colors.white),
                            obscureText: _obscurePassword,
                            validator: (value) => value == null || value.isEmpty
                                ? 'Please enter your password'
                                : null,
                          ),
                        ),

                        // Forgot password link
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              // TODO: Implement forgot password functionality
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        'Forgot password functionality coming soon')),
                              );
                            },
                            child: Text(
                              "Forgot Password?",
                              style: TextStyle(
                                color: Colors.amber[100],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 24),

                        // Login button
                        Container(
                          height: 55,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                            gradient: LinearGradient(
                              colors: [Colors.blue[600]!, Colors.blue[800]!],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: ElevatedButton(
                            onPressed: _loading ? null : _login,
                            child: _loading
                                ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    'LOGIN',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 30),

                        // Create account link
                        Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 12, horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Don't have an account?",
                                style: TextStyle(color: Colors.white),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => UserForm()),
                                  );
                                },
                                child: Text(
                                  "Create",
                                  style: TextStyle(
                                    color: Colors.amber[300],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class UserScreen extends StatefulWidget {
  @override
  _UserScreenState createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  double? _goldRate;
  double _balance = 0;
  bool _isLoading = true;
  final PageController _pageController = PageController();
  int _currentPage = 0;
  List<String> _imageUrls = [];
  Timer? _timer;
  String _marqueeText = " ";
  bool isVerifiedUser = false;
  final TextEditingController _categoryController = TextEditingController();
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    _fetchMarqueeText();
    _fetchGoldRate();
    _fetchUserData();
    _loadCarouselImages();

    Timer.periodic(Duration(seconds: 120), (timer) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> _fetchMarqueeText() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('adminSettings')
          .doc('config')
          .get();

      if (doc.exists && doc['titleText'] != null) {
        setState(() {
          _marqueeText = doc['titleText'];
        });
      }
    } catch (e) {
      print("Error fetching marquee text: $e");
    }
  }

  Future<void> _fetchGoldRate() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('goldRate')
          .doc('current')
          .get();

      if (doc.exists && doc['rate'] != null) {
        setState(() {
          _goldRate = doc['rate'].toDouble();
        });
      } else {
        setState(() {
          _goldRate = null;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching gold rate')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _fetchUserData() async {
    if (GlobalData.userEmail == null) return;

    final userDoc = await FirebaseFirestore.instance
        .collection('UserData')
        .doc(GlobalData.userEmail)
        .get();

    setState(() {
      _balance = (userDoc['balance'] ?? 0).toDouble();
      try {
        isVerifiedUser = userDoc.get('isVerified') as bool;
      } catch (e) {
        isVerifiedUser = false;
      }
    });
  }

  Future<void> _loadCarouselImages() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('carouselImages')
          .orderBy('createdAt', descending: true)
          .get();

      setState(() {
        _imageUrls = snapshot.docs
            .map((doc) => doc['imageUrl'] as String)
            .where((url) => url.isNotEmpty)
            .toList();
      });

      if (_imageUrls.isNotEmpty) {
        _timer = Timer.periodic(Duration(seconds: 7), (timer) {
          if (_pageController.hasClients) {
            _currentPage = (_currentPage + 1) % _imageUrls.length;
            _pageController.animateToPage(
              _currentPage,
              duration: Duration(milliseconds: 500),
              curve: Curves.easeInOut,
            );
          }
        });
      }
    } catch (e) {
      print('Error loading carousel images: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading images')),
      );
    }
  }

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  Future<void> _addCategory() async {
    final name = _categoryController.text.trim();
    if (name.isEmpty || _selectedImage == null) return;

    final ref = FirebaseStorage.instance
        .ref()
        .child('category_images')
        .child('${DateTime.now().millisecondsSinceEpoch}.jpg');

    await ref.putFile(_selectedImage!);
    final imageUrl = await ref.getDownloadURL();

    await FirebaseFirestore.instance.collection('categories').add({
      'name': name,
      'imageUrl': imageUrl,
      'imagePath': ref.fullPath,
    });

    _categoryController.clear();
    setState(() {
      _selectedImage = null;
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Category added')));
  }

  Future<void> _deleteCategory(String docId, String imagePath) async {
    try {
      await FirebaseStorage.instance.ref(imagePath).delete();
    } catch (e) {
      print("Image delete error: $e");
    }

    await FirebaseFirestore.instance
        .collection('categories')
        .doc(docId)
        .delete();

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Category deleted')));
  }

  @override
  void dispose() {
    _pageController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: NavBar(isVerified: isVerifiedUser),
      appBar: AppBar(
        title: Text('Bhumi Gold App', style: TextStyle(color: Colors.white)),
        backgroundColor: Color(0xFF6A452C),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: isVerifiedUser
            ? [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Row(
                    children: [
                      Text(
                        '₹${_balance.toStringAsFixed(2)}',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: Icon(Icons.add_circle_outline),
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => AddMoneyPagen()),
                          );
                          _fetchUserData();
                        },
                      ),
                    ],
                  ),
                ),
              ]
            : null,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.amber[100]!, Colors.amber[50]!],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Marquee
              Container(
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.amber[800],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Marquee(
                  text: _marqueeText,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  scrollAxis: Axis.horizontal,
                  blankSpace: 20.0,
                  velocity: 30.0,
                ),
              ),
              SizedBox(height: 16),

              // Gold Rate Card
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Container(
                  padding: const EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.amber[800]!, Colors.amber[600]!],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.stacked_line_chart_rounded,
                          color: Colors.white, size: 30),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Today's Gold Rate",
                              style: TextStyle(color: Colors.white)),
                          SizedBox(height: 4),
                          _isLoading
                              ? CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white))
                              : Text(
                                  _goldRate != null
                                      ? '₹${_goldRate!.toStringAsFixed(2)} - 22kt'
                                      : 'N/A',
                                  style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),
              if (!isVerifiedUser)
              Card(
                color: Colors.blue[50],
                margin: const EdgeInsets.all(12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      // Info Text
                      Expanded(
                        child: Text(
                          "This app is only for showcasing our ornaments. "
                          "If you want to buy anything, please visit our store.",
                          style: TextStyle(
                            color: Colors.blue[900],
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      // Location / Open Profile Button
                      IconButton(
                        icon: const Icon(Icons.location_on, color: Colors.blue),
                        onPressed: () async {
                          String loc =
                              "https://maps.app.goo.gl/9HG87DtMXWsBnRBb8";
                          final Uri instaUri = Uri.parse(loc);
                          if (await canLaunchUrl(instaUri)) {
                            launchUrl(instaUri);
                          }
                        },
                        tooltip: "Visit Store Profile",
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Carousel
              if (_imageUrls.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Latest Collection',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.amber[800])),
                    SizedBox(height: 12),
                    Container(
                      height: 200,
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _imageUrls.length,
                        itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(
                              _imageUrls[index],
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                width: 100,
                                height: 100,
                                color: Colors.grey[300],
                                child: Icon(Icons.image_not_supported,
                                    color: Colors.grey),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              SizedBox(height: 30),

              // Category Grid Cards
              Text('Categories',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.amber[800])),
              SizedBox(height: 10),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('categories')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting)
                    return Center(child: CircularProgressIndicator());

                  final docs = snapshot.data?.docs ?? [];

                  if (docs.isEmpty) return Text("No categories found.");

                  return GridView.builder(
                    itemCount: docs.length,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 1,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1 / 1,
                    ),
                    itemBuilder: (context, index) {
                      final cat = docs[index];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductListWithFilterPagee(
                                selectedCategory: cat['name'],
                              ),
                            ),
                          );
                        },
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.vertical(
                                      top: Radius.circular(16)),
                                  child: Image.network(
                                    cat['imageUrl'],
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) =>
                                            Container(
                                      width: 100,
                                      height: 100,
                                      color: Colors.grey[300],
                                      child: Icon(Icons.image_not_supported,
                                          color: Colors.grey),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  cat['name'],
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NavBar extends StatefulWidget {
  final bool isVerified; // new property

  const NavBar({Key? key, this.isVerified = false}) : super(key: key);

  @override
  _NavBarState createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> with TickerProviderStateMixin {
  String userEmail = 'Loading...';
  late AnimationController _tapAnimationController;
  late AnimationController _listAnimationController;
  late List<Animation<Offset>> _slideAnimations;
  int _selectedIndex = -1;
  bool isVerifiedUser = false;

  List<IconData> _icons = [];

  @override
  void initState() {
    super.initState();
    fetchUserEmail();
    isVerifiedUser = widget.isVerified;
    _icons = [
      Icons.gif_outlined, // All Products
      if (isVerifiedUser) ...[
        Icons.calculate, // Gold Calculator
        Icons.currency_exchange, // Buy/Sell Gold
        Icons.security_rounded
      ], // MPIN
      Icons.person, // Profile
      Icons.description, // Terms & Conditions
      Icons.help, // About
      Icons.logout, // Logout
    ];
    // Controller for tap animation
    _tapAnimationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 150),
    );

    // Controller for list animation
    _listAnimationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 500),
    );

    // Create staggered animations for list items
    _slideAnimations = List.generate(
      _icons.length,
      (index) => Tween<Offset>(
        begin: Offset(-1.0, 0.0),
        end: Offset.zero,
      ).animate(CurvedAnimation(
        parent: _listAnimationController,
        curve: Interval(
          index * (1.0 / _icons.length) * 0.6,
          (index + 1) * (1.0 / _icons.length),
          curve: Curves.easeOutCubic,
        ),
      )),
    );

    _listAnimationController.forward();
  }

  @override
  void dispose() {
    _tapAnimationController.dispose();
    _listAnimationController.dispose();
    super.dispose();
  }

  void fetchUserEmail() {
    String? email = UserSession.getEmail();
    setState(() {
      userEmail = email ?? 'No email found';
    });
  }

  Widget _buildAnimatedListTile({
    required int index,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    required Animation<Offset> slideAnimation,
  }) {
    return SlideTransition(
      position: slideAnimation,
      child: MouseRegion(
        onEnter: (_) => setState(() => _selectedIndex = index),
        onExit: (_) => setState(() => _selectedIndex = -1),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          decoration: BoxDecoration(
            gradient: _selectedIndex == index
                ? LinearGradient(
                    colors: [Colors.amber.shade300, Colors.amber.shade100],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  )
                : null,
            borderRadius: BorderRadius.circular(8.0),
          ),
          margin: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: ListTile(
            leading: AnimatedContainer(
              duration: Duration(milliseconds: 200),
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: _selectedIndex == index
                    ? Colors.amber[800]
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color:
                    _selectedIndex == index ? Colors.white : Colors.amber[800],
              ),
            ),
            title: Text(
              title,
              style: TextStyle(
                fontWeight: _selectedIndex == index
                    ? FontWeight.bold
                    : FontWeight.normal,
                color: _selectedIndex == index
                    ? Colors.amber[800]
                    : Colors.black87,
              ),
            ),
            onTap: () {
              _tapAnimationController.forward().then((_) {
                _tapAnimationController.reverse();
                onTap();
              });
            },
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Navigation destinations with their actions
    final navItems = [
      {
        'title': "All Products",
        'action': () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => ProductListWithFilterPagee()),
          );
        },
      },
      if (isVerifiedUser) ...[
        {
          'title': "Gold Calculator",
          'action': () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => GoldRateCalculator()),
            );
          },
        },
        {
          'title': "Buy/Sell Gold",
          'action': () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => BuySellGoldPage()),
            );
          },
        },
        {
          'title': "MPIN",
          'action': () {
            Navigator.pop(context);
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MPinSetupPage()),
            );
          },
        },
      ],
      {
        'title': "Profile",
        'action': () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ProfileScreen()),
          );
        },
      },
      {
        'title': "Terms & Conditions",
        'action': () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => UserTermsAndConditionsPage()),
          );
        },
      },
      {
        'title': "About",
        'action': () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AboutPage()),
          );
        },
      },
      {
        'title': "Logout",
        'action': () {
          handleLogOut(context);
        },
      },
    ];

    return Drawer(
      elevation: 16.0,
      backgroundColor: Colors.amber[50],
      child: Column(
        children: [
          // Header with user info
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.amber[800]!, Colors.amber[600]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.amber.withOpacity(0.5),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: UserAccountsDrawerHeader(
              decoration: BoxDecoration(
                color: Colors.transparent,
              ),
              accountName: Text("Welcome 👋",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              accountEmail: Text(userEmail),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Colors.amber[800], size: 40),
              ),
            ),
          ),
          SizedBox(height: 8),

          // Navigation items
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(vertical: 8),
              itemCount: _icons.length,
              itemBuilder: (context, index) {
                // Add divider before Logout
                if (index == _icons.length - 1) {
                  return Column(
                    children: [
                      Divider(thickness: 1, color: Colors.amber[200]),
                      _buildAnimatedListTile(
                        index: index,
                        icon: _icons[index],
                        title: navItems[index]['title'] as String,
                        onTap: navItems[index]['action'] as VoidCallback,
                        slideAnimation: _slideAnimations[index],
                      ),
                    ],
                  );
                }

                return _buildAnimatedListTile(
                  index: index,
                  icon: _icons[index],
                  title: navItems[index]['title'] as String,
                  onTap: navItems[index]['action'] as VoidCallback,
                  slideAnimation: _slideAnimations[index],
                );
              },
            ),
          ),

          // Footer with app version
          Container(
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.amber[100],
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.verified, color: Colors.amber[800]),
                SizedBox(width: 8),
                Text(
                  'Bhumi Gold App v1.1',
                  style: TextStyle(
                    color: Colors.amber[800],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void handleLogOut(BuildContext context) async {
  FirebaseAuth.instance.signOut(); // Sign out the user
  UserSession.clear(); // Clear the session
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('mpin');
  await prefs.remove('biometric_enabled');
  await prefs.remove('mpin_enabled');
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (context) => LoginPage()),
  );
}

class UserTermsAndConditionsPage extends StatefulWidget {
  @override
  _UserTermsAndConditionsPageState createState() =>
      _UserTermsAndConditionsPageState();
}

class _UserTermsAndConditionsPageState
    extends State<UserTermsAndConditionsPage> {
  List<String> _terms = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchTerms();
  }

  void _fetchTerms() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('appSettings')
          .doc('terms')
          .get();
      if (doc.exists && doc['content'] != null) {
        setState(() {
          _terms = List<String>.from(doc['content']);
        });
      }
    } catch (e) {
      print("Error fetching terms: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Terms & Conditions",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Color(0xFF6A452C),
        foregroundColor: Colors.white,
        // Consistent with your app theme
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.amber[100]!, Colors.amber[50]!],
          ),
        ),
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.amber[800]!),
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Card(
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: ListView.builder(
                      itemCount: _terms.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${_terms[index]}",
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[800],
                                  height: 1.5,
                                ),
                              ),
                              if (index < _terms.length - 1)
                                Divider(
                                  color: Colors.amber[200],
                                  thickness: 1,
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class BuySellGoldPage extends StatefulWidget {
  @override
  _BuySellGoldPageState createState() => _BuySellGoldPageState();
}

class _BuySellGoldPageState extends State<BuySellGoldPage> {
  double? _goldRate;
  double _balance = 0;
  double _userGold = 0;
  double _calculatedTotal = 0;
  bool _isLoading = true;

  final TextEditingController _moneyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchGoldRate();
    _fetchUserData();
    _moneyController.addListener(_calculateTotal);
  }

  @override
  void dispose() {
    _moneyController.removeListener(_calculateTotal);
    _moneyController.dispose();
    super.dispose();
  }

  void _calculateTotal() {
    final text = _moneyController.text.trim();
    final money = double.tryParse(text);
    if (_goldRate != null && money != null && _goldRate! > 0) {
      setState(() {
        _calculatedTotal = money / _goldRate!;
        _calculatedTotal = _calculatedTotal * 10;
      });
    } else {
      setState(() {
        _calculatedTotal = 0;
      });
    }
  }

  Future<void> _fetchGoldRate() async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('goldRate')
        .doc('current')
        .get();

    if (doc.exists && doc['rate'] != null) {
      setState(() {
        _goldRate = doc['rate'].toDouble();
      });
    }
  }

  Future<void> _fetchUserData() async {
    if (GlobalData.userEmail == null) return;

    DocumentSnapshot userDoc = await FirebaseFirestore.instance
        .collection('UserData')
        .doc(GlobalData.userEmail)
        .get();

    setState(() {
      _balance = (userDoc['balance'] ?? 0).toDouble();
      _userGold = (userDoc['gold'] ?? 0).toDouble();
      _isLoading = false;
    });
  }

  Future<void> _updateUser(double newGold, double newBalance) async {
    await FirebaseFirestore.instance
        .collection('UserData')
        .doc(GlobalData.userEmail)
        .update({
      'gold': newGold,
      'balance': newBalance,
    });
    _fetchUserData(); // Refresh UI
  }

  void _handleTransaction(String type) {
    final moneyText = _moneyController.text.trim();
    if (moneyText.isEmpty ||
        double.tryParse(moneyText) == null ||
        _goldRate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Enter valid amount')),
      );
      return;
    }

    final money = double.parse(moneyText);
    final grams = money / _goldRate! * 10;
    final total = money;

    if (type == 'Buy' && total > _balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Insufficient balance')),
      );
      return;
    }

    if (type == 'Sell' && grams > _userGold) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Not enough gold')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('$type Gold'),
        content: Text(
          'Amount: ₹$money\nRate: ₹$_goldRate/10g\nYou will ${type == 'Buy' ? 'get' : 'sell'}: ${grams.toStringAsFixed(3)}g',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              double newGold =
                  type == 'Buy' ? _userGold + grams : _userGold - grams;
              double newBalance =
                  type == 'Buy' ? _balance - total : _balance + total;

              await _updateUser(newGold, newBalance);

              // Save transaction
              await FirebaseFirestore.instance
                  .collection('GoldTransactions')
                  .add({
                'email': GlobalData.userEmail,
                'type': type,
                'grams': grams,
                'rate': _goldRate,
                'total': total,
                'timestamp': Timestamp.now(),
              });

              _moneyController.clear();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$type successful and saved 🧾✨')),
              );
            },
            child: Text('Confirm $type'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Buy / Sell Gold", style: TextStyle(color: Colors.white)),
        foregroundColor: Colors.white,
        backgroundColor: Color(0xFF6A452C),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '₹${_balance.toStringAsFixed(2)}',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: Icon(Icons.add_circle_outline),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => AddMoneyPage()),
                          ).then((_) => _fetchUserData());
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      backgroundColor: Colors.amber[100],
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 4,
                    child: ListTile(
                      title: Text('Current Gold Rate'),
                      trailing: Text(
                        _goldRate != null ? '₹$_goldRate/10g' : 'N/A',
                        style: TextStyle(fontSize: 18, color: Colors.amber),
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  Text('Your Gold: ${_userGold.toStringAsFixed(2)} g',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                  SizedBox(height: 10),
                  TextField(
                    controller: _moneyController,
                    keyboardType:
                        TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'Enter Amount (₹)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.currency_rupee),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'You will get: ${_calculatedTotal.toStringAsFixed(3)} grams',
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                  ),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _handleTransaction('Buy'),
                        icon: Icon(Icons.shopping_cart_outlined),
                        label: Text('Buy'),
                      ),
                      ElevatedButton.icon(
                        onPressed: () => _handleTransaction('Sell'),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.redAccent),
                        icon: Icon(Icons.sell),
                        label: Text('Sell'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}

class AddMoneyPage extends StatefulWidget {
  @override
  _AddMoneyPageState createState() => _AddMoneyPageState();
}

class _AddMoneyPageState extends State<AddMoneyPage> {
  final TextEditingController _moneyController = TextEditingController();
  double _currentBalance = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserBalance();
  }

  Future<void> _fetchUserBalance() async {
    try {
      if (GlobalData.userEmail == null) throw 'User email is null';

      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('UserData')
          .doc(GlobalData.userEmail)
          .get();

      if (doc.exists && doc.data() != null) {
        setState(() {
          _currentBalance = doc['balance'].toDouble();
        });
      }
    } catch (e) {
      print('Error fetching balance: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch balance')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _goToGooglePay() async {
    String text = _moneyController.text.trim();
    if (text.isEmpty ||
        double.tryParse(text) == null ||
        double.parse(text) <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Enter a valid amount')),
      );
      return;
    }

    double amount = double.parse(text);
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BankPaymentPage(amount: amount),
      ),
    );
    // await Navigator.push(
    //   context,
    //   MaterialPageRoute(
    //     builder: (context) => RazorpayPayment(amount: amount),
    //   ),
    // );
    _fetchUserBalance();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("Add Money", style: TextStyle(color: Colors.white)),
        foregroundColor: Colors.white,
        backgroundColor: Color(0xFF6A452C),
        elevation: 0,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: Colors.amber[100],
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text("Your Current Balance",
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[800],
                                fontWeight: FontWeight.w500)),
                        SizedBox(height: 10),
                        Text(
                          '₹${_currentBalance.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 30),
                  TextField(
                    controller: _moneyController,
                    keyboardType:
                        TextInputType.numberWithOptions(decimal: true),
                    style: TextStyle(fontSize: 18),
                    decoration: InputDecoration(
                      labelText: 'Enter Amount',
                      prefixIcon: Icon(Icons.currency_rupee_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  SizedBox(height: 30),
                  ElevatedButton.icon(
                    onPressed: _goToGooglePay,
                    icon: Icon(Icons.add_circle_outline),
                    label: Text(
                      "Add Money",
                      style: TextStyle(fontSize: 18),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber[800],
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 5,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class AddMoneyPagen extends StatefulWidget {
  @override
  _AddMoneyPageStaten createState() => _AddMoneyPageStaten();
}

class _AddMoneyPageStaten extends State<AddMoneyPagen> {
  double _currentBalance = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserBalance();
  }

  Future<void> _fetchUserBalance() async {
    try {
      if (GlobalData.userEmail == null) throw 'User email is null';

      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('UserData')
          .doc(GlobalData.userEmail)
          .get();

      if (doc.exists && doc.data() != null) {
        setState(() {
          _currentBalance = doc['balance'].toDouble();
        });
      }
    } catch (e) {
      print('Error fetching balance: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch balance')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = Color(0xFFD4AF37); // Gold color

    return Scaffold(
      appBar: AppBar(
        title: Text("Wallet Options "),
        backgroundColor: Color(0xFF6A452C),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.amber.shade100, Colors.amber.shade50],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    margin: EdgeInsets.symmetric(horizontal: 24),
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          Text(
                            "Current Balance",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[800],
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            "₹$_currentBalance",
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: accentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 40),
                  ElevatedButton.icon(
                    icon: Icon(Icons.add_circle_outline),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor,
                      padding:
                          EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      textStyle: TextStyle(fontSize: 16),
                    ),
                    label: Text("➕ Add Money"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => AddMoneyPage()),
                      );
                    },
                  ),
                  SizedBox(height: 20),
                  ElevatedButton.icon(
                    icon: Icon(Icons.money_off_csred),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber[100],
                      padding:
                          EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      textStyle: TextStyle(fontSize: 16),
                    ),
                    label: Text("💸 Withdraw Money"),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => WithdrawMoneyPage(
                              currentBalance: _currentBalance),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}

class WithdrawMoneyPage extends StatefulWidget {
  final double currentBalance;

  WithdrawMoneyPage({required this.currentBalance});

  @override
  _WithdrawMoneyPageState createState() => _WithdrawMoneyPageState();
}

class _WithdrawMoneyPageState extends State<WithdrawMoneyPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bankController = TextEditingController();
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _ifscController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  bool _isSubmitting = false;
  double _balance = 0;

  @override
  void initState() {
    super.initState();
    _balance = widget.currentBalance;
  }

  Future<void> _submitWithdrawal() async {
    if (!_formKey.currentState!.validate()) return;

    double amount = double.parse(_amountController.text.trim());

    if (amount > _balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Insufficient balance')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // 1. Submit withdrawal request
      await FirebaseFirestore.instance.collection('WithdrawRequests').add({
        'email': GlobalData.userEmail,
        'name': _nameController.text.trim(),
        'bank': _bankController.text.trim(),
        'accountNumber': _accountController.text.trim(),
        'ifsc': _ifscController.text.trim(),
        'amount': amount,
        'timestamp': Timestamp.now(),
      });

      // 2. Update balance in UserData
      double updatedBalance = _balance - amount;

      await FirebaseFirestore.instance
          .collection('UserData')
          .doc(GlobalData.userEmail)
          .update({'balance': updatedBalance});

      setState(() {
        _balance = updatedBalance;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Withdrawal request submitted 🚀')),
      );

      Navigator.pop(context);
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong ')),
      );
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text("Withdraw to Bank", style: TextStyle(color: Colors.white)),
        foregroundColor: Colors.white,
        backgroundColor: Color(0xFF6A452C),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text("Available Balance",
                        style: TextStyle(
                            fontSize: 16,
                            color: Colors.black54,
                            fontWeight: FontWeight.w500)),
                    SizedBox(height: 6),
                    Text(
                      "₹${_balance.toStringAsFixed(2)}",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 25),
              _buildInputField(
                controller: _nameController,
                label: "Account Holder Name",
                icon: Icons.person,
              ),
              _buildInputField(
                controller: _bankController,
                label: "Bank Name",
                icon: Icons.account_balance,
              ),
              _buildInputField(
                controller: _accountController,
                label: "Account Number",
                icon: Icons.numbers,
                isNumber: true,
              ),
              _buildInputField(
                controller: _ifscController,
                label: "IFSC Code",
                icon: Icons.code,
              ),
              _buildInputField(
                controller: _amountController,
                label: "Withdraw Amount",
                icon: Icons.currency_rupee,
                isNumber: true,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  final num = double.tryParse(val);
                  if (num == null || num <= 0) return 'Enter valid amount';
                  if (num > _balance) return 'Amount exceeds balance';
                  return null;
                },
              ),
              SizedBox(height: 20),
              _isSubmitting
                  ? Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _submitWithdrawal,
                      icon: Icon(Icons.send),
                      label: Text(
                        "Submit Withdrawal",
                        style: TextStyle(fontSize: 18),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber[800],
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isNumber = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextFormField(
        controller: controller,
        keyboardType:
            isNumber ? TextInputType.numberWithOptions(decimal: true) : null,
        validator: validator ?? (val) => val!.isEmpty ? 'Required' : null,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
// Make sure this file exists!

class ProductListWithFilterPagee extends StatefulWidget {
  final String? selectedCategory;

  ProductListWithFilterPagee({this.selectedCategory});

  @override
  _ProductListWithFilterPageStatee createState() =>
      _ProductListWithFilterPageStatee();
}

class _ProductListWithFilterPageStatee
    extends State<ProductListWithFilterPagee> {
  String? _selectedCategory;
  List<String> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedCategory =
        widget.selectedCategory ?? 'All'; // 💖 set default or passed category
    _fetchCategories();
  }

  Future<void> _fetchCategories() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('categories').get();
      setState(() {
        _categories =
            snapshot.docs.map((doc) => doc['name'] as String).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading categories: $e')),
      );
    }
  }

  Stream<List<DocumentSnapshot>> _getFilteredProducts() {
    return FirebaseFirestore.instance
        .collection('All')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      if (_selectedCategory == null || _selectedCategory == 'All') {
        return snapshot.docs;
      } else {
        return snapshot.docs.where((doc) {
          final category = doc['category']?.toString().toLowerCase() ?? '';
          return category == _selectedCategory!.toLowerCase();
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = Color(0xFFD4AF37);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Products",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Color(0xFF6A452C),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.amber[100]!, Colors.amber[50]!],
          ),
        ),
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                ),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: DropdownButton<String>(
                          isExpanded: true,
                          hint: Text("Select Category"),
                          value: _selectedCategory,
                          onChanged: (String? newValue) {
                            setState(() {
                              _selectedCategory = newValue;
                            });
                          },
                          items: [
                            DropdownMenuItem(
                              value: 'All',
                              child: Text(
                                'All Categories',
                                style: TextStyle(color: accentColor),
                              ),
                            ),
                            ..._categories.map((category) {
                              return DropdownMenuItem(
                                value: category,
                                child: Text(
                                  category,
                                  style: TextStyle(color: accentColor),
                                ),
                              );
                            }).toList(),
                          ],
                          underline: SizedBox(),
                          icon: Icon(Icons.arrow_drop_down, color: accentColor),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: StreamBuilder<List<DocumentSnapshot>>(
                      stream: _getFilteredProducts(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return Center(
                              child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(accentColor),
                          ));
                        }

                        if (snapshot.hasError) {
                          return Center(
                              child: Text('Error: ${snapshot.error}',
                                  style: TextStyle(color: accentColor)));
                        }

                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return Center(
                              child: Text('No products found 😢',
                                  style: TextStyle(
                                      fontSize: 18, color: Colors.grey[700])));
                        }

                        final products = snapshot.data!;
                        return ListView.builder(
                          padding: EdgeInsets.all(8),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final data =
                                products[index].data() as Map<String, dynamic>;
                            return _buildProductCard(data);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> data) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailsPage(
              name: data['name'] ?? 'No Name',
              description: data['description'] ?? '',
              imageUrl: data['imageUrl'] ?? '',
              price: data['price'] ?? 0,
            ),
          ),
        );
      },
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        elevation: 5,
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                bottomLeft: Radius.circular(16),
              ),
              child: Image.network(
                data['imageUrl'] ?? '',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    width: 100,
                    height: 100,
                    color: Colors.grey[200],
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 100,
                  height: 100,
                  color: Colors.grey[300],
                  child: Icon(Icons.image_not_supported, color: Colors.grey),
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data['name'] ?? 'No Name',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.amber[800],
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      data['description'] ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '₹${data['price']?.toStringAsFixed(2) ?? '--'}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.amber[800],
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GoldRateCalculator extends StatefulWidget {
  @override
  _GoldRateCalculatorState createState() => _GoldRateCalculatorState();
}

class _GoldRateCalculatorState extends State<GoldRateCalculator> {
  final TextEditingController _moneyController = TextEditingController();
  double _goldRate = 0.0;
  double _goldValue = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchGoldRate();
  }

  Future<void> _fetchGoldRate() async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('goldRate')
          .doc('current')
          .get();

      if (doc.exists && doc['rate'] != null) {
        setState(() {
          _goldRate = doc['rate'].toDouble();
          _isLoading = false;
        });
      } else {
        setState(() {
          _goldRate = 5000.0; // Default fallback value
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching gold rate: $e");
      setState(() {
        _goldRate = 5000.0; // Default fallback value
        _isLoading = false;
      });
    }
  }

  void _calculateGoldValue() {
    double money = double.tryParse(_moneyController.text) ?? 0;
    setState(() {
      _goldValue = money / _goldRate;
      _goldValue = _goldValue * 10; // Calculate gold value
    });
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = Color(0xFFD4AF37);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Gold Rate Calculator',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Color(0xFF6A452C),
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.amber[100],
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 4,
                    margin: EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Current Gold Rate:',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '₹${_goldRate.toStringAsFixed(2)}/10g',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: accentColor),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Enter Amount',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 16),
                          TextField(
                            controller: _moneyController,
                            decoration: InputDecoration(
                              labelText: 'Amount in Rupees (₹)',
                              prefixIcon: Icon(Icons.currency_rupee),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _calculateGoldValue,
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 12),
                                child: Text(
                                  'Calculate Gold Value',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 24),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text(
                            'Gold Value',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.monetization_on,
                                size: 28,
                                color: accentColor,
                              ),
                              SizedBox(width: 10),
                              Text(
                                '${_goldValue.toStringAsFixed(4)} grams',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: accentColor,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text(
                            'At current rate of ₹${_goldRate.toStringAsFixed(2)}/g',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isLoading = true;
  Map<String, dynamic> _userData = {};

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _fetchUserData();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserData() async {
    String? email = UserSession.getEmail();

    if (email == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('UserData')
          .doc(email)
          .get();

      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;

        // Safe extraction
        final balance = data['balance'] ?? 0.0;
        final gold = data['gold'] ?? 0.0;

        setState(() {
          _userData = {
            'name': data['name'] ?? '',
            'email': data['email'] ?? '',
            'number': data['number'] ?? '',
            'address': data['address'] ?? '',
            'aadharCard': data['aadharCard'] ?? '',
            'panCard': data['panCard'] ?? '',
            'balance': balance,
            'gold': gold,
          };
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('Error fetching user data: $e');
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading profile data')),
      );
    }
  }

  Widget _buildUserInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.amber[800], size: 20),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                SizedBox(height: 2),
                Text(value,
                    style:
                        TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = Color(0xFFD4AF37);
    final primaryColor = Color(0xFF6A452C);

    return Scaffold(
      appBar: AppBar(
        title: Text('My Profile', style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              ),
            )
          : Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.amber[100]!, Colors.amber[50]!],
                ),
              ),
              child: SafeArea(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 40,
                                  backgroundColor: accentColor,
                                  child: Text(
                                    (_userData['name'] ?? 'U')
                                        .toString()
                                        .substring(0, 1)
                                        .toUpperCase(),
                                    style: TextStyle(
                                        fontSize: 30,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white),
                                  ),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(_userData['name'] ?? 'User',
                                          style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold)),
                                      SizedBox(height: 5),
                                      Text(_userData['email'] ?? 'No email',
                                          style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey[600])),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 20),

                        // Balance & Gold
                        Row(
                          children: [
                            Expanded(
                              child: Card(
                                elevation: 2,
                                color: Colors.blue.withOpacity(0.1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Account Balance',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14)),
                                      SizedBox(height: 10),
                                      Text(
                                        '₹${_userData['balance'].toString()}',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue[800],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Card(
                                elevation: 2,
                                color: accentColor.withOpacity(0.1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Gold Holdings',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14)),
                                      SizedBox(height: 10),
                                      Text(
                                        '${_userData['gold'].toString()} g',
                                        style: TextStyle(
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                          color: accentColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),

                        // Personal Info
                        Text('Personal Information',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: primaryColor)),
                        SizedBox(height: 10),
                        Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              children: [
                                _buildUserInfoRow('Phone Number',
                                    _userData['number'] ?? 'N/A', Icons.phone),
                                Divider(),
                                _buildUserInfoRow('Address',
                                    _userData['address'] ?? 'N/A', Icons.home),
                                Divider(),
                                _buildUserInfoRow(
                                    'Aadhaar Card',
                                    _userData['aadharCard'] ?? 'N/A',
                                    Icons.badge),
                                Divider(),
                                _buildUserInfoRow(
                                    'PAN Card',
                                    _userData['panCard'] ?? 'N/A',
                                    Icons.credit_card),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 20),

                        // Actions
                        Text('Account Actions',
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: primaryColor)),
                        SizedBox(height: 10),
                        Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            children: [
                              ListTile(
                                leading:
                                    Icon(Icons.history, color: Colors.blue),
                                title: Text('Transaction History'),
                                trailing:
                                    Icon(Icons.arrow_forward_ios, size: 16),
                                onTap: () => ScaffoldMessenger.of(context)
                                    .showSnackBar(SnackBar(
                                        content: Text(
                                            'Transaction History coming soon'))),
                              ),
                              Divider(height: 1),
                              ListTile(
                                leading: Icon(Icons.lock_reset,
                                    color: Colors.orange),
                                title: Text('Change Password'),
                                trailing:
                                    Icon(Icons.arrow_forward_ios, size: 16),
                                onTap: () => ScaffoldMessenger.of(context)
                                    .showSnackBar(SnackBar(
                                        content: Text(
                                            'Change Password coming soon'))),
                              ),
                              Divider(height: 1),
                              ListTile(
                                leading: Icon(Icons.edit, color: Colors.green),
                                title: Text('Edit Profile'),
                                trailing:
                                    Icon(Icons.arrow_forward_ios, size: 16),
                                onTap: () async {
                                  bool? updated = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditProfileScreen(
                                          userData: _userData),
                                    ),
                                  );
                                  if (updated == true) _fetchUserData();
                                },
                              ),
                              Divider(height: 1),
                              ListTile(
                                leading: Icon(Icons.logout, color: Colors.red),
                                title: Text('Logout'),
                                trailing:
                                    Icon(Icons.arrow_forward_ios, size: 16),
                                onTap: () {
                                  UserSession.clear();
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => LoginPage()),
                                    (route) => false,
                                  );
                                },
                              ),
                            ],
                          ),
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

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const EditProfileScreen({Key? key, required this.userData}) : super(key: key);

  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController addressController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Initialize controllers with existing user data
    nameController = TextEditingController(text: widget.userData['name'] ?? '');
    phoneController =
        TextEditingController(text: widget.userData['number'] ?? '');
    addressController =
        TextEditingController(text: widget.userData['address'] ?? '');
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? email = UserSession.getEmail();
      if (email == null) {
        throw Exception("User not logged in");
      }

      // Update Firestore document
      await FirebaseFirestore.instance
          .collection('UserData')
          .doc(email)
          .update({
        'name': nameController.text.trim(),
        'number': phoneController.text.trim(),
        'address': addressController.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile updated successfully!')),
      );

      Navigator.pop(context, true); // Return true to indicate success
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating profile: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = Color(0xFFD4AF37);
    final primaryColor = Color(0xFF1F2937);

    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Profile', style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.amber[100]!, Colors.amber[50]!],
          ),
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Profile picture header
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: accentColor,
                        child: Text(
                          (nameController.text.isNotEmpty
                                  ? nameController.text[0]
                                  : 'U')
                              .toUpperCase(),
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        widget.userData['email'] ?? 'No Email',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 30),

                // Full Name
                TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter your name'
                      : null,
                ),
                SizedBox(height: 20),

                // Phone Number
                TextFormField(
                  controller: phoneController,
                  decoration: InputDecoration(
                    labelText: 'Phone Number',
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter your phone number'
                      : null,
                ),
                SizedBox(height: 20),

                // Address
                TextFormField(
                  controller: addressController,
                  decoration: InputDecoration(
                    labelText: 'Address',
                    prefixIcon: Icon(Icons.home),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  maxLines: 3,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Please enter your address'
                      : null,
                ),
                SizedBox(height: 30),

                // Update button
                ElevatedButton(
                  onPressed: _isLoading ? null : _updateProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                  ),
                  child: _isLoading
                      ? SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          'UPDATE PROFILE',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),

                SizedBox(height: 20),

                // Note about unchangeable fields
                Container(
                  padding: EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.blue),
                          SizedBox(width: 10),
                          Text(
                            'Information',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[800],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Some information like Email, Aadhaar Card, and PAN Card details cannot be changed for security reasons. Please contact support if you need assistance.',
                        style: TextStyle(
                          color: Colors.blue[800],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
// Dummy ProfilePage

class UserDetailPage extends StatefulWidget {
  final String userId;
  const UserDetailPage({Key? key, required this.userId}) : super(key: key);

  @override
  State<UserDetailPage> createState() => _UserDetailPageState();
}

class _UserDetailPageState extends State<UserDetailPage> {
  final TextEditingController goldController = TextEditingController();
  final TextEditingController balanceController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("User Details")),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('UserData')
            .doc(widget.userId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Text('Error loading user');
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('User not found'));
          }

          final user = snapshot.data!;
          final data = user.data() as Map<String, dynamic>;
          bool isVerified = data['isVerified'] ?? false;

          goldController.text = data['gold'].toString();
          balanceController.text = data['balance'].toString();

          return Padding(
            padding: const EdgeInsets.all(20.0),
            child: ListView(
              children: [
                Text("Name: ${data['name'] ?? ''}"),
                Text("Email: ${data['email'] ?? ''}"),
                Text("Number: ${data['number'] ?? ''}"),
                Text("Aadhar: ${data['aadharCard'] ?? ''}"),
                Text("PAN: ${data['panCard'] ?? ''}"),
                Text("Address: ${data['address'] ?? ''}"),
                const SizedBox(height: 20),
                TextField(
                  controller: balanceController,
                  decoration: const InputDecoration(labelText: 'Balance'),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: goldController,
                  decoration: const InputDecoration(labelText: 'Gold (gm)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    await FirebaseFirestore.instance
                        .collection('UserData')
                        .doc(widget.userId)
                        .update({
                      'balance': double.tryParse(balanceController.text) ?? 0,
                      'gold': double.tryParse(goldController.text) ?? 0,
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Balance & Gold updated successfully')),
                    );
                  },
                  child: const Text('Update'),
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      value: isVerified,
                      onChanged: (bool? value) async {
                        if (value != null) {
                          setState(() {
                            isVerified = value;
                          });
                          await FirebaseFirestore.instance
                              .collection('UserData')
                              .doc(widget.userId)
                              .update({'isVerified': value});
                        }
                      },
                    ),
                    const Text(
                      "Verified User",
                      style: TextStyle(fontSize: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Confirm Delete'),
                        content: const Text(
                            'Are you sure you want to delete this user?'),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancel')),
                          ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Delete')),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      await FirebaseFirestore.instance
                          .collection('UserData')
                          .doc(widget.userId)
                          .delete();
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Delete User'),
                )
              ],
            ),
          );
        },
      ),
    );
  }
}

class AdminWithdrawRequestsPage extends StatefulWidget {
  @override
  _AdminWithdrawRequestsPageState createState() =>
      _AdminWithdrawRequestsPageState();
}

class _AdminWithdrawRequestsPageState extends State<AdminWithdrawRequestsPage> {
  Future<void> _showConfirmDialog(String docId) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Confirm Withdrawal"),
          content: Text("Are you sure you want to confirm this request?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text("Cancel ❌"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              onPressed: () async {
                Navigator.of(context).pop();
                await _confirmRequest(docId);
              },
              child: Text("Confirm ✅"),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmRequest(String docId) async {
    try {
      await FirebaseFirestore.instance
          .collection('WithdrawRequests')
          .doc(docId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Withdrawal request confirmed ✅'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('Error confirming request: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to confirm request ❌'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primary = Color(0xFF1F2937);
    final Color cardBg = Colors.white;

    return Scaffold(
      appBar: AppBar(
        title:
            Text("Withdrawal Requests", style: TextStyle(color: Colors.white)),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [primary, Color(0xFF111827)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('WithdrawRequests')
              .orderBy('timestamp', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return Center(child: CircularProgressIndicator());

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
              return Center(
                child: Text(
                  "No withdrawal requests",
                  style: TextStyle(color: Colors.white70),
                ),
              );

            return ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                var doc = snapshot.data!.docs[index];
                var data = doc.data() as Map<String, dynamic>;

                return Container(
                  margin: EdgeInsets.symmetric(vertical: 10),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "₹${data['amount']} - ${data['name']}",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: primary,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text("Email: ${data['email']}"),
                      Text("Bank: ${data['bank']}"),
                      Text("A/C: ${data['accountNumber']}"),
                      Text("IFSC: ${data['ifsc']}"),
                      Text(
                        "Date: ${data['timestamp'].toDate()}",
                        style: TextStyle(color: Colors.grey),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: Icon(Icons.check),
                          label: Text("Confirm"),
                          onPressed: () => _showConfirmDialog(doc.id),
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class UpdateMarqueeTextPage extends StatefulWidget {
  @override
  _UpdateMarqueeTextPageState createState() => _UpdateMarqueeTextPageState();
}

class _UpdateMarqueeTextPageState extends State<UpdateMarqueeTextPage> {
  final TextEditingController _controller = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentText();
  }

  Future<void> _loadCurrentText() async {
    final doc = await FirebaseFirestore.instance
        .collection('adminSettings')
        .doc('config')
        .get();

    if (doc.exists && doc.data()!.containsKey('titleText')) {
      _controller.text = doc['titleText'];
    }
  }

  Future<void> _updateMarqueeText() async {
    setState(() => _isSaving = true);
    try {
      await FirebaseFirestore.instance
          .collection('adminSettings')
          .doc('config')
          .set({'titleText': _controller.text}, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Marquee text updated successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update marquee text')),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Update Marquee Text"),
        backgroundColor: Colors.amber[800],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextFormField(
              controller: _controller,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: "Enter new marquee text",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _isSaving ? null : _updateMarqueeText,
              icon: Icon(Icons.save),
              label: Text(_isSaving ? "Saving..." : "Update Text"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber[800],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class ManageCarouselScreen extends StatefulWidget {
  @override
  _ManageCarouselScreenState createState() => _ManageCarouselScreenState();
}

class _ManageCarouselScreenState extends State<ManageCarouselScreen> {
  List<String> _images = [];
  bool _isLoading = true;
  List<XFile> _pickedImages = [];

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  Future<void> _loadImages() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('carouselImages')
          .orderBy('createdAt', descending: true)
          .get();

      List<String> images =
          snapshot.docs.map((doc) => doc['imageUrl'] as String).toList();

      setState(() {
        _images = images;
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading images: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile>? picked = await picker.pickMultiImage();
    if (picked != null && picked.isNotEmpty) {
      setState(() {
        _pickedImages = picked;
      });
    }
  }

  Future<void> _uploadImages() async {
    if (_pickedImages.isEmpty) return;

    setState(() {
      _isLoading = true;
    });

    try {
      for (XFile imgFile in _pickedImages) {
        final ref = FirebaseStorage.instance
            .ref()
            .child('carousel_images')
            .child('${DateTime.now().millisecondsSinceEpoch}.jpg');

        await ref.putFile(File(imgFile.path));
        final url = await ref.getDownloadURL();

        await FirebaseFirestore.instance.collection('carouselImages').add({
          'imageUrl': url,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      _pickedImages.clear();
      await _loadImages();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Images uploaded successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = Color(0xFFD4AF37);
    final primaryColor = Color(0xFF1F2937);

    return Scaffold(
      appBar: AppBar(
        title: Text('Manage Carousel Images',
            style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [primaryColor, Color(0xFF111827)],
          ),
        ),
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(accentColor)))
            : Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Carousel Images',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _pickImages,
                          icon: Icon(Icons.add_photo_alternate),
                          label: Text('Add Images'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                          ),
                        ),
                        if (_pickedImages.isNotEmpty) ...[
                          SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: _uploadImages,
                            icon: Icon(Icons.upload),
                            label: Text('Upload'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ]
                      ],
                    ),
                  ),
                  if (_pickedImages.isNotEmpty)
                    Container(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: _pickedImages.length,
                        itemBuilder: (ctx, i) => Container(
                          width: 120,
                          margin: EdgeInsets.symmetric(horizontal: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: accentColor, width: 2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Stack(
                            alignment: Alignment.topRight,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.file(
                                  File(_pickedImages[i].path),
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.cancel, color: Colors.red),
                                onPressed: () {
                                  setState(() {
                                    _pickedImages.removeAt(i);
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: _images.isEmpty
                        ? Center(
                            child: Text('No images found',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 18)),
                          )
                        : GridView.builder(
                            padding: EdgeInsets.all(16),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              childAspectRatio: 3 / 2,
                            ),
                            itemCount: _images.length,
                            itemBuilder: (ctx, i) => Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black26,
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Image.network(
                                      _images[i],
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        color: Colors.grey,
                                        child: Icon(Icons.error, size: 40),
                                      ),
                                    ),
                                    Positioned(
                                      top: 5,
                                      right: 5,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: IconButton(
                                          icon: Icon(Icons.delete,
                                              color: Colors.white, size: 20),
                                          padding: EdgeInsets.zero,
                                          constraints: BoxConstraints(
                                              minHeight: 36, minWidth: 36),
                                          onPressed: () async {
                                            try {
                                              final query =
                                                  await FirebaseFirestore
                                                      .instance
                                                      .collection(
                                                          'carouselImages')
                                                      .where('imageUrl',
                                                          isEqualTo: _images[i])
                                                      .get();

                                              if (query.docs.isNotEmpty) {
                                                await FirebaseFirestore.instance
                                                    .collection(
                                                        'carouselImages')
                                                    .doc(query.docs.first.id)
                                                    .delete();

                                                setState(() {
                                                  _images.removeAt(i);
                                                });

                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                      content: Text(
                                                          'Image deleted successfully')),
                                                );
                                              }
                                            } catch (e) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                    content: Text(
                                                        'Error deleting image: $e')),
                                              );
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
      ),
    );
  }
}

class TermsConditionsScreen extends StatefulWidget {
  @override
  _TermsConditionsScreenState createState() => _TermsConditionsScreenState();
}

class _TermsConditionsScreenState extends State<TermsConditionsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _termsController = TextEditingController();
  bool _isLoading = false;
  final Color _accentColor = Color(0xFFD4AF37);
  final Color _primaryColor = Color(0xFF1F2937);

  @override
  void initState() {
    super.initState();
    _loadTerms();
  }

  @override
  void dispose() {
    _termsController.dispose();
    super.dispose();
  }

  Future<void> _loadTerms() async {
    setState(() => _isLoading = true);

    try {
      final doc = await FirebaseFirestore.instance
          .collection('appSettings')
          .doc('terms')
          .get();

      if (doc.exists) {
        // Handle both string and list formats
        final content = doc['content'];
        if (content is List) {
          // Convert bullet list to plain text with newlines
          _termsController.text = content
              .map((line) => line.toString().replaceFirst(RegExp(r'^•\s?'), ''))
              .join('\n');
        } else {
          _termsController.text = content?.toString() ?? '';
        }
      }
    } catch (e) {
      _showError('Error loading terms: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveTerms() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Save as bullet points list
      final lines = _termsController.text
          .split('\n')
          .where((line) => line.trim().isNotEmpty)
          .map((line) => '• ${line.trim()}')
          .toList();

      await FirebaseFirestore.instance
          .collection('appSettings')
          .doc('terms')
          .set({
        'content': lines,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      _showSuccess('Terms & Conditions updated successfully');
    } catch (e) {
      _showError('Error saving terms: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Terms & Conditions',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (!_isLoading)
            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: _loadTerms,
              tooltip: 'Refresh',
            ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_primaryColor, Color(0xFF111827)],
          ),
        ),
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(_accentColor),
                ),
              )
            : _buildContent(),
      ),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        elevation: 5,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                SizedBox(height: 20),
                _buildTermsField(),
                SizedBox(height: 20),
                _buildSaveButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Edit Terms & Conditions',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: _primaryColor,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Enter each term in a new line. They will be displayed as bullet points in the app.',
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildTermsField() {
    return Expanded(
      child: TextFormField(
        controller: _termsController,
        decoration: InputDecoration(
          border: OutlineInputBorder(),
          hintText: 'Enter terms and conditions here...\nOne per line',
          filled: true,
          fillColor: Colors.grey[100],
        ),
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter terms and conditions';
          }
          return null;
        },
      ),
    );
  }

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _saveTerms,
        style: ElevatedButton.styleFrom(
          backgroundColor: _accentColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: _isLoading
            ? CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              )
            : Text(
                'Save Terms & Conditions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}

class ManageProductPage extends StatelessWidget {
  final Color accentColor = Color(0xFFD4AF37);
  final Color primaryColor = Color(0xFF1F2937);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Manage Product",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [primaryColor, Color(0xFF111827)],
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Manage Products',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.add),
                      label: Text("Add Product"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: Colors.white,
                        padding:
                            EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        textStyle: TextStyle(fontSize: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => AddProductScreen()),
                        );
                      },
                    ),
                  ),
                  SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.delete),
                      label: Text("Delete Product"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        foregroundColor: Colors.white,
                        padding:
                            EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        textStyle: TextStyle(fontSize: 18),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => DeleteProductPage()),
                        );
                      },
                    ),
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

class DeleteProductPage extends StatelessWidget {
  // Function to delete the image from Firebase Storage
  Future<void> deleteProductImage(String imagePath) async {
    try {
      Reference imageRef = FirebaseStorage.instance.ref().child(imagePath);
      await imageRef.delete();
      print("Image deleted successfully!");
    } catch (e) {
      print("Error deleting image: $e");
    }
  }

  final Color primaryColor = Color(0xFF1F2937);
  final Color accentColor = Color(0xFFD4AF37);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Delete Product"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [primaryColor, Color(0xFF111827)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection("All").snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting)
              return Center(child: CircularProgressIndicator());

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
              return Center(
                child: Text(
                  "No products found",
                  style: TextStyle(color: Colors.white70),
                ),
              );

            return ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final doc = snapshot.data!.docs[index];
                final data = doc.data() as Map<String, dynamic>;
                final docId = doc.id;

                return Container(
                  margin: EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding:
                        EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: data['imageUrl'] != null &&
                              data['imageUrl'].toString().isNotEmpty
                          ? Image.network(
                              data['imageUrl'],
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                width: 100,
                                height: 100,
                                color: Colors.grey[300],
                                child: Icon(Icons.image_not_supported,
                                    color: Colors.grey),
                              ),
                            )
                          : Icon(Icons.image_not_supported, size: 50),
                    ),
                    title: Text(
                      data['name'] ?? 'No Name',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, color: primaryColor),
                    ),
                    subtitle: Text(
                      "₹${data['price']}",
                      style: TextStyle(color: Colors.black54),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        bool confirm = await showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: Text("Confirm Delete"),
                            content: Text(
                                "Are you sure you want to delete this product?"),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: Text("Cancel"),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: Text("Delete",
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ],
                          ),
                        );

                        if (confirm) {
                          if (data['imageUrl'] != null &&
                              data['imageUrl'].toString().isNotEmpty) {
                            await deleteProductImage(data['imageUrl']);
                          }

                          await FirebaseFirestore.instance
                              .collection("All")
                              .doc(docId)
                              .delete();

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Product deleted"),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                        }
                      },
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class AddProductScreen extends StatefulWidget {
  @override
  _AddProductScreenState createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  List<String> _categories = [];
  String? _selectedCategory;
  bool _isLoading = false;
  bool _isFetchingCategories = true;
  Uint8List? _webImage;

  @override
  void initState() {
    super.initState();
    _fetchCategories();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _fetchCategories() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('categories').get();
      final catList =
          snapshot.docs.map((doc) => (doc.data())['name'] as String).toList();

      setState(() {
        _categories = ['All', ...catList];
        _isFetchingCategories = false;
      });
    } catch (e) {
      setState(() => _isFetchingCategories = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching categories: $e')),
      );
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);

    if (pickedImage != null) {
      final bytes = await pickedImage.readAsBytes();
      setState(() {
        _webImage = bytes;
      });
    }
  }

  Future<String?> _uploadImageToFirebase(Uint8List data) async {
    try {
      final fileName = Uuid().v4();
      final ref =
          FirebaseStorage.instance.ref().child('product_images/$fileName.jpg');
      await ref.putData(data);
      return await ref.getDownloadURL();
    } catch (e) {
      print('Image upload error: $e');
      return null;
    }
  }

  Future<void> _addProduct() async {
    if (!_formKey.currentState!.validate() || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill all fields and select a category')),
      );
      return;
    }

    setState(() => _isLoading = true);

    String? imageUrl;

    if (_webImage != null) {
      imageUrl = await _uploadImageToFirebase(_webImage!);
      if (imageUrl == null) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to upload image')),
        );
        return;
      }
    }

    try {
      final productData = {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'price': double.parse(_priceController.text.trim()),
        'imageUrl': imageUrl ?? '',
        'category': _selectedCategory,
        'createdAt': FieldValue.serverTimestamp(),
      };
      // Also add to the "All" collection if necessary
      if (_selectedCategory != 'All') {
        await FirebaseFirestore.instance.collection('All').add(productData);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ Product added successfully')),
      );

      _formKey.currentState!.reset();
      setState(() {
        _selectedCategory = null;
        _webImage = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error: ${e.toString()}')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = Color(0xFFD4AF37);
    final primaryColor = Color(0xFF1F2937);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Add Product',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [primaryColor, Color(0xFF111827)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: _isFetchingCategories
                ? Center(child: CircularProgressIndicator())
                : Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black26,
                                blurRadius: 10,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Add New Product',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              SizedBox(height: 20),

                              // Product Name
                              TextFormField(
                                controller: _nameController,
                                decoration: InputDecoration(
                                  labelText: 'Product Name',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.shopping_bag),
                                ),
                                validator: (value) =>
                                    value == null || value.isEmpty
                                        ? 'Please enter product name'
                                        : null,
                              ),
                              SizedBox(height: 16),

                              // Description
                              TextFormField(
                                controller: _descriptionController,
                                decoration: InputDecoration(
                                  labelText: 'Description',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.description),
                                ),
                                maxLines: 3,
                                validator: (value) =>
                                    value == null || value.isEmpty
                                        ? 'Please enter product description'
                                        : null,
                              ),
                              SizedBox(height: 16),

                              // Price
                              TextFormField(
                                controller: _priceController,
                                decoration: InputDecoration(
                                  labelText: 'Price (₹)',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.currency_rupee),
                                ),
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value == null || value.isEmpty)
                                    return 'Please enter price';
                                  if (double.tryParse(value) == null)
                                    return 'Please enter a valid price';
                                  return null;
                                },
                              ),
                              SizedBox(height: 16),

                              // Category dropdown
                              DropdownButtonFormField<String>(
                                decoration: InputDecoration(
                                  labelText: 'Category',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.category),
                                ),
                                value: _selectedCategory,
                                items: [
                                  ..._categories.map((cat) => DropdownMenuItem(
                                        value: cat,
                                        child: Text(cat),
                                      )),
                                  DropdownMenuItem(
                                    value: 'add_new',
                                    child: Row(
                                      children: [
                                        Icon(Icons.add, color: Colors.blue),
                                        SizedBox(width: 6),
                                        Text("Add New Category",
                                            style:
                                                TextStyle(color: Colors.blue)),
                                      ],
                                    ),
                                  ),
                                ],
                                onChanged: (value) {
                                  if (value == 'add_new') {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              CategoryManagerPage()),
                                    ).then((_) => _fetchCategories());
                                  } else {
                                    setState(() => _selectedCategory = value);
                                  }
                                },
                                validator: (value) => value == null
                                    ? 'Please select a category'
                                    : null,
                              ),
                              SizedBox(height: 20),

                              // Image picker
                              Text(
                                'Product Image',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              InkWell(
                                onTap: _pickImage,
                                child: Container(
                                  height: 200,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: _webImage != null
                                      ? ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(7),
                                          child: Image.memory(
                                            _webImage!,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      : Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.add_photo_alternate,
                                              size: 50,
                                              color: accentColor,
                                            ),
                                            SizedBox(height: 8),
                                            Text(
                                              'Tap to select an image',
                                              style: TextStyle(
                                                  color: Colors.grey[600]),
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                              SizedBox(height: 24),

                              // Submit button
                              SizedBox(
                                height: 50,
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _isLoading ? null : _addProduct,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: accentColor,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: _isLoading
                                      ? CircularProgressIndicator(
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.white))
                                      : Text(
                                          'Add Product',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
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

class CategoryManagerPage extends StatefulWidget {
  @override
  _CategoryManagerPageState createState() => _CategoryManagerPageState();
}

class _CategoryManagerPageState extends State<CategoryManagerPage> {
  final TextEditingController _categoryController = TextEditingController();
  File? _selectedImage;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  Future<void> _addCategory() async {
    final name = _categoryController.text.trim();
    if (name.isEmpty || _selectedImage == null) return;

    final ref = FirebaseStorage.instance
        .ref()
        .child('category_images')
        .child('${DateTime.now().millisecondsSinceEpoch}.jpg');

    await ref.putFile(_selectedImage!);
    final imageUrl = await ref.getDownloadURL();

    await FirebaseFirestore.instance.collection('categories').add({
      'name': name,
      'imageUrl': imageUrl,
      'imagePath': ref.fullPath, // for deletion later
    });

    _categoryController.clear();
    setState(() {
      _selectedImage = null;
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Category added')));
  }

  Future<void> _deleteCategory(String docId, String imagePath) async {
    try {
      await FirebaseStorage.instance.ref(imagePath).delete(); // delete image
    } catch (e) {
      print("Image delete error: $e");
    }

    await FirebaseFirestore.instance
        .collection('categories')
        .doc(docId)
        .delete(); // delete category

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Category deleted')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Manage Categories", style: TextStyle(color: Colors.white)),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Input Row
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _categoryController,
                    decoration: InputDecoration(hintText: "New Category"),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.image),
                  onPressed: _pickImage,
                ),
                ElevatedButton(
                  onPressed: _addCategory,
                  child: Text("Add"),
                )
              ],
            ),
            if (_selectedImage != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Image.file(_selectedImage!, height: 100),
              ),

            // Category List
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('categories')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting)
                    return Center(child: CircularProgressIndicator());

                  final docs = snapshot.data?.docs ?? [];

                  if (docs.isEmpty) return Text("No categories yet");

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final cat = docs[index];
                      return ListTile(
                        leading: cat['imageUrl'] != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  cat['imageUrl'],
                                  height: 40,
                                  width: 40,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    width: 100,
                                    height: 100,
                                    color: Colors.grey[300],
                                    child: Icon(Icons.image_not_supported,
                                        color: Colors.grey),
                                  ),
                                ),
                              )
                            : Icon(Icons.category),
                        title: Text(cat['name']),
                        trailing: IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              _deleteCategory(cat.id, cat['imagePath']),
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}

class SetGoldRateScreen extends StatefulWidget {
  @override
  _SetGoldRateScreenState createState() => _SetGoldRateScreenState();
}

class _SetGoldRateScreenState extends State<SetGoldRateScreen> {
  final _formKey = GlobalKey<FormState>();
  final rateController = TextEditingController();
  bool _isLoading = false;
  double? _currentRate;

  @override
  void initState() {
    super.initState();
    _fetchCurrentRate();
  }

  @override
  void dispose() {
    rateController.dispose();
    super.dispose();
  }

  Future<void> _fetchCurrentRate() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final doc = await FirebaseFirestore.instance
          .collection('goldRate')
          .doc('current')
          .get();

      if (doc.exists) {
        setState(() {
          _currentRate = doc['rate']?.toDouble();
          rateController.text = _currentRate?.toString() ?? '';
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching rate: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateGoldRate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final newRate = double.parse(rateController.text);

      await FirebaseFirestore.instance
          .collection('goldRate')
          .doc('current')
          .set({
        'rate': newRate,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance.collection('goldRateHistory').add({
        'rate': newRate,
        'timestamp': FieldValue.serverTimestamp(),
      });

      setState(() {
        _currentRate = newRate;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gold rate updated successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating rate: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = Color(0xFFD4AF37);
    final primaryColor = Color(0xFF1F2937);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: Text(
          'Set Gold Rate',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [primaryColor, Color(0xFF111827)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    elevation: 5,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.monetization_on,
                                color: accentColor,
                                size: 40,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Current Gold Rate',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20),
                          _isLoading
                              ? CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      accentColor))
                              : Text(
                                  _currentRate != null
                                      ? '₹${_currentRate!.toStringAsFixed(2)} per 10 gram'
                                      : 'Not set',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                    color: accentColor,
                                  ),
                                ),
                          SizedBox(height: 20),
                          Form(
                            key: _formKey,
                            child: Column(
                              children: [
                                TextFormField(
                                  controller: rateController,
                                  decoration: InputDecoration(
                                    labelText: 'New Gold Rate (per 10 gram)',
                                    border: OutlineInputBorder(),
                                    prefixIcon: Icon(Icons.currency_rupee),
                                    hintText: 'Enter new rate in rupees',
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Please enter a rate';
                                    }
                                    if (double.tryParse(value) == null) {
                                      return 'Please enter a valid number';
                                    }
                                    return null;
                                  },
                                ),
                                SizedBox(height: 20),
                                SizedBox(
                                  height: 50,
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed:
                                        _isLoading ? null : _updateGoldRate,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: accentColor,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: _isLoading
                                        ? CircularProgressIndicator(
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    Colors.white))
                                        : Text(
                                            'Update Gold Rate',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    'Rate History',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 16),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.4,
                    child: Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('goldRateHistory')
                            .orderBy('timestamp', descending: true)
                            .limit(10)
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Center(child: CircularProgressIndicator());
                          }

                          if (snapshot.hasError) {
                            return Center(child: Text('Error loading history'));
                          }

                          final documents = snapshot.data?.docs ?? [];

                          if (documents.isEmpty) {
                            return Center(child: Text('No history available'));
                          }

                          return ListView.separated(
                            padding: EdgeInsets.all(16),
                            itemCount: documents.length,
                            separatorBuilder: (_, __) => Divider(),
                            itemBuilder: (context, index) {
                              final data = documents[index].data()
                                  as Map<String, dynamic>;
                              final rate = data['rate']?.toDouble() ?? 0.0;
                              final timestamp = data['timestamp'] as Timestamp?;

                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: accentColor.withOpacity(0.2),
                                  child: Icon(
                                    Icons.history,
                                    color: accentColor,
                                  ),
                                ),
                                title: Text(
                                  '₹${rate.toStringAsFixed(2)} per gram',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: timestamp != null
                                    ? Text(
                                        'Updated on ${timestamp.toDate().day}/${timestamp.toDate().month}/${timestamp.toDate().year} at ${timestamp.toDate().hour}:${timestamp.toDate().minute.toString().padLeft(2, '0')}',
                                      )
                                    : Text('Date not available'),
                              );
                            },
                          );
                        },
                      ),
                    ),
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

class TransactionsScreen extends StatefulWidget {
  @override
  _TransactionsScreenState createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final List<String> _transactionTypes = ['All', 'Buy', 'Sell'];
  String _selectedTransactionType = 'All';
  final Color _accentColor = Color(0xFFD4AF37);
  final Color _primaryColor = Color(0xFF1F2937);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Gold Transactions',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_primaryColor, Color(0xFF111827)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              _buildTransactionFilter(),
              SizedBox(height: 16),
              Expanded(child: _buildTransactionList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionFilter() {
    return DropdownButtonFormField<String>(
      value: _selectedTransactionType,
      decoration: InputDecoration(
        labelText: 'Filter Transactions',
        border: OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
      ),
      items: _transactionTypes
          .map((type) => DropdownMenuItem(
                value: type,
                child: Text(type),
              ))
          .toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _selectedTransactionType = value;
          });
        }
      },
    );
  }

  Widget _buildTransactionList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _selectedTransactionType == 'All'
          ? FirebaseFirestore.instance
              .collection('GoldTransactions')
              .orderBy('timestamp', descending: true)
              .snapshots()
          : FirebaseFirestore.instance
              .collection('GoldTransactions')
              .where('type', isEqualTo: _selectedTransactionType.toLowerCase())
              .orderBy('timestamp', descending: true)
              .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(_accentColor),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _buildEmptyState('No transactions found');
        }

        return ListView.builder(
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final tx = snapshot.data!.docs[index];
            return _buildTransactionCard(tx);
          },
        );
      },
    );
  }

  Widget _buildTransactionCard(DocumentSnapshot txDoc) {
    final tx = txDoc.data() as Map<String, dynamic>;
    final isBuy = tx['type'].toString().toLowerCase() == 'buy';

    return Card(
      elevation: 4,
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Transaction #${txDoc.id.substring(0, 8).toUpperCase()}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isBuy
                        ? Colors.green.withOpacity(0.2)
                        : Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isBuy ? Colors.green : Colors.red,
                    ),
                  ),
                  child: Text(
                    tx['type'].toString().toUpperCase(),
                    style: TextStyle(
                      color: isBuy ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            Divider(height: 24),
            _buildTransactionDetailRow(
              Icons.attach_money,
              'Amount: ₹${tx['total']?.toStringAsFixed(2) ?? '0.00'}',
              isAmount: true,
            ),
            _buildTransactionDetailRow(
              Icons.scale,
              'Weight: ${tx['grams']}g @ ₹${tx['rate']}/g',
            ),
            if (tx['email'] != null)
              _buildTransactionDetailRow(
                Icons.email,
                'User: ${tx['email']}',
              ),
            _buildTransactionDetailRow(
              Icons.calendar_today,
              _formatDate(tx['timestamp'] as Timestamp?),
            ),
            Divider(height: 24),
            OutlinedButton.icon(
              onPressed: () => _showTransactionDetails(txDoc.id),
              icon: Icon(Icons.visibility),
              label: Text('View Details'),
              style: OutlinedButton.styleFrom(
                foregroundColor: _accentColor,
                side: BorderSide(color: _accentColor),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionDetailRow(IconData icon, String text,
      {bool isAmount = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 16,
                color: isAmount ? _accentColor : null,
                fontWeight: isAmount ? FontWeight.bold : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.money_off, color: Colors.white70, size: 60),
          SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(color: Colors.white70, fontSize: 18),
          ),
        ],
      ),
    );
  }

  void _showTransactionDetails(String txId) {
    // Implement transaction details navigation
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TransactionDetailsScreen(transactionId: txId),
      ),
    );
  }

  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return 'Unknown date';
    final date = timestamp.toDate();
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }
}

class TransactionDetailsScreen extends StatelessWidget {
  final String transactionId;

  const TransactionDetailsScreen({required this.transactionId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Transaction Details',
        ),
        backgroundColor: Color(0xFF1F2937),
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('GoldTransactions')
            .doc(transactionId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(child: Text('Transaction not found'));
          }

          final tx = snapshot.data!.data() as Map<String, dynamic>;
          final isBuy = tx['type'].toString().toLowerCase() == 'buy';

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Transaction Details',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Divider(),
                    _buildDetailItem(
                        'Type',
                        tx['type'].toString().toUpperCase(),
                        isBuy ? Colors.green : Colors.red),
                    _buildDetailItem('Amount',
                        '₹${tx['total']?.toStringAsFixed(2) ?? '0.00'}'),
                    _buildDetailItem('Gold Weight', '${tx['grams']} grams'),
                    _buildDetailItem('Rate', '₹${tx['rate']} per gram'),
                    if (tx['email'] != null)
                      _buildDetailItem('User', tx['email']),
                    _buildDetailItem(
                        'Date', _formatDate(tx['timestamp'] as Timestamp?)),
                    if (tx['notes'] != null)
                      _buildDetailItem('Notes', tx['notes']),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, [Color? valueColor]) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: valueColor ?? Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(Timestamp? timestamp) {
    if (timestamp == null) return 'Unknown date';
    final date = timestamp.toDate();
    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }
}
