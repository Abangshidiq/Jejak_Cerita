import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jejak_cerita/l10n/app_localizations.dart';

class CreateAlbumDialog {

  static Future<void> show(
    BuildContext context,
  ) async {

    final TextEditingController
    titleController =
        TextEditingController();

    final FirebaseFirestore
    firestore =
        FirebaseFirestore.instance;

    final FirebaseAuth auth =
        FirebaseAuth.instance;

    final ImagePicker picker =
        ImagePicker();

    final l10n =
        AppLocalizations.of(context)!;

    String selectedImage = "";

    await showDialog(
      context: context,

      barrierDismissible: true,

      builder: (context) {

        return StatefulBuilder(
          builder:
              (
            context,
            setState,
          ) {

            return Dialog(
              backgroundColor:
                  const Color(
                0xFFFDF9F6,
              ),

              shape:
                  RoundedRectangleBorder(
                borderRadius:
                    BorderRadius.circular(
                  28,
                ),
              ),

              child: Padding(
                padding:
                    const EdgeInsets.all(
                  24,
                ),

                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,

                  children: [

                    // ======================
                    // TITLE
                    // ======================
                    Text(
                      l10n.createAlbum,

                      style:
                          const TextStyle(
                        fontSize: 24,

                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(
                      height: 24,
                    ),

                    // ======================
                    // COVER IMAGE
                    // ======================
                    GestureDetector(
                      onTap:
                          () async {

                        final picked =
                            await picker
                                .pickImage(

                          source:
                              ImageSource.gallery,

                          imageQuality:
                              75,
                        );

                        if (picked ==
                            null) {
                          return;
                        }

                        setState(() {

                          selectedImage =
                              picked.path;
                        });
                      },

                      child: Container(
                        width:
                            double.infinity,

                        height: 160,

                        decoration:
                            BoxDecoration(
                          color:
                              Colors.white,

                          borderRadius:
                              BorderRadius.circular(
                            22,
                          ),

                          border: Border.all(
                            color: Colors
                                .black12,
                          ),
                        ),

                        child:
                            selectedImage
                                    .isEmpty

                                ? Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment
                                            .center,

                                    children: [

                                      const Icon(
                                        Icons
                                            .image_outlined,

                                        size:
                                            42,

                                        color:
                                            Colors.grey,
                                      ),

                                      const SizedBox(
                                        height:
                                            12,
                                      ),

                                      Text(
                                        "Pilih Cover Album (Opsional)",

                                        style:
                                            TextStyle(
                                          color: Colors
                                              .grey
                                              .shade700,

                                          fontSize:
                                              15,
                                        ),
                                      ),
                                    ],
                                  )

                                : ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(
                                      22,
                                    ),

                                    child:
                                        Image.file(
                                      File(
                                        selectedImage,
                                      ),

                                      width:
                                          double.infinity,

                                      height:
                                          160,

                                      fit:
                                          BoxFit.cover,
                                    ),
                                  ),
                      ),
                    ),

                    const SizedBox(
                      height: 22,
                    ),

                    // ======================
                    // INPUT
                    // ======================
                    TextField(
                      controller:
                          titleController,

                      decoration:
                          InputDecoration(
                        hintText:
                            l10n
                                .enterAlbumTitle,

                        filled: true,

                        fillColor:
                            Colors.white,

                        contentPadding:
                            const EdgeInsets.symmetric(
                          horizontal:
                              20,

                          vertical:
                              18,
                        ),

                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            18,
                          ),

                          borderSide:
                              BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 28,
                    ),

                    // ======================
                    // BUTTON
                    // ======================
                    Row(
                      children: [

                        // CANCEL
                        Expanded(
                          child:
                              OutlinedButton(
                            onPressed: () {

                              Navigator.pop(
                                context,
                              );
                            },

                            style:
                                OutlinedButton.styleFrom(
                              padding:
                                  const EdgeInsets.symmetric(
                                vertical:
                                    16,
                              ),

                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(
                                  18,
                                ),
                              ),
                            ),

                            child: Text(
                              l10n.cancel,

                              style:
                                  const TextStyle(
                                fontSize:
                                    16,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                          width: 14,
                        ),

                        // SAVE
                        Expanded(
                          child:
                              ElevatedButton(
                            onPressed:
                                () async {

                              final title =
                                  titleController
                                      .text
                                      .trim();

                              if (title
                                  .isEmpty) {

                                ScaffoldMessenger.of(
                                        context)
                                    .showSnackBar(

                                  SnackBar(
                                    content:
                                        Text(
                                      l10n
                                          .titleRequired,
                                    ),
                                  ),
                                );

                                return;
                              }

                              try {

                                final user =
                                    auth
                                        .currentUser;

                                if (user ==
                                    null) {

                                  throw Exception(
                                    l10n
                                        .generalError(
                                      "User belum login",
                                    ),
                                  );
                                }

                                // ======================
                                // SAVE TO FIRESTORE
                                // ======================
                                await firestore
                                    .collection(
                                      "albums",
                                    )
                                    .add({

                                  "title":
                                      title,

                                  "userId":
                                      user.uid,

                                  "storyIds":
                                      [],

                                  // LOCAL IMAGE PATH
                                  "coverImage":
                                      selectedImage,

                                  "createdAt":
                                      FieldValue
                                          .serverTimestamp(),
                                });

                                if (!context
                                    .mounted) {
                                  return;
                                }

                                Navigator.pop(
                                  context,
                                );

                                ScaffoldMessenger.of(
                                        context)
                                    .showSnackBar(

                                  SnackBar(
                                    content:
                                        Text(
                                      l10n
                                          .albumCreated,
                                    ),
                                  ),
                                );

                              } catch (e) {

                                if (!context
                                    .mounted) {
                                  return;
                                }

                                ScaffoldMessenger.of(
                                        context)
                                    .showSnackBar(

                                  SnackBar(
                                    content:
                                        Text(
                                      l10n
                                          .generalError(
                                        e.toString(),
                                      ),
                                    ),
                                  ),
                                );
                              }
                            },

                            style:
                                ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(
                                0xFF6C63FF,
                              ),

                              foregroundColor:
                                  Colors.white,

                              padding:
                                  const EdgeInsets.symmetric(
                                vertical:
                                    16,
                              ),

                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(
                                  18,
                                ),
                              ),

                              elevation: 0,
                            ),

                            child: Text(
                              l10n.save,

                              style:
                                  const TextStyle(
                                fontSize:
                                    16,

                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}