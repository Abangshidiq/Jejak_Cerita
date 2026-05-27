import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:jejak_cerita/pages/signup.dart';
import 'package:jejak_cerita/l10n/app_localizations.dart';

class LoginPage extends StatefulWidget {

  const LoginPage({
    super.key,
  });

  @override
  State<LoginPage> createState() =>
      _LoginPageState();
}

class _LoginPageState
    extends State<LoginPage> {

  final emailController =
      TextEditingController();

  final passController =
      TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {

    emailController.dispose();

    passController.dispose();

    super.dispose();
  }

  // =====================================
  // LOGIN EMAIL
  // =====================================
  Future<void> login() async {

    final l10n =
        AppLocalizations.of(context)!;

    final email =
        emailController.text.trim();

    final password =
        passController.text.trim();

    // VALIDASI
    if (email.isEmpty ||
        password.isEmpty) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(
            l10n.emptyField,
          ),
        ),
      );

      return;
    }

    try {

      setState(() {

        isLoading = true;
      });

      // LOGIN FIREBASE
      await FirebaseAuth.instance
          .signInWithEmailAndPassword(

        email: email,

        password: password,
      );

      // TIDAK PERLU NAVIGATOR
      // KARENA SUDAH DIHANDLE
      // OLEH authStateChanges()

    } on FirebaseAuthException catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(
            e.message ??
                l10n.generalError(
                  "Login gagal",
                ),
          ),
        ),
      );

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(
            l10n.generalError(
              e.toString(),
            ),
          ),
        ),
      );

    } finally {

      if (mounted) {

        setState(() {

          isLoading = false;
        });
      }
    }
  }

  // =====================================
  // GOOGLE LOGIN
  // =====================================
  Future<void>
      signInWithGoogle() async {

    final l10n =
        AppLocalizations.of(context)!;

    try {

      setState(() {

        isLoading = true;
      });

      final GoogleSignIn
          googleSignIn =
          GoogleSignIn();

      // RESET SESSION
      await googleSignIn.signOut();

      // PILIH AKUN
      final GoogleSignInAccount?
          googleUser =
          await googleSignIn.signIn();

      // USER CANCEL
      if (googleUser == null) {

        if (mounted) {

          setState(() {

            isLoading = false;
          });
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

      // LOGIN FIREBASE
      await FirebaseAuth.instance
          .signInWithCredential(
        credential,
      );

      // TIDAK PERLU NAVIGATOR
      // authStateChanges()
      // otomatis pindah halaman

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(
            l10n.googleLoginError(
              e.toString(),
            ),
          ),
        ),
      );

    } finally {

      if (mounted) {

        setState(() {

          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    final l10n =
        AppLocalizations.of(context)!;

    final size =
        MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,

      body: Stack(
        children: [

          // =====================================
          // BACKGROUND
          // =====================================
          Positioned.fill(
            child: Image.asset(
              "assets/pegunungan.png",

              fit: BoxFit.cover,
            ),
          ),

          // =====================================
          // CONTENT
          // =====================================
          SafeArea(
            child: LayoutBuilder(
              builder:
                  (
                context,
                constraints,
              ) {

                return SingleChildScrollView(
                  physics:
                      const BouncingScrollPhysics(),

                  child: ConstrainedBox(
                    constraints:
                        BoxConstraints(
                      minHeight:
                          constraints.maxHeight,
                    ),

                    child:
                        IntrinsicHeight(
                      child: Column(
                        children: [

                          SizedBox(
                            height:
                                size.height *
                                    0.06,
                          ),

                          // =====================================
                          // LOGO
                          // =====================================
                          Center(
                            child: Image.asset(
                              "assets/logo.png",

                              height:
                                  size.height *
                                      0.05,

                              fit:
                                  BoxFit.contain,
                            ),
                          ),

                          SizedBox(
                            height:
                                size.height *
                                    0.14,
                          ),

                          Expanded(
                            child: Container(
                              width:
                                  double.infinity,

                              padding:
                                  const EdgeInsets.symmetric(
                                horizontal:
                                    28,
                              ),

                              child:
                                  Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,

                                children: [

                                  // =====================================
                                  // TITLE
                                  // =====================================
                                  Text(
                                    l10n.welcomeBack,

                                    style:
                                        const TextStyle(
                                      fontSize:
                                          24,

                                      fontWeight:
                                          FontWeight.bold,

                                      color:
                                          Color(
                                        0xFF1C2A3A,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(
                                    height: 6,
                                  ),

                                  Text(
                                    l10n.loginContinue,

                                    style:
                                        const TextStyle(
                                      fontSize:
                                          14,

                                      color:
                                          Colors.black54,
                                    ),
                                  ),

                                  SizedBox(
                                    height:
                                        size.height *
                                            0.03,
                                  ),

                                  // =====================================
                                  // EMAIL
                                  // =====================================
                                  _inputField(
                                    label:
                                        l10n.email,

                                    hint:
                                        l10n.email,

                                    icon:
                                        Icons.email_outlined,

                                    controller:
                                        emailController,
                                  ),

                                  SizedBox(
                                    height:
                                        size.height *
                                            0.02,
                                  ),

                                  // =====================================
                                  // PASSWORD
                                  // =====================================
                                  _inputField(
                                    label:
                                        l10n.password,

                                    hint:
                                        l10n.password,

                                    icon:
                                        Icons.lock_outline,

                                    obscure:
                                        true,

                                    controller:
                                        passController,
                                  ),

                                  SizedBox(
                                    height:
                                        size.height *
                                            0.01,
                                  ),

                                  // =====================================
                                  // FORGOT PASSWORD
                                  // =====================================
                                  Align(
                                    alignment:
                                        Alignment.centerRight,

                                    child: Text(
                                      l10n
                                          .forgotPassword,

                                      style:
                                          TextStyle(
                                        color:
                                            Colors.blue.shade700,

                                        fontWeight:
                                            FontWeight.w600,
                                      ),
                                    ),
                                  ),

                                  SizedBox(
                                    height:
                                        size.height *
                                            0.03,
                                  ),

                                  // =====================================
                                  // LOGIN BUTTON
                                  // =====================================
                                  SizedBox(
                                    width:
                                        double.infinity,

                                    height:
                                        50,

                                    child:
                                        ElevatedButton(

                                      onPressed:
                                          isLoading
                                              ? null
                                              : login,

                                      style:
                                          ElevatedButton.styleFrom(
                                        backgroundColor:
                                            const Color(
                                          0xFF1C64F2,
                                        ),

                                        shape:
                                            RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),

                                      child:
                                          isLoading

                                              ? const CircularProgressIndicator(
                                                  color:
                                                      Colors.white,
                                                )

                                              : Text(
                                                  l10n.login,

                                                  style:
                                                      const TextStyle(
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

                                  SizedBox(
                                    height:
                                        size.height *
                                            0.03,
                                  ),

                                  // =====================================
                                  // TEXT
                                  // =====================================
                                  Center(
                                    child: Text(
                                      l10n.orSignInWith,

                                      style:
                                          const TextStyle(
                                        color:
                                            Colors.black54,
                                      ),
                                    ),
                                  ),

                                  SizedBox(
                                    height:
                                        size.height *
                                            0.02,
                                  ),

                                  // =====================================
                                  // GOOGLE BUTTON
                                  // =====================================
                                  SizedBox(
                                    width:
                                        double.infinity,

                                    height:
                                        50,

                                    child:
                                        OutlinedButton(

                                      onPressed:
                                          isLoading
                                              ? null
                                              : signInWithGoogle,

                                      style:
                                          OutlinedButton.styleFrom(
                                        backgroundColor:
                                            Colors.white,

                                        side:
                                            BorderSide(
                                          color:
                                              Colors.grey.shade300,
                                        ),

                                        shape:
                                            RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),

                                      child:
                                          Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,

                                        children: [

                                          Image.asset(
                                            "assets/google.png",

                                            height:
                                                22,
                                          ),

                                          const SizedBox(
                                            width:
                                                10,
                                          ),

                                          Text(
                                            l10n.google,

                                            style:
                                                const TextStyle(
                                              fontSize:
                                                  16,

                                              fontWeight:
                                                  FontWeight.w600,

                                              color:
                                                  Colors.black87,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  const Spacer(),

                                  // =====================================
                                  // SIGN UP
                                  // =====================================
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(
                                      bottom:
                                          30,
                                    ),

                                    child:
                                        Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,

                                      children: [

                                        Text(
                                          l10n
                                              .dontHaveAccount,

                                          style:
                                              const TextStyle(
                                            color:
                                                Colors.black54,
                                          ),
                                        ),

                                        const SizedBox(
                                          width:
                                              5,
                                        ),

                                        GestureDetector(
                                          onTap:
                                              () {

                                            Navigator.push(
                                              context,

                                              MaterialPageRoute(
                                                builder:
                                                    (_) =>
                                                        const RegisterPage(),
                                              ),
                                            );
                                          },

                                          child:
                                              Text(
                                            l10n.signUp,

                                            style:
                                                TextStyle(
                                              color:
                                                  Colors.blue.shade700,

                                              fontWeight:
                                                  FontWeight.w600,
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
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // =====================================
  // INPUT FIELD
  // =====================================
  Widget _inputField({

    required String label,

    required String hint,

    required IconData icon,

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
            color: Colors.white,

            borderRadius:
                BorderRadius.circular(
              8,
            ),

            border: Border.all(
              color:
                  Colors.grey.shade300,
            ),
          ),

          child: TextField(
            controller:
                controller,

            obscureText:
                obscure,

            decoration:
                InputDecoration(

              icon: Icon(
                icon,

                color:
                    Colors.black54,
              ),

              border:
                  InputBorder.none,

              hintText:
                  hint,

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