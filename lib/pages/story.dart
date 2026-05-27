import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// IMPORT HALAMAN BUAT CERITA
import 'package:jejak_cerita/pages/add_story.dart';

// IMPORT STORY ONCLICK
import 'package:jejak_cerita/pages/story_onlick.dart';

// LOCALIZATION
import 'package:jejak_cerita/l10n/app_localizations.dart';

class CeritaPage extends StatefulWidget {

  const CeritaPage({
    super.key,
  });

  @override
  State<CeritaPage> createState() =>
      _CeritaPageState();
}

class _CeritaPageState
    extends State<CeritaPage> {

  int filterIndex = 0;

  String searchQuery = "";

  bool deleteMode = false;

  // ======================
  // FILTER MENU
  // ======================
  List<String> filterMenu(
    AppLocalizations l10n,
  ) {

    return [

      "A - Z",

      "Z - A",

      l10n.latestStory,
    ];
  }

  // ======================
  // GET STORIES
  // ======================
  Stream<QuerySnapshot>
      getStories() {

    Query query =
        FirebaseFirestore
            .instance
            .collection(
              "stories",
            );

    // FILTER
    if (filterIndex == 0) {

      // A-Z
      query = query.orderBy(
        "title",
        descending: false,
      );

    } else if (filterIndex ==
        1) {

      // Z-A
      query = query.orderBy(
        "title",
        descending: true,
      );

    } else {

      // TERBARU
      query = query.orderBy(
        "createdAt",
        descending: true,
      );
    }

    return query.snapshots();
  }

  // ======================
  // DELETE STORY
  // ======================
  Future<void>
      deleteStory(
    String storyId,
  ) async {

    final l10n =
        AppLocalizations.of(context)!;

    // ======================
    // POPUP PERTAMA
    // ======================
    final firstConfirm =
        await showDialog<bool>(
      context: context,

      builder: (_) {

        return AlertDialog(
          title: Text(
            l10n.warning,
          ),

          content: Text(
            l10n.deleteStoryConfirm,
          ),

          actions: [

            TextButton(
              onPressed: () {

                Navigator.pop(
                  context,
                  false,
                );
              },

              child: Text(
                l10n.no,
              ),
            ),

            ElevatedButton(
              onPressed: () {

                Navigator.pop(
                  context,
                  true,
                );
              },

              child: Text(
                l10n.yes,
              ),
            ),
          ],
        );
      },
    );

    if (firstConfirm != true) {
      return;
    }

    // ======================
    // POPUP KEDUA
    // ======================
    final secondConfirm =
        await showDialog<bool>(
      context: context,

      builder: (_) {

        return AlertDialog(
          title: Text(
            l10n.lastWarning,
          ),

          content: Text(
            l10n.deleteStoryWarning,
          ),

          actions: [

            TextButton(
              onPressed: () {

                Navigator.pop(
                  context,
                  false,
                );
              },

              child: Text(
                l10n.cancel,
              ),
            ),

            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(
                backgroundColor:
                    Colors.red,
              ),

              onPressed: () {

                Navigator.pop(
                  context,
                  true,
                );
              },

              child: Text(
                l10n.delete,
              ),
            ),
          ],
        );
      },
    );

    if (secondConfirm != true) {
      return;
    }

    // ======================
    // DELETE FIRESTORE
    // ======================
    await FirebaseFirestore
        .instance
        .collection(
          "stories",
        )
        .doc(storyId)
        .delete();

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(

      SnackBar(
        content: Text(
          l10n.storyDeleted,
        ),
      ),
    );
  }

  // ======================
  // BUILD COVER
  // ======================
  Widget buildCover(
    String cover,
  ) {

    // DEFAULT
    if (cover.isEmpty) {

      return Image.asset(
        "assets/cover.png",

        width: 70,
        height: 70,

        fit: BoxFit.cover,
      );
    }

    // NETWORK
    if (cover.startsWith(
      "http",
    )) {

      return Image.network(
        cover,

        width: 70,
        height: 70,

        fit: BoxFit.cover,

        errorBuilder:
            (
          context,
          error,
          stackTrace,
        ) {

          return Image.asset(
            "assets/cover.png",

            width: 70,
            height: 70,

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

        width: 70,
        height: 70,

        fit: BoxFit.cover,
      );
    }

    // FILE
    final file =
        File(cover);

    if (!file.existsSync()) {

      return Image.asset(
        "assets/cover.png",

        width: 70,
        height: 70,

        fit: BoxFit.cover,
      );
    }

    return Image.file(
      file,

      width: 70,
      height: 70,

      fit: BoxFit.cover,

      errorBuilder:
          (
        context,
        error,
        stackTrace,
      ) {

        return Image.asset(
          "assets/cover.png",

          width: 70,
          height: 70,

          fit: BoxFit.cover,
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

    final filters =
        filterMenu(l10n);

    return Scaffold(
      backgroundColor:
          Colors.white,

      body: Stack(
        children: [

          // ======================
          // BACKGROUND
          // ======================
          Positioned.fill(
            child: Image.asset(
              "assets/awan.png",

              fit: BoxFit.cover,
            ),
          ),

          SafeArea(
            child: Stack(
              children: [

                Column(
                  children: [

                    const SizedBox(
                      height: 10,
                    ),

                    // ======================
                    // SEARCH BAR
                    // ======================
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
                              onChanged: (
                                v,
                              ) {

                                setState(() {

                                  searchQuery =
                                      v;
                                });
                              },

                              decoration:
                                  InputDecoration(
                                hintText:
                                    l10n.searchStory,

                                border:
                                    InputBorder.none,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    // ======================
                    // BUTTON BUAT CERITA
                    // ======================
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

                            Navigator.push(
                              context,

                              MaterialPageRoute(
                                builder:
                                    (_) =>
                                        const CreateStoryPage(),
                              ),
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

                                size: 22,
                              ),

                              const SizedBox(
                                width: 8,
                              ),

                              Text(
                                l10n.createStory,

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

                    // ======================
                    // FILTER
                    // ======================
                    SizedBox(
                      height: 40,

                      child:
                          ListView.builder(
                        scrollDirection:
                            Axis.horizontal,

                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),

                        itemCount:
                            filters.length,

                        itemBuilder:
                            (
                          context,
                          i,
                        ) {

                          bool active =
                              i ==
                                  filterIndex;

                          return Padding(
                            padding:
                                const EdgeInsets.only(
                              right: 12,
                            ),

                            child:
                                GestureDetector(
                              onTap: () {

                                setState(() {

                                  filterIndex =
                                      i;
                                });
                              },

                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(
                                  horizontal:
                                      15,
                                ),

                                decoration:
                                    BoxDecoration(
                                  borderRadius:
                                      BorderRadius.circular(
                                    10,
                                  ),

                                  color:
                                      active

                                          ? Colors.blue

                                          : Colors.white
                                              .withOpacity(
                                          0.7,
                                        ),
                                ),

                                alignment:
                                    Alignment.center,

                                child: Text(
                                  filters[i],

                                  style:
                                      TextStyle(
                                    color:
                                        active

                                            ? Colors.white

                                            : Colors.black87,

                                    fontWeight:
                                        FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    // ======================
                    // LIST CERITA
                    // ======================
                    Expanded(
                      child:
                          StreamBuilder<
                              QuerySnapshot>(
                        stream:
                            getStories(),

                        builder:
                            (
                          context,
                          snapshot,
                        ) {

                          // LOADING
                          if (snapshot
                                  .connectionState ==
                              ConnectionState
                                  .waiting) {

                            return const Center(
                              child:
                                  CircularProgressIndicator(),
                            );
                          }

                          // EMPTY
                          if (!snapshot
                                  .hasData ||
                              snapshot
                                  .data!
                                  .docs
                                  .isEmpty) {

                            return Center(
                              child: Text(
                                l10n.emptyStory,

                                style:
                                    const TextStyle(
                                  fontSize:
                                      16,

                                  color:
                                      Colors.black54,

                                  fontWeight:
                                      FontWeight.w500,
                                ),
                              ),
                            );
                          }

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

                              return (data[
                                              "title"] ??
                                          "")
                                      .toString()
                                      .toLowerCase()
                                      .contains(
                                        searchQuery
                                            .toLowerCase(),
                                      );
                            },
                          ).toList();

                          // SEARCH EMPTY
                          if (docs
                              .isEmpty) {

                            return Center(
                              child: Text(
                                l10n.emptyStory,

                                style:
                                    const TextStyle(
                                  fontSize:
                                      16,

                                  color:
                                      Colors.black54,

                                  fontWeight:
                                      FontWeight.w500,
                                ),
                              ),
                            );
                          }

                          return ListView.builder(
                            padding:
                                const EdgeInsets.only(
                              bottom: 100,
                            ),

                            itemCount:
                                docs.length,

                            itemBuilder:
                                (
                              context,
                              i,
                            ) {

                              final doc =
                                  docs[i];

                              final data =
                                  doc.data()
                                      as Map<
                                          String,
                                          dynamic>;

                              final cover =
                                  (data["coverImage"] ??
                                          "")
                                      .toString();

                              return GestureDetector(
                                onTap: () {

                                  if (deleteMode) {
                                    return;
                                  }

                                  Navigator.push(
                                    context,

                                    MaterialPageRoute(
                                      builder:
                                          (_) =>
                                              StoryOnClickPage(

                                        story:
                                            data,

                                        storyId:
                                            doc.id,
                                      ),
                                    ),
                                  );
                                },

                                child: Container(
                                  margin:
                                      const EdgeInsets.symmetric(
                                    vertical:
                                        6,

                                    horizontal:
                                        20,
                                  ),

                                  padding:
                                      const EdgeInsets.all(
                                    10,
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

                                  child: Row(
                                    children: [

                                      // COVER
                                      ClipRRect(
                                        borderRadius:
                                            BorderRadius.circular(
                                          10,
                                        ),

                                        child:
                                            buildCover(
                                          cover,
                                        ),
                                      ),

                                      const SizedBox(
                                        width: 12,
                                      ),

                                      // TEXT
                                      Expanded(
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
                                                    16,

                                                fontWeight:
                                                    FontWeight.w600,
                                              ),
                                            ),

                                            const SizedBox(
                                              height: 4,
                                            ),

                                            // DATE
                                            Text(
                                              data["createdAt"] !=
                                                      null

                                                  ? DateFormat(
                                                      "dd MMM yyyy",
                                                    ).format(
                                                      (data["createdAt"]
                                                              as Timestamp)
                                                          .toDate(),
                                                    )

                                                  : "-",

                                              style:
                                                  const TextStyle(
                                                color:
                                                    Colors.black54,
                                              ),
                                            ),

                                            const SizedBox(
                                              height: 4,
                                            ),

                                            // LOCATION
                                            Row(
                                              children: [

                                                const Icon(
                                                  Icons.place,

                                                  size:
                                                      14,

                                                  color:
                                                      Colors.grey,
                                                ),

                                                const SizedBox(
                                                  width:
                                                      4,
                                                ),

                                                Expanded(
                                                  child: Text(
                                                    (data["location"] ??
                                                                "")
                                                            .toString()
                                                            .isEmpty

                                                        ? l10n.emptyLocation

                                                        : data[
                                                            "location"],

                                                    style:
                                                        const TextStyle(
                                                      fontSize:
                                                          13,

                                                      color:
                                                          Colors.black54,
                                                    ),

                                                    maxLines:
                                                        1,

                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),

                                      // DELETE / NEXT ICON
                                      GestureDetector(
                                        onTap: () async {

                                          // DELETE MODE
                                          if (deleteMode) {

                                            await deleteStory(
                                              doc.id,
                                            );

                                            return;
                                          }

                                          // NORMAL MODE
                                          Navigator.push(
                                            context,

                                            MaterialPageRoute(
                                              builder:
                                                  (_) =>
                                                      StoryOnClickPage(

                                                story:
                                                    data,

                                                storyId:
                                                    doc.id,
                                              ),
                                            ),
                                          );
                                        },

                                        child: Icon(

                                          deleteMode
                                              ? Icons.delete
                                              : Icons
                                                  .arrow_forward_ios,

                                          size: 18,

                                          color:
                                              deleteMode
                                                  ? Colors.red
                                                  : Colors.grey,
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

                // FLOAT DELETE BUTTON
                Positioned(
                  right: 20,
                  bottom: 20,

                  child: FloatingActionButton(
                    backgroundColor:
                        deleteMode
                            ? Colors.red
                            : Colors.blue,

                    onPressed: () {

                      setState(() {

                        deleteMode =
                            !deleteMode;
                      });
                    },

                    child: Icon(

                      deleteMode
                          ? Icons.close
                          : Icons.delete,

                      color:
                          Colors.white,
                    ),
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