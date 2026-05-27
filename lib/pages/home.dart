import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

import 'package:jejak_cerita/l10n/app_localizations.dart';

// PAGES
import 'package:jejak_cerita/pages/add_story.dart';
import 'package:jejak_cerita/pages/add_album.dart';
import 'package:jejak_cerita/pages/story_onlick.dart';

class HomePageJejakCerita
    extends StatefulWidget {

  const HomePageJejakCerita({
    super.key,
  });

  @override
  State<HomePageJejakCerita>
      createState() =>
          _HomePageJejakCeritaState();
}

class _HomePageJejakCeritaState
    extends State<HomePageJejakCerita> {

  // =========================
  // GET USER DATA
  // =========================
  Future<Map<String, dynamic>?>
      getUserData() async {

    final uid =
        FirebaseAuth
            .instance
            .currentUser
            ?.uid;

    if (uid == null) {
      return null;
    }

    final doc =
        await FirebaseFirestore
            .instance
            .collection("users")
            .doc(uid)
            .get();

    return doc.data();
  }

  // =========================
  // GET STORIES
  // =========================
  Stream<QuerySnapshot>
      getStories() {

    return FirebaseFirestore
        .instance
        .collection("stories")
        .orderBy(
          "createdAt",
          descending: true,
        )
        .limit(10)
        .snapshots();
  }

  // =========================
  // BUILD IMAGE
  // =========================
  Widget buildImage(
    String path,
  ) {

    // NETWORK IMAGE
    if (path.startsWith(
      "http",
    )) {

      return Image.network(
        path,

        fit: BoxFit.cover,

        errorBuilder:
            (
          context,
          error,
          stackTrace,
        ) {

          return Image.asset(
            "assets/cover.png",

            fit: BoxFit.cover,
          );
        },
      );
    }

    // ASSET IMAGE
    if (path.startsWith(
      "assets/",
    )) {

      return Image.asset(
        path,

        fit: BoxFit.cover,
      );
    }

    // FILE IMAGE
    final file =
        File(path);

    if (!file.existsSync()) {

      return Image.asset(
        "assets/cover.png",

        fit: BoxFit.cover,
      );
    }

    return Image.file(
      file,

      fit: BoxFit.cover,

      errorBuilder:
          (
        context,
        error,
        stackTrace,
      ) {

        return Image.asset(
          "assets/cover.png",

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

    return Scaffold(

      backgroundColor:
          const Color(
        0xfff8fafc,
      ),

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
            child: LayoutBuilder(
              builder: (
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

                    child: IntrinsicHeight(
                      child: Padding(
                        padding:
                            const EdgeInsets.only(
                          left: 20,
                          right: 20,
                          top: 18,
                          bottom: 12,
                        ),

                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            // =========================
                            // USER
                            // =========================
                            FutureBuilder(
                              future:
                                  getUserData(),

                              builder:
                                  (
                                context,
                                snapshot,
                              ) {

                                if (!snapshot
                                    .hasData) {

                                  return Text(
                                    l10n.halo,

                                    style:
                                        const TextStyle(
                                      fontSize:
                                          24,

                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  );
                                }

                                final data =
                                    snapshot
                                        .data!;

                                final name =
                                    data["name"] ??
                                        "User";

                                return Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment
                                          .start,

                                  children: [

                                    Text(
                                      l10n.haloName(
                                        name,
                                      ),

                                      style:
                                          const TextStyle(
                                        fontSize:
                                            25,

                                        fontWeight:
                                            FontWeight
                                                .w800,

                                        color:
                                            Color(
                                          0xff111827,
                                        ),
                                      ),
                                    ),

                                    const SizedBox(
                                      height: 4,
                                    ),

                                    Text(
                                      l10n
                                          .welcomeBack,

                                      style:
                                          const TextStyle(
                                        fontSize:
                                            14,

                                        color:
                                            Colors.black54,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),

                            const SizedBox(
                              height: 10,
                            ),

                            // =========================
                            // SEARCH + NOTIFICATION
                            // =========================
                            Row(
                              children: [

                                // SEARCH
                                Expanded(
                                  child:
                                      Container(
                                    padding:
                                        const EdgeInsets.symmetric(
                                      horizontal:
                                          15,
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
                                              10,
                                        ),
                                      ],
                                    ),

                                    child:
                                        TextField(
                                      decoration:
                                          InputDecoration(
                                        border:
                                            InputBorder.none,

                                        icon:
                                            const Icon(
                                          Icons
                                              .search,
                                        ),

                                        hintText:
                                            l10n
                                                .searchAll,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  width: 14,
                                ),

                                // NOTIFICATION
                                Container(

                                  width: 52,
                                  height: 52,

                                  decoration:
                                      BoxDecoration(

                                    color:
                                        Colors.white,

                                    shape:
                                        BoxShape.circle,

                                    boxShadow: [

                                      BoxShadow(
                                        color: Colors
                                            .black
                                            .withOpacity(
                                          0.06,
                                        ),

                                        blurRadius:
                                            12,

                                        offset:
                                            const Offset(
                                          0,
                                          4,
                                        ),
                                      ),
                                    ],
                                  ),

                                  child:
                                      const Icon(
                                    Icons
                                        .notifications_none,

                                    size: 24,

                                    color:
                                        Colors.black87,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                              height: 30,
                            ),

                            // =========================
                            // MENU
                            // =========================
                            Row(
                              children: [

                                // CREATE STORY
                                Expanded(
                                  child:
                                      GestureDetector(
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

                                    child:
                                        Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                        vertical:
                                            22,
                                      ),

                                      decoration:
                                          BoxDecoration(
                                        color:
                                            Colors.white,

                                        borderRadius:
                                            BorderRadius.circular(
                                          24,
                                        ),

                                        boxShadow: [

                                          BoxShadow(
                                            color: Colors
                                                .black
                                                .withOpacity(
                                              0.05,
                                            ),

                                            blurRadius:
                                                10,
                                          ),
                                        ],
                                      ),

                                      child:
                                          Column(
                                        children: [

                                          const Icon(
                                            Icons
                                                .add_circle,

                                            size:
                                                36,

                                            color:
                                                Colors.orange,
                                          ),

                                          const SizedBox(
                                            height:
                                                10,
                                          ),

                                          Text(
                                            l10n
                                                .createStory,

                                            style:
                                                const TextStyle(
                                              fontSize:
                                                  16,

                                              fontWeight:
                                                  FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  width: 16,
                                ),

                                // CREATE ALBUM
                                Expanded(
                                  child:
                                      GestureDetector(
                                    onTap: () {

                                      CreateAlbumDialog
                                          .show(
                                        context,
                                      );
                                    },

                                    child:
                                        Container(
                                      padding:
                                          const EdgeInsets.symmetric(
                                        vertical:
                                            22,
                                      ),

                                      decoration:
                                          BoxDecoration(
                                        color:
                                            Colors.white,

                                        borderRadius:
                                            BorderRadius.circular(
                                          24,
                                        ),

                                        boxShadow: [

                                          BoxShadow(
                                            color: Colors
                                                .black
                                                .withOpacity(
                                              0.05,
                                            ),

                                            blurRadius:
                                                10,
                                          ),
                                        ],
                                      ),

                                      child:
                                          Column(
                                        children: [

                                          const Icon(
                                            Icons
                                                .collections_bookmark,

                                            size:
                                                36,

                                            color:
                                                Colors.blue,
                                          ),

                                          const SizedBox(
                                            height:
                                                10,
                                          ),

                                          Text(
                                            l10n
                                                .createAlbum,

                                            style:
                                                const TextStyle(
                                              fontSize:
                                                  16,

                                              fontWeight:
                                                  FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                              height: 35,
                            ),

                            // =========================
                            // TITLE
                            // =========================
                            Text(
                              l10n.latestStory,

                              style:
                                  const TextStyle(
                                fontSize: 24,

                                fontWeight:
                                    FontWeight
                                        .w800,
                              ),
                            ),

                            const SizedBox(
                              height: 18,
                            ),

                            // =========================
                            // STORY LIST
                            // =========================
                            StreamBuilder(
                              stream:
                                  getStories(),

                              builder:
                                  (
                                context,
                                AsyncSnapshot<
                                        QuerySnapshot>
                                    snapshot,
                              ) {

                                if (snapshot
                                        .connectionState ==
                                    ConnectionState
                                        .waiting) {

                                  return const Center(
                                    child:
                                        CircularProgressIndicator(),
                                  );
                                }

                                if (!snapshot
                                        .hasData ||
                                    snapshot
                                        .data!
                                        .docs
                                        .isEmpty) {

                                  return Center(
                                    child: Container(
                                      width:
                                          double.infinity,

                                      padding:
                                          const EdgeInsets.all(
                                        25,
                                      ),

                                      decoration:
                                          BoxDecoration(
                                        color:
                                            Colors.white,

                                        borderRadius:
                                            BorderRadius.circular(
                                          24,
                                        ),
                                      ),

                                      child: Center(
                                        child: Text(
                                          l10n
                                              .emptyStory,
                                        ),
                                      ),
                                    ),
                                  );
                                }

                                final stories =
                                    snapshot
                                        .data!
                                        .docs;

                                return Column(
                                  children:
                                      List.generate(
                                    stories.length,

                                    (
                                      index,
                                    ) {

                                      final data =
                                          stories[index]
                                                  .data()
                                              as Map<
                                                  String,
                                                  dynamic>;

                                      String cover =
                                          "assets/cover.png";

                                      if (data[
                                                  "coverImage"] !=
                                              null &&
                                          data["coverImage"]
                                              .toString()
                                              .isNotEmpty) {

                                        cover =
                                            data[
                                                "coverImage"];
                                      }

                                      else if (data[
                                                  "photos"] !=
                                              null &&
                                          (data["photos"]
                                                  as List)
                                              .isNotEmpty) {

                                        cover =
                                            data[
                                                "photos"][0];
                                      }

                                      String date =
                                          "-";

                                      if (data[
                                              "createdAt"] !=
                                          null) {

                                        date = DateFormat(
                                          "dd MMM yyyy",
                                        ).format(
                                          (
                                            data["createdAt"]
                                                as Timestamp
                                          ).toDate(),
                                        );
                                      }

                                      return GestureDetector(
                                        onTap: () {

                                          Navigator.push(
                                            context,

                                            MaterialPageRoute(
                                              builder:
                                                  (_) =>
                                                      StoryOnClickPage(

                                                story:
                                                    data,

                                                storyId:
                                                    stories[index]
                                                        .id,
                                              ),
                                            ),
                                          );
                                        },

                                        child:
                                            Container(
                                          margin:
                                              const EdgeInsets.only(
                                            bottom:
                                                20,
                                          ),

                                          decoration:
                                              BoxDecoration(
                                            color:
                                                Colors.white,

                                            borderRadius:
                                                BorderRadius.circular(
                                              26,
                                            ),

                                            boxShadow: [

                                              BoxShadow(
                                                color: Colors
                                                    .black
                                                    .withOpacity(
                                                  0.05,
                                                ),

                                                blurRadius:
                                                    10,
                                              ),
                                            ],
                                          ),

                                          child:
                                              Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment
                                                    .start,

                                            children: [

                                              ClipRRect(
                                                borderRadius:
                                                    const BorderRadius.vertical(
                                                  top:
                                                      Radius.circular(
                                                    26,
                                                  ),
                                                ),

                                                child:
                                                    SizedBox(
                                                  height:
                                                      190,

                                                  width:
                                                      double.infinity,

                                                  child:
                                                      buildImage(
                                                    cover,
                                                  ),
                                                ),
                                              ),

                                              Padding(
                                                padding:
                                                    const EdgeInsets.all(
                                                  18,
                                                ),

                                                child:
                                                    Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .start,

                                                  children: [

                                                    Text(
                                                      data["title"] ??
                                                          l10n.title,

                                                      style:
                                                          const TextStyle(
                                                        fontSize:
                                                            20,

                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),

                                                    const SizedBox(
                                                      height:
                                                          10,
                                                    ),

                                                    Row(
                                                      children: [

                                                        const Icon(
                                                          Icons.place,

                                                          size:
                                                              16,

                                                          color:
                                                              Colors.grey,
                                                        ),

                                                        const SizedBox(
                                                          width:
                                                              5,
                                                        ),

                                                        Expanded(
                                                          child:
                                                              Text(

                                                            data["location"] ??
                                                                l10n.emptyLocation,

                                                            style:
                                                                const TextStyle(
                                                              color:
                                                                  Colors.black54,
                                                            ),

                                                            overflow:
                                                                TextOverflow.ellipsis,
                                                          ),
                                                        ),

                                                        Text(
                                                          date,

                                                          style:
                                                              const TextStyle(
                                                            fontSize:
                                                                12,

                                                            color:
                                                                Colors.black45,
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
                                  ),
                                );
                              },
                            ),

                            const SizedBox(
                              height: 120,
                            ),
                          ],
                        ),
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
}