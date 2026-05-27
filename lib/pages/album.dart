import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:jejak_cerita/l10n/app_localizations.dart';

// PAGE
import 'package:jejak_cerita/pages/add_album.dart';
import 'package:jejak_cerita/pages/album_onclick.dart';

class AlbumPage extends StatefulWidget {
  const AlbumPage({
    super.key,
  });

  @override
  State<AlbumPage> createState() =>
      _AlbumPageState();
}

class _AlbumPageState
    extends State<AlbumPage> {

  String searchQuery = "";

  // =========================
  // BUILD COVER
  // =========================
  Widget buildCover(
    String cover,
  ) {

    // EMPTY
    if (cover.isEmpty) {

      return Image.asset(
        "assets/cover.png",

        width: double.infinity,
        height: 140,

        fit: BoxFit.cover,
      );
    }

    // NETWORK
    if (cover.startsWith(
      "http",
    )) {

      return Image.network(
        cover,

        width: double.infinity,
        height: 140,

        fit: BoxFit.cover,

        errorBuilder:
            (
          context,
          error,
          stackTrace,
        ) {

          return Image.asset(
            "assets/cover.png",

            width: double.infinity,
            height: 140,

            fit: BoxFit.cover,
          );
        },
      );
    }

    // ASSET
    if (cover.startsWith(
      "assets/",
    )) {

      return Image.asset(
        cover,

        width: double.infinity,
        height: 140,

        fit: BoxFit.cover,
      );
    }

    // FILE
    final file =
        File(cover);

    if (!file.existsSync()) {

      return Image.asset(
        "assets/cover.png",

        width: double.infinity,
        height: 140,

        fit: BoxFit.cover,
      );
    }

    return Image.file(
      file,

      width: double.infinity,
      height: 140,

      fit: BoxFit.cover,

      errorBuilder:
          (
        context,
        error,
        stackTrace,
      ) {

        return Image.asset(
          "assets/cover.png",

          width: double.infinity,
          height: 140,

          fit: BoxFit.cover,
        );
      },
    );
  }

  // =========================
  // GET ALBUMS
  // =========================
  Stream<QuerySnapshot>
      getAlbums() {

    return FirebaseFirestore
        .instance
        .collection("albums")
        .orderBy(
          "createdAt",
          descending: true,
        )
        .snapshots();
  }

  // =========================
  // DELETE ALBUM
  // =========================
  Future<void>
      deleteAlbum(
    String albumId,
  ) async {

    await FirebaseFirestore
        .instance
        .collection("albums")
        .doc(albumId)
        .delete();
  }

  // =========================
  // DELETE POPUP
  // =========================
  Future<void>
      showDeletePopup(
    String albumId,
  ) async {

    final l10n =
        AppLocalizations.of(context)!;

    showDialog(
      context: context,

      builder: (_) {

        return AlertDialog(
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              24,
            ),
          ),

          title: Text(
            l10n.deleteAlbumQuestion,
          ),

          content: Text(
            l10n.deleteAlbumConfirm,
          ),

          actions: [

            TextButton(
              onPressed: () {

                Navigator.pop(
                  context,
                );
              },

              child: Text(
                l10n.no,
              ),
            ),

            ElevatedButton(
              onPressed:
                  () async {

                Navigator.pop(
                  context,
                );

                await deleteAlbum(
                  albumId,
                );
              },

              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.red,
              ),

              child: Text(
                l10n.delete,
              ),
            ),
          ],
        );
      },
    );
  }

  // =========================
  // EDIT POPUP
  // =========================
  Future<void>
      showEditPopup({

    required String albumId,

    required String currentTitle,
  }) async {

    final l10n =
        AppLocalizations.of(context)!;

    final controller =
        TextEditingController(
      text: currentTitle,
    );

    showDialog(
      context: context,

      builder: (_) {

        return AlertDialog(
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(
              24,
            ),
          ),

          title: Text(
            l10n.editAlbum,
          ),

          content: TextField(
            controller:
                controller,

            decoration:
                InputDecoration(
              hintText:
                  l10n.albumName,

              filled: true,

              fillColor:
                  const Color(
                0xfff8fafc,
              ),

              border:
                  OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(
                  14,
                ),

                borderSide:
                    BorderSide.none,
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
                  () async {

                final newTitle =
                    controller.text
                        .trim();

                if (newTitle
                    .isEmpty) {
                  return;
                }

                await FirebaseFirestore
                    .instance
                    .collection(
                      "albums",
                    )
                    .doc(
                      albumId,
                    )
                    .update({

                  "title":
                      newTitle,
                });

                if (!mounted) {
                  return;
                }

                Navigator.pop(
                  context,
                );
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
  // MENU POPUP
  // =========================
  Future<void>
      showMenuPopup({

    required String albumId,

    required String title,
  }) async {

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
          top: Radius.circular(
            28,
          ),
        ),
      ),

      builder: (_) {

        return Padding(
          padding:
              const EdgeInsets.all(
            20,
          ),

          child: Column(
            mainAxisSize:
                MainAxisSize.min,

            children: [

              // EDIT
              ListTile(
                leading:
                    const Icon(
                  Icons.edit,
                ),

                title: Text(
                  l10n.editAlbum,
                ),

                onTap: () async {

                  // CLOSE BOTTOMSHEET
                  Navigator.pop(
                    context,
                  );

                  // WAIT ANIMATION
                  await Future.delayed(
                    const Duration(
                      milliseconds:
                          350,
                    ),
                  );

                  if (!mounted) {
                    return;
                  }

                  // OPEN DIALOG
                  showEditPopup(

                    albumId:
                        albumId,

                    currentTitle:
                        title,
                  );
                },
              ),

              // DELETE
              ListTile(
                leading:
                    const Icon(
                  Icons.delete,

                  color:
                      Colors.red,
                ),

                title: Text(
                  l10n.deleteAlbum,
                ),

                onTap: () {

                  Navigator.pop(
                    context,
                  );

                  showDeletePopup(
                    albumId,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    final l10n =
        AppLocalizations.of(context)!;

    return Scaffold(

      backgroundColor:
          Colors.white,

      body: Stack(
        children: [

          // =========================
          // BACKGROUND
          // =========================
          Positioned.fill(
            child: Image.asset(
              "assets/awan.png",

              fit: BoxFit.cover,
            ),
          ),

          SafeArea(
            child: Column(
              children: [

                const SizedBox(
                  height: 10,
                ),

                // =========================
                // SEARCH
                // =========================
                Container(
                  margin:
                      const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),

                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 15,
                  ),

                  decoration:
                      BoxDecoration(
                    color: Colors.white
                        .withOpacity(
                      0.9,
                    ),

                    borderRadius:
                        BorderRadius.circular(
                      15,
                    ),
                  ),

                  child: Row(
                    children: [

                      const Icon(
                        Icons.search,

                        color:
                            Colors.grey,
                      ),

                      const SizedBox(
                        width: 10,
                      ),

                      Expanded(
                        child: TextField(
                          onChanged: (v) {

                            setState(() {

                              searchQuery =
                                  v;
                            });
                          },

                          decoration:
                              InputDecoration(
                            hintText:
                                l10n.searchAlbum,

                            border:
                                InputBorder.none,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  height: 15,
                ),

                // =========================
                // CREATE BUTTON
                // =========================
                Container(
                  margin:
                      const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),

                  height: 50,

                  decoration:
                      BoxDecoration(
                    color: Colors.white
                        .withOpacity(
                      0.95,
                    ),

                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),

                    boxShadow: [

                      BoxShadow(
                        color: Colors.black
                            .withOpacity(
                          0.05,
                        ),

                        blurRadius: 6,

                        offset:
                            const Offset(
                          0,
                          2,
                        ),
                      ),
                    ],
                  ),

                  child: Material(
                    color:
                        Colors.transparent,

                    child: InkWell(
                      borderRadius:
                          BorderRadius.circular(
                        12,
                      ),

                      onTap: () {

                        CreateAlbumDialog
                            .show(
                          context,
                        );
                      },

                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,

                        children: [

                          const Icon(
                            Icons.add,

                            color:
                                Colors.blue,
                          ),

                          const SizedBox(
                            width: 8,
                          ),

                          Text(
                            l10n
                                .createAlbum,

                            style:
                                const TextStyle(
                              fontSize:
                                  16,

                              fontWeight:
                                  FontWeight.w600,

                              color:
                                  Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  height: 15,
                ),

                // =========================
                // LIST ALBUM
                // =========================
                Expanded(
                  child:
                      StreamBuilder<
                          QuerySnapshot>(

                    stream:
                        getAlbums(),

                    builder:
                        (
                      context,
                      snapshot,
                    ) {

                      // LOADING
                      if (!snapshot
                          .hasData) {

                        return const Center(
                          child:
                              CircularProgressIndicator(),
                        );
                      }

                      // FILTER
                      final docs =
                          snapshot
                              .data!
                              .docs
                              .where(
                        (doc) {

                          final data =
                              doc.data()
                                  as Map<
                                      String,
                                      dynamic>;

                          return (data["title"] ??
                                  "")
                              .toString()
                              .toLowerCase()
                              .contains(
                                searchQuery
                                    .toLowerCase(),
                              );
                        },
                      ).toList();

                      // EMPTY
                      if (docs
                          .isEmpty) {

                        return Center(
                          child: Text(
                            l10n
                                .emptyAlbum,

                            style:
                                const TextStyle(
                              color:
                                  Colors.black54,

                              fontSize:
                                  16,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(

                        padding:
                            const EdgeInsets.only(
                          bottom: 90,
                        ),

                        itemCount:
                            docs.length,

                        itemBuilder:
                            (
                          context,
                          i,
                        ) {

                          final data =
                              docs[i]
                                      .data()
                                  as Map<
                                      String,
                                      dynamic>;

                          final stories =
                              (data["storyIds"]
                                          as List?)
                                      ?.length ??
                                  0;

                          final cover =
                              data["coverImage"] ??
                                  "";

                          return GestureDetector(
                            onTap: () {

                              Navigator.push(
                                context,

                                MaterialPageRoute(
                                  builder:
                                      (_) =>
                                          AlbumOnClickPage(

                                    albumId:
                                        docs[i]
                                            .id,

                                    albumName:
                                        data["title"] ??
                                            "",

                                    coverImage:
                                        cover,
                                  ),
                                ),
                              );
                            },

                            child: Container(

                              margin:
                                  const EdgeInsets.symmetric(
                                horizontal:
                                    20,

                                vertical:
                                    10,
                              ),

                              decoration:
                                  BoxDecoration(
                                color:
                                    Colors.white
                                        .withOpacity(
                                  0.92,
                                ),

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

                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,

                                children: [

                                  // COVER
                                  Stack(
                                    children: [

                                      ClipRRect(
                                        borderRadius:
                                            const BorderRadius.only(
                                          topLeft:
                                              Radius.circular(
                                            18,
                                          ),

                                          topRight:
                                              Radius.circular(
                                            18,
                                          ),
                                        ),

                                        child:
                                            buildCover(
                                          cover,
                                        ),
                                      ),

                                      // MENU
                                      Positioned(
                                        top: 10,
                                        right: 10,

                                        child:
                                            GestureDetector(
                                          onTap:
                                              () {

                                            showMenuPopup(

                                              albumId:
                                                  docs[i]
                                                      .id,

                                              title:
                                                  data["title"] ??
                                                      "",
                                            );
                                          },

                                          child:
                                              Container(
                                            padding:
                                                const EdgeInsets.all(
                                              6,
                                            ),

                                            decoration:
                                                BoxDecoration(
                                              color: Colors
                                                  .white
                                                  .withOpacity(
                                                0.9,
                                              ),

                                              borderRadius:
                                                  BorderRadius.circular(
                                                12,
                                              ),
                                            ),

                                            child:
                                                const Icon(
                                              Icons.more_vert,

                                              size:
                                                  20,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  // CONTENT
                                  Padding(
                                    padding:
                                        const EdgeInsets.all(
                                      14,
                                    ),

                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,

                                      children: [

                                        // TITLE
                                        Text(
                                          data["title"] ??
                                              "-",

                                          style:
                                              const TextStyle(
                                            fontSize:
                                                20,

                                            fontWeight:
                                                FontWeight
                                                    .w700,

                                            color:
                                                Color(
                                              0xff2c2c54,
                                            ),
                                          ),
                                        ),

                                        const SizedBox(
                                          height: 8,
                                        ),

                                        // STORY COUNT
                                        Row(
                                          children: [

                                            const Icon(
                                              Icons
                                                  .menu_book_rounded,

                                              size:
                                                  16,

                                              color:
                                                  Colors.grey,
                                            ),

                                            const SizedBox(
                                              width:
                                                  6,
                                            ),

                                            Text(
                                              l10n
                                                  .storyCount(
                                                stories,
                                              ),

                                              style:
                                                  const TextStyle(
                                                fontSize:
                                                    13,

                                                color:
                                                    Colors.black54,

                                                fontWeight:
                                                    FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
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
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}