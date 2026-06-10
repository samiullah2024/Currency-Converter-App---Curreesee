import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:currensee/pages/home.dart';
import 'package:currensee/pages/register.dart';
import 'package:currensee/services/connection.dart';
import 'package:currensee/widgets/customButton.dart';
import 'package:currensee/widgets/customTextField.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool isEmailLoading = false;
  bool isGoogleLoading = false;

  bool _obscureText = true;
  final formkey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    GoogleSignIn.instance.initialize();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> saveUserEmail(String email) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_email', email);
  }

  void showErrorMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void login() {
    if (formkey.currentState!.validate()) {
      setState(() => isEmailLoading = true);

      _auth
          .signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim())
          .then((value) {
        final userEmail = value.user?.email;
        if (userEmail != null) saveUserEmail(userEmail);

        if (!mounted) return;
        setState(() => isEmailLoading = false);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }).onError((error, stackTrace) {
        if (!mounted) return;
        setState(() => isEmailLoading = false);

        // Professional English Alerts
        String errorMsg = "Login failed. Please try again.";

        if (error is FirebaseAuthException) {
          switch (error.code) {
            case 'user-not-found':
              errorMsg = "No account found with this email.";
              break;
            case 'wrong-password':
              errorMsg = "Incorrect password. Please try again.";
              break;
            case 'invalid-credential':
            // Ye wo case hai jo expired ya galat credentials handle karta hai
              errorMsg = "Invalid email or password details.";
              break;
            case 'user-disabled':
              errorMsg = "This account has been disabled.";
              break;
            case 'too-many-requests':
              errorMsg = "Too many login attempts. Please try again later.";
              break;
            case 'network-request-failed':
              errorMsg = "Network error. Please check your internet connection.";
              break;
            case 'invalid-email':
              errorMsg = "The email address is not valid.";
              break;
            default:
              errorMsg = "An unexpected error occurred. Please try again.";
          }
        }

        showErrorMessage(errorMsg);
      });
    }
  }

  Future<void> signWithGoogle() async {
    try {
      setState(() => isGoogleLoading = true); // Sirf Google loader start

      final GoogleSignInAccount? googleUser = await GoogleSignIn.instance.authenticate();

      if (googleUser == null) {
        setState(() => isGoogleLoading = false);
        return;
      }

      final GoogleSignInClientAuthorization? authorization = await googleUser
          .authorizationClient
          .authorizationForScopes(['email']);

      final GoogleSignInClientAuthorization finalAuth = authorization ??
          await googleUser.authorizationClient.authorizeScopes(['email']);

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: finalAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);

      if (userCredential.user != null) {
        String? userEmail = userCredential.user?.email;
        String? userName = userCredential.user?.displayName;

        if (userEmail != null && userName != null) {
          await saveUserEmail(userEmail);
          await FirebaseFirestore.instance
              .collection('users')
              .doc(userCredential.user!.uid)
              .set({
            'email': userEmail,
            'username': userName,
            'lastLogin': FieldValue.serverTimestamp(),
          });

          if (!mounted) return;
          setState(() => isGoogleLoading = false);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeScreen()),
          );
        }
      }
    } catch (e) {
      if (mounted) setState(() => isGoogleLoading = false);
      showErrorMessage('Google Sign-In failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    // Kisi bhi kism ki loading ho rahi ho
    bool anyLoading = isEmailLoading || isGoogleLoading;

    return Scaffold(
      body: Stack(
        children: [
          const InternetConnection(),
          SafeArea(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Top Progress Bar (Optional)
                    if (anyLoading)
                      const LinearProgressIndicator(color: Color(0xff182D9E)),
                    const SizedBox(height: 20),
                    const Text(
                      'CurrenSee',
                      style: TextStyle(
                        color: Color(0xff182D9E),
                        fontSize: 25,
                        fontFamily: 'Lexend',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Login to your Account',
                        style: TextStyle(fontFamily: 'Lexend', fontSize: 18),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Form(
                      key: formkey,
                      child: Column(
                        children: [
                          CustomTextField(
                            labelText: 'Email',
                            controller: emailController,
                            validator: (value) {
                              if (value!.isEmpty) return 'Enter Your Email';
                              return null;
                            },
                          ),
                          const SizedBox(height: 10),
                          CustomTextField(
                            labelText: 'Password',
                            suffix: IconButton(
                              onPressed: () {
                                setState(() => _obscureText = !_obscureText);
                              },
                              icon: _obscureText
                                  ? const Icon(Icons.visibility_outlined)
                                  : const Icon(Icons.visibility_off_outlined),
                            ),
                            controller: passwordController,
                            obscureText: _obscureText,
                            validator: (value) {
                              if (value!.isEmpty) return 'Enter Your Password';
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                    CustomButton(
                      customText: 'Sign in',
                      loading: isEmailLoading,
                      onTap: () {
                        if (!anyLoading) login();
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(height: 2, width: 100, color: Colors.grey.shade300),
                        const Text('or sign in with'),
                        Container(height: 2, width: 100, color: Colors.grey.shade300),
                      ],
                    ),
                    const SizedBox(height: 20),
                    InkWell(
                      onTap: () {
                        if (!anyLoading) signWithGoogle();
                      },
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        height: 50,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Center(
                          child: isGoogleLoading
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                              : const Image(
                            image: NetworkImage('https://cdn.iconscout.com/icon/free/png-256/free-google-1772223-1507807.png'),
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account ?"),
                        InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const Register()),
                            );
                          },
                          child: const Text(
                            ' Sign up',
                            style: TextStyle(color: Color(0xff182D9E)),
                          ),
                        )
                      ],
                    )
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}