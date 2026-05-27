import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() =>
      _RegisterPageState();
}

class _RegisterPageState
    extends State<RegisterPage> {

  final emailController =
      TextEditingController();

  final passController =
      TextEditingController();

  final confirmPassController =
      TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passController.dispose();
    confirmPassController.dispose();
    super.dispose();
  }

  // =========================
  // REGISTER EMAIL
  // =========================
  Future<void> register() async {

    final email =
        emailController.text.trim();

    // Username otomatis dari email
    final username = email
        .split("@")[0]
        .replaceAll(
          RegExp(r'\s+'),
          '',
        )
        .replaceAll(
          RegExp(r'[^a-zA-Z0-9]'),
          '',
        )
        .toLowerCase();

    final password =
        passController.text.trim();

    final confirmPassword =
        confirmPassController.text
            .trim();

    // VALIDASI
    if (email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Semua field harus diisi",
          ),
        ),
      );

      return;
    }

    // PASSWORD TIDAK SAMA
    if (password != confirmPassword) {

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Password tidak sama",
          ),
        ),
      );

      return;
    }

    try {

      setState(
        () => isLoading = true,
      );

      final credential =
          await FirebaseAuth.instance
              .createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user =
          credential.user;

      if (user == null) {

        throw Exception(
          "User gagal dibuat",
        );
      }

      // SAVE USER KE FIRESTORE
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .set({

        "uid": user.uid,

        "name": username,

        "email": email,

        "provider": "email",

        "createdAt":
            FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Register berhasil",
          ),
        ),
      );

      // KEMBALI KE LOGIN
      Navigator.pop(context);

    } on FirebaseAuthException catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            e.message ??
                "Auth Error",
          ),
        ),
      );

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            "Error: $e",
          ),
        ),
      );

    } finally {

      if (mounted) {

        setState(
          () => isLoading = false,
        );
      }
    }
  }

  // =========================
  // GOOGLE SIGN IN
  // =========================
  Future<void>
      signInWithGoogle() async {

    try {

      setState(
        () => isLoading = true,
      );

      final GoogleSignIn
          googleSignIn =
          GoogleSignIn();

      // BERSIHKAN SESSION LAMA
      await googleSignIn.signOut();

      // PILIH AKUN GOOGLE
      final GoogleSignInAccount?
          googleUser =
          await googleSignIn.signIn();

      // USER CANCEL
      if (googleUser == null) {

        if (mounted) {

          setState(
            () => isLoading = false,
          );
        }

        return;
      }

      final GoogleSignInAuthentication
          googleAuth =
          await googleUser.authentication;

      final credential =
          GoogleAuthProvider
              .credential(

        accessToken:
            googleAuth.accessToken,

        idToken:
            googleAuth.idToken,
      );

      final userCredential =
          await FirebaseAuth.instance
              .signInWithCredential(
        credential,
      );

      final user =
          userCredential.user;

      if (user == null) {

        throw Exception(
          "Google login gagal",
        );
      }

      // USERNAME OTOMATIS
      final username =
          (user.displayName ?? "")
              .replaceAll(
                RegExp(r'\s+'),
                '',
              )
              .replaceAll(
                RegExp(
                  r'[^a-zA-Z0-9]',
                ),
                '',
              )
              .toLowerCase();

      // SAVE FIRESTORE
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .set({

        "uid": user.uid,

        "name": username,

        "email":
            user.email ?? "",

        "photoUrl":
            user.photoURL ?? "",

        "provider": "google",

        "createdAt":
            FieldValue.serverTimestamp(),

      }, SetOptions(
        merge: true,
      ));

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            "Login Google berhasil",
          ),
        ),
      );

      Navigator.pop(context);

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            "Google login gagal: $e",
          ),
        ),
      );

    } finally {

      if (mounted) {

        setState(
          () => isLoading = false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.white,

      body: Stack(
        children: [

          // =========================
          // BACKGROUND
          // =========================
          Container(
            decoration:
                const BoxDecoration(
              image: DecorationImage(
                image: AssetImage(
                  "assets/pegunungan.png",
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),

          SingleChildScrollView(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 40,
              ),

              child: Column(
                children: [

                  const SizedBox(
                    height: 30,
                  ),

                  // =========================
                  // LOGO
                  // =========================
                  Image.asset(
                    "assets/logo.png",
                    height: 70,
                  ),

                  const SizedBox(
                    height: 12,
                  ),

                  // =========================
                  // TITLE
                  // =========================
                  const Text(
                    "Join JejakCerita!",

                    style: TextStyle(
                      fontSize: 26,

                      fontWeight:
                          FontWeight.bold,

                      color:
                          Color(0xFF1C2A3A),
                    ),
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  // =========================
                  // EMAIL
                  // =========================
                  _inputField(
                    icon:
                        Icons.email_outlined,

                    hint:
                        "Enter your email",

                    label: "Email",

                    controller:
                        emailController,
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  // =========================
                  // PASSWORD
                  // =========================
                  _inputField(
                    icon:
                        Icons.lock_outline,

                    hint:
                        "Create a password",

                    label:
                        "Password",

                    obscure: true,

                    controller:
                        passController,
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  // =========================
                  // CONFIRM PASSWORD
                  // =========================
                  _inputField(
                    icon:
                        Icons.lock_outline,

                    hint:
                        "Confirm your password",

                    label:
                        "Confirm Password",

                    obscure: true,

                    controller:
                        confirmPassController,
                  ),

                  const SizedBox(
                    height: 28,
                  ),

                  // =========================
                  // SIGN UP BUTTON
                  // =========================
                  SizedBox(
                    width:
                        double.infinity,

                    height: 50,

                    child: ElevatedButton(

                      onPressed:
                          isLoading
                              ? null
                              : register,

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(
                          0xFF34A853,
                        ),

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            8,
                          ),
                        ),
                      ),

                      child: isLoading

                          ? const CircularProgressIndicator(
                              color:
                                  Colors.white,
                            )

                          : const Text(
                              "Sign Up",

                              style:
                                  TextStyle(
                                fontSize:
                                    16,

                                fontWeight:
                                    FontWeight.w600,

                                color:
                                    Colors.white,
                              ),
                            ),
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  // =========================
                  // TEXT
                  // =========================
                  const Text(
                    "Or sign up with",

                    style: TextStyle(
                      fontSize: 14,

                      color:
                          Colors.black54,
                    ),
                  ),

                  const SizedBox(
                    height: 14,
                  ),

                  // =========================
                  // GOOGLE BUTTON
                  // =========================
                  SizedBox(
                    width:
                        double.infinity,

                    height: 50,

                    child: OutlinedButton(

                      onPressed:
                          isLoading
                              ? null
                              : signInWithGoogle,

                      style:
                          OutlinedButton.styleFrom(
                        backgroundColor:
                            Colors.white,

                        side: BorderSide(
                          color:
                              Colors.grey.shade300,
                        ),
                      ),

                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,

                        children: [

                          Image.asset(
                            "assets/google.png",
                            height: 22,
                          ),

                          const SizedBox(
                            width: 10,
                          ),

                          const Text(
                            "Google",
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 28,
                  ),

                  // =========================
                  // LOGIN REDIRECT
                  // =========================
                  Row(
                    mainAxisAlignment:
                        MainAxisAlignment.center,

                    children: [

                      const Text(
                        "Already have an account?",

                        style: TextStyle(
                          fontSize: 15,
                          color:
                              Colors.black54,
                        ),
                      ),

                      TextButton(
                        onPressed: () {
                          Navigator.pop(
                            context,
                          );
                        },

                        child: const Text(
                          "Login",

                          style: TextStyle(
                            fontSize: 15,

                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =========================
  // INPUT FIELD
  // =========================
  Widget _inputField({

    required IconData icon,

    required String hint,

    required String label,

    required TextEditingController
        controller,

    bool obscure = false,
  }) {

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,

      children: [

        Text(
          label,

          style: const TextStyle(
            fontSize: 14,

            fontWeight:
                FontWeight.w600,

            color:
                Color(0xFF1C2A3A),
          ),
        ),

        const SizedBox(
          height: 8,
        ),

        Container(
          height: 55,

          padding:
              const EdgeInsets.symmetric(
            horizontal: 12,
          ),

          decoration: BoxDecoration(
            borderRadius:
                BorderRadius.circular(
              8,
            ),

            border: Border.all(
              color:
                  Colors.grey.shade300,
            ),

            color: Colors.white,
          ),

          child: TextField(
            controller: controller,

            obscureText: obscure,

            decoration:
                InputDecoration(

              icon: Icon(
                icon,

                color:
                    Colors.black54,
              ),

              border:
                  InputBorder.none,

              hintText: hint,

              hintStyle:
                  const TextStyle(
                color:
                    Colors.black45,
              ),
            ),
          ),
        ),
      ],
    );
  }
}