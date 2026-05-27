// =========================
// IMPORT
// =========================
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import 'package:jejak_cerita/l10n/app_localizations.dart';

// =========================
// PAGE
// =========================
class ProfilePageJejakCerita
    extends StatefulWidget {

  final Function(Locale)?
      onChangeLanguage;

  const ProfilePageJejakCerita({
    super.key,
    this.onChangeLanguage,
  });

  @override
  State<ProfilePageJejakCerita>
      createState() =>
          _ProfilePageJejakCeritaState();
}

class _ProfilePageJejakCeritaState
    extends State<ProfilePageJejakCerita> {

  // =========================
  // USER
  // =========================
  User? get user =>
      FirebaseAuth
          .instance
          .currentUser;

  File? profileImage;

  bool isUploading =
      false;

  bool isChangingName =
      false;

  @override
  void initState() {

    super.initState();

    loadProfileImage();
  }

  // =========================
  // LOAD PROFILE IMAGE
  // =========================
  Future<void>
      loadProfileImage() async {

    try {

      final uid =
          user?.uid;

      if (uid == null) {
        return;
      }

      final doc =
          await FirebaseFirestore
              .instance
              .collection(
                "users",
              )
              .doc(uid)
              .get();

      if (!doc.exists) {
        return;
      }

      final data =
          doc.data();

      if (data == null) {
        return;
      }

      final imagePath =
          data["profileImage"];

      if (imagePath != null &&
          imagePath
              .toString()
              .isNotEmpty) {

        final file =
            File(
          imagePath,
        );

        if (file.existsSync()) {

          setState(() {

            profileImage =
                file;
          });
        }
      }

    } catch (e) {

      debugPrint(
        "Load Profile Error: $e",
      );
    }
  }

  // =========================
  // PICK PROFILE IMAGE
  // =========================
  Future<void>
      pickProfileImage() async {

    final l10n =
        AppLocalizations.of(context)!;

    try {

      final pickedFile =
          await ImagePicker()
              .pickImage(
        source:
            ImageSource.gallery,

        imageQuality: 85,
      );

      if (pickedFile == null) {
        return;
      }

      setState(() {

        isUploading =
            true;
      });

      final uid =
          user?.uid;

      if (uid == null) {
        return;
      }

      final imagePath =
          pickedFile.path;

      await FirebaseFirestore
          .instance
          .collection(
            "users",
          )
          .doc(uid)
          .set({

        "profileImage":
            imagePath,

      }, SetOptions(
        merge: true,
      ));

      setState(() {

        profileImage =
            File(
          imagePath,
        );
      });

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(

        SnackBar(
          content: Text(
            l10n
                .profilePhotoUpdated,
          ),
        ),
      );

    } catch (e) {

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(

        SnackBar(
          content: Text(
            l10n.errorUploadPhoto(
              e.toString(),
            ),
          ),
        ),
      );

    } finally {

      if (mounted) {

        setState(() {

          isUploading =
              false;
        });
      }
    }
  }

  // =========================
  // CHANGE NAME
  // =========================
  Future<void>
      changeName() async {

    final l10n =
        AppLocalizations.of(context)!;

    final controller =
        TextEditingController(
      text:
          user?.displayName ??
              "",
    );

    showDialog(
      context: context,

      builder: (_) {

        return AlertDialog(
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              20,
            ),
          ),

          title: Text(
            l10n.changeName,
          ),

          content: TextField(
            controller:
                controller,

            maxLength: 20,

            decoration:
                InputDecoration(
              hintText:
                  l10n
                      .enterNewName,

              border:
                  OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(
                  12,
                ),
              ),
            ),
          ),

          actions: [

            TextButton(
              onPressed: () {

                Navigator.pop(
                  context,
                );
              },

              child: Text(
                l10n.cancel,
              ),
            ),

            ElevatedButton(
              onPressed:
                  isChangingName
                      ? null
                      : () async {

                          final newName =
                              controller.text
                                  .trim();

                          if (newName
                              .isEmpty) {

                            return;
                          }

                          Navigator.pop(
                            context,
                          );

                          try {

                            setState(() {

                              isChangingName =
                                  true;
                            });

                            final uid =
                                user?.uid;

                            if (uid == null) {
                              return;
                            }

                            // UPDATE FIRESTORE
                            await FirebaseFirestore
                                .instance
                                .collection(
                                  "users",
                                )
                                .doc(uid)
                                .update({

                              "name":
                                  newName,
                            });

                            // UPDATE AUTH
                            await user
                                ?.updateDisplayName(
                              newName,
                            );

                            await user
                                ?.reload();

                            setState(() {});

                            if (!mounted) {
                              return;
                            }

                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(

                              SnackBar(
                                content: Text(
                                  l10n
                                      .nameUpdated,
                                ),
                              ),
                            );

                          } catch (e) {

                            if (!mounted) {
                              return;
                            }

                            ScaffoldMessenger.of(
                              context,
                            ).showSnackBar(

                              SnackBar(
                                content: Text(
                                  l10n.errorChangeName(
                                    e.toString(),
                                  ),
                                ),
                              ),
                            );

                          } finally {

                            if (mounted) {

                              setState(() {

                                isChangingName =
                                    false;
                              });
                            }
                          }
                        },

              child: Text(
                l10n.save,
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================
  // LANGUAGE BOTTOM SHEET
  // =========================
  void showLanguageBottomSheet() {

    final l10n =
        AppLocalizations.of(context)!;

    showModalBottomSheet(
      context: context,

      backgroundColor:
          Colors.white,

      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
          top:
              Radius.circular(
            28,
          ),
        ),
      ),

      builder: (_) {

        return SafeArea(
          child: Padding(
            padding:
                const EdgeInsets.all(
              20,
            ),

            child: Column(
              mainAxisSize:
                  MainAxisSize.min,

              children: [

                Container(
                  width: 50,
                  height: 5,

                  decoration:
                      BoxDecoration(
                    color:
                        Colors.grey
                            .shade300,

                    borderRadius:
                        BorderRadius.circular(
                      99,
                    ),
                  ),
                ),

                const SizedBox(
                  height: 22,
                ),

                Text(
                  l10n.language,

                  style:
                      const TextStyle(
                    fontSize:
                        20,

                    fontWeight:
                        FontWeight.bold,
                  ),
                ),

                const SizedBox(
                  height: 24,
                ),

                buildLanguageTile(
                  localeCode: "id",
                  flag: "🇮🇩",
                  title: "Indonesia",
                ),

                buildLanguageTile(
                  localeCode: "en",
                  flag: "🇺🇸",
                  title: "English",
                ),

                buildLanguageTile(
                  localeCode: "ar",
                  flag: "🇸🇦",
                  title: "العربية",
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =========================
  // LANGUAGE TILE
  // =========================
  Widget buildLanguageTile({

    required String localeCode,

    required String flag,

    required String title,
  }) {

    final currentLocale =
        Localizations.localeOf(
          context,
        ).languageCode;

    return ListTile(

      leading: Text(
        flag,

        style:
            const TextStyle(
          fontSize: 24,
        ),
      ),

      title: Text(
        title,
      ),

      trailing:
          currentLocale ==
                  localeCode

              ? const Icon(
                  Icons.check_circle,

                  color:
                      Colors.blue,
                )

              : null,

      onTap: () {

        Navigator.pop(
          context,
        );

        Future.delayed(
          const Duration(
            milliseconds: 350,
          ),

          () {

            if (!mounted) {
              return;
            }

            widget.onChangeLanguage
                ?.call(
              Locale(
                localeCode,
              ),
            );
          },
        );
      },
    );
  }

  // =========================
  // SETTING CARD
  // =========================
  Widget buildSettingCard({

    required String title,

    required Widget trailing,
  }) {

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 14,
      ),

      decoration:
          BoxDecoration(
        color:
            Colors.white,

        borderRadius:
            BorderRadius.circular(
          14,
        ),

        boxShadow: [

          BoxShadow(
            color: Colors
                .black
                .withOpacity(
              0.05,
            ),

            blurRadius:
                8,

            offset:
                const Offset(
              0,
              3,
            ),
          ),
        ],
      ),

      child: Row(
        children: [

          Expanded(
            child: Text(
              title,

              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.w500,

                fontSize:
                    15,
              ),
            ),
          ),

          trailing,
        ],
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    final l10n =
        AppLocalizations.of(context)!;

    final username =
        user?.displayName ??
            "User";

    final shortId =
        user?.uid.substring(
              0,
              12,
            ) ??
            "-";

    final currentLanguage =
        Localizations.localeOf(
                  context)
              .languageCode ==
          "id"

            ? "Indonesia"

            : Localizations.localeOf(
                              context)
                          .languageCode ==
                      "en"

                ? "English"

                : "العربية";

    final currentFlag =
        Localizations.localeOf(
                  context)
              .languageCode ==
          "id"

            ? "https://flagcdn.com/w80/id.png"

            : Localizations.localeOf(
                              context)
                          .languageCode ==
                      "en"

                ? "https://flagcdn.com/w80/us.png"

                : "https://flagcdn.com/w80/sa.png";

    return Scaffold(

      backgroundColor:
          Colors.transparent,

      body: SizedBox.expand(
        child: Stack(
          children: [

            // BACKGROUND
            Positioned.fill(
              child: Image.asset(
                "assets/awan.png",

                fit: BoxFit.cover,
              ),
            ),

            SafeArea(
              child:
                  SingleChildScrollView(
                physics:
                    const BouncingScrollPhysics(),

                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                    children: [

                      const SizedBox(
                        height: 10,
                      ),
                      
                      const SizedBox(
                        height: 24,
                      ),

                      // PROFILE CARD
                      Container(
                        padding:
                            const EdgeInsets.all(
                          14,
                        ),

                        decoration:
                            BoxDecoration(
                          color:
                              Colors.white,

                          borderRadius:
                              BorderRadius.circular(
                            18,
                          ),

                          boxShadow: [

                            BoxShadow(
                              color: Colors
                                  .black
                                  .withOpacity(
                                0.05,
                              ),

                              blurRadius:
                                  8,

                              offset:
                                  const Offset(
                                0,
                                3,
                              ),
                            ),
                          ],
                        ),

                        child: Row(
                          children: [

                            Container(
                              width: 100,
                              height: 100,

                              decoration:
                                  BoxDecoration(
                                shape:
                                    BoxShape.circle,

                                border:
                                    Border.all(
                                  color:
                                      Colors.white,

                                  width: 2,
                                ),
                              ),

                              child:
                                  ClipOval(

                                child:

                                    profileImage !=
                                            null

                                        ? Image.file(
                                            profileImage!,

                                            fit:
                                                BoxFit.cover,
                                          )

                                        : ((user?.photoURL ??
                                                        "")
                                                    .isNotEmpty)

                                                ? Image.network(
                                                    user!
                                                        .photoURL!,

                                                    fit:
                                                        BoxFit.cover,
                                                  )

                                                : Image.asset(
                                                    "assets/profile.png",

                                                    fit:
                                                        BoxFit.cover,
                                                  ),
                              ),
                            ),

                            const SizedBox(
                              width: 18,
                            ),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,

                                children: [

                                  Text(
                                    username,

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
                                    height: 4,
                                  ),

                                  Text(
                                    user?.email ??
                                        "-",

                                    style:
                                        TextStyle(
                                      fontSize:
                                          13,

                                      color: Colors
                                          .grey
                                          .shade700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 18,
                      ),

                      // ID
                      Container(
                        decoration:
                            BoxDecoration(
                          color:
                              Colors.white,

                          borderRadius:
                              BorderRadius.circular(
                            18,
                          ),

                          boxShadow: [

                            BoxShadow(
                              color: Colors
                                  .black
                                  .withOpacity(
                                0.05,
                              ),

                              blurRadius:
                                  8,

                              offset:
                                  const Offset(
                                0,
                                3,
                              ),
                            ),
                          ],
                        ),

                        child: Padding(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 18,
                          ),

                          child: Row(
                            children: [

                              Expanded(
                                child: Text(
                                  l10n.id,
                                ),
                              ),

                              Text(
                                shortId,
                              ),

                              const SizedBox(
                                width: 8,
                              ),

                              GestureDetector(
                                onTap:
                                    () async {

                                  await Clipboard
                                      .setData(
                                    ClipboardData(
                                      text:
                                          shortId,
                                    ),
                                  );

                                  if (!mounted) {
                                    return;
                                  }

                                  ScaffoldMessenger.of(
                                    context,
                                  ).showSnackBar(

                                    SnackBar(
                                      content:
                                          Text(
                                        l10n.copyIdSuccess,
                                      ),
                                    ),
                                  );
                                },

                                child:
                                    const Icon(
                                  Icons.copy_rounded,

                                  size: 18,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 24,
                      ),

                      Text(
                        l10n.profile,

                        style:
                            const TextStyle(
                          fontSize: 34,
                          fontWeight:
                              FontWeight.w800,
                          color:
                              Color(0xFF1C2A3A),
                        ),
                      ),

                      const SizedBox(
                        height: 18,
                      ),

                      // CHANGE PHOTO
                      buildSettingCard(
                        title:
                            l10n.changePhoto,

                        trailing:
                            ElevatedButton(
                          onPressed:
                              isUploading
                                  ? null
                                  : pickProfileImage,

                          child:
                              isUploading

                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,

                                      child:
                                          CircularProgressIndicator(
                                        strokeWidth:
                                            2,

                                        color:
                                            Colors.white,
                                      ),
                                    )

                                  : Text(
                                      l10n.edit,
                                    ),
                        ),
                      ),

                      const SizedBox(
                        height: 16,
                      ),

                      // CHANGE NAME
                      GestureDetector(
                        onTap:
                            isChangingName
                                ? null
                                : changeName,

                        child:
                            buildSettingCard(
                          title:
                              l10n.changeName,

                          trailing:
                              const Icon(
                            Icons.chevron_right,
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 16,
                      ),

                      // LANGUAGE
                      GestureDetector(
                        onTap:
                            showLanguageBottomSheet,

                        child: Container(
                          padding:
                              const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),

                          decoration:
                              BoxDecoration(
                            color:
                                Colors.white,

                            borderRadius:
                                BorderRadius.circular(
                              14,
                            ),

                            boxShadow: [

                              BoxShadow(
                                color: Colors
                                    .black
                                    .withOpacity(
                                  0.05,
                                ),

                                blurRadius:
                                    8,

                                offset:
                                    const Offset(
                                  0,
                                  3,
                                ),
                              ),
                            ],
                          ),

                          child: Row(
                            children: [

                              ClipOval(
                                child: SizedBox(
                                  width: 34,
                                  height: 34,

                                  child:
                                      Image.network(
                                    currentFlag,

                                    fit:
                                        BoxFit.cover,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                width: 14,
                              ),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [

                                    Text(
                                      l10n.language,

                                      style:
                                          const TextStyle(
                                        fontWeight:
                                            FontWeight
                                                .w500,

                                        fontSize:
                                            15,
                                      ),
                                    ),

                                    const SizedBox(
                                      height: 2,
                                    ),

                                    Text(
                                      currentLanguage,

                                      style:
                                          TextStyle(
                                        fontSize:
                                            12,

                                        color:
                                            Colors.grey
                                                .shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const Icon(
                                Icons.chevron_right,

                                color:
                                    Colors.black45,
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(
                        height: 18,
                      ),

                      // LOGOUT
                      Container(
                        decoration:
                            BoxDecoration(
                          color:
                              Colors.white,

                          borderRadius:
                              BorderRadius.circular(
                            18,
                          ),

                          boxShadow: [

                            BoxShadow(
                              color: Colors
                                  .black
                                  .withOpacity(
                                0.05,
                              ),

                              blurRadius:
                                  8,

                              offset:
                                  const Offset(
                                0,
                                3,
                              ),
                            ),
                          ],
                        ),

                        child: ListTile(
                          contentPadding:
                              const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 4,
                          ),

                          leading:
                              const Icon(
                            Icons.logout,

                            color:
                                Colors.red,
                          ),

                          title:
                              Text(
                            l10n.logout,

                            style:
                                const TextStyle(
                              fontWeight:
                                  FontWeight.w600,

                              fontSize:
                                  16,
                            ),
                          ),

                          onTap:
                              () async {

                            await FirebaseAuth
                                .instance
                                .signOut();

                            if (!mounted) {
                              return;
                            }

                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              '/login',
                              (route) =>
                                  false,
                            );
                          },
                        ),
                      ),

                      const SizedBox(
                        height: 40,
                      ),
                    ],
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