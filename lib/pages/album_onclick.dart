import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:jejak_cerita/l10n/app_localizations.dart';

// PAGE
import 'package:jejak_cerita/pages/story_onlick.dart';

class AlbumOnClickPage extends StatefulWidget {

  final String albumId;
  final String albumName;
  final String coverImage;

  const AlbumOnClickPage({
    super.key,
    required this.albumId,
    required this.albumName,
    required this.coverImage,
  });

  @override
  State<AlbumOnClickPage>
      createState() =>
          _AlbumOnClickPageState();
}

class _AlbumOnClickPageState
    extends State<AlbumOnClickPage> {

  bool isEditMode = false;

  String currentCover = "";

  String currentAlbumName = "";

  late TextEditingController
      albumNameController;

  final FocusNode
      albumNameFocus =
          FocusNode();

  // =========================
  // INIT
  // =========================
  @override
  void initState() {

    super.initState();

    currentCover =
        widget.coverImage;

    currentAlbumName =
        widget.albumName;

    albumNameController =
        TextEditingController(
      text:
          currentAlbumName,
    );
  }

  @override
  void dispose() {

    albumNameController
        .dispose();

    albumNameFocus
        .dispose();

    super.dispose();
  }

  // =========================
  // GET STORIES
  // =========================
  Future<List<DocumentSnapshot>>
      getStories() async {

    final albumDoc =
        await FirebaseFirestore
            .instance
            .collection("albums")
            .doc(widget.albumId)
            .get();

    if (!albumDoc.exists) {
      return [];
    }

    final data =
        albumDoc.data()
            as Map<String, dynamic>;

    final List storyIds =
        data["storyIds"] ?? [];

    if (storyIds.isEmpty) {
      return [];
    }

    final futures =
        storyIds.map((id) {

      return FirebaseFirestore
          .instance
          .collection("stories")
          .doc(id)
          .get();
    }).toList();

    final stories =
        await Future.wait(
      futures,
    );

    return stories.where(
      (story) {

        return story.exists;
      },
    ).toList();
  }

  // =========================
  // REMOVE STORY
  // =========================
  Future<void>
      removeFromAlbum(
    String storyId,
  ) async {

    final albumRef =
        FirebaseFirestore
            .instance
            .collection("albums")
            .doc(widget.albumId);

    final albumDoc =
        await albumRef.get();

    final data =
        albumDoc.data()
            as Map<String, dynamic>;

    List storyIds =
        List.from(
      data["storyIds"] ?? [],
    );

    storyIds.remove(
      storyId,
    );

    await albumRef.update({

      "storyIds":
          storyIds,
    });

    setState(() {});
  }

  // =========================
  // CHANGE COVER
  // =========================
  Future<void>
      changeCover() async {

    final picker =
        ImagePicker();

    final picked =
        await picker.pickImage(

      source:
          ImageSource.gallery,

      imageQuality:
          80,
    );

    if (picked == null) {
      return;
    }

    await FirebaseFirestore
        .instance
        .collection("albums")
        .doc(widget.albumId)
        .update({

      "coverImage":
          picked.path,
    });

    setState(() {

      currentCover =
          picked.path;
    });
  }

  // =========================
  // SAVE ALBUM NAME
  // =========================
  Future<void>
      saveAlbumName() async {

    final newName =
        albumNameController.text
            .trim();

    if (newName.isEmpty) {
      return;
    }

    await FirebaseFirestore
        .instance
        .collection(
          "albums",
        )
        .doc(
          widget.albumId,
        )
        .update({

      "title":
          newName,
    });

    setState(() {

      currentAlbumName =
          newName;
    });
  }

  // =========================
  // ADD STORY POPUP
  // =========================
  Future<void>
      showAddStoryPopup() async {

    final l10n =
        AppLocalizations.of(context)!;

    final albumDoc =
        await FirebaseFirestore
            .instance
            .collection("albums")
            .doc(widget.albumId)
            .get();

    final albumData =
        albumDoc.data()
            as Map<String, dynamic>;

    final List currentStoryIds =
        albumData["storyIds"] ??
            [];

    final snapshot =
        await FirebaseFirestore
            .instance
            .collection("stories")
            .get();

    final stories =
        snapshot.docs.where(
      (doc) {

        return !currentStoryIds
            .contains(
          doc.id,
        );
      },
    ).toList();

    if (!mounted) {
      return;
    }

    showModalBottomSheet(
      context: context,

      backgroundColor:
          Colors.white,

      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(
            30,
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
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,

            mainAxisSize:
                MainAxisSize.min,

            children: [

              Text(
                l10n.addStory,

                style:
                    const TextStyle(
                  fontSize: 24,

                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(
                height: 20,
              ),

              if (stories.isEmpty)

                Padding(
                  padding:
                      const EdgeInsets.symmetric(
                    vertical: 30,
                  ),

                  child: Center(
                    child: Text(
                      l10n
                          .allStoryAdded,
                    ),
                  ),
                )

              else

                Flexible(
                  child:
                      ListView.builder(
                    shrinkWrap: true,

                    itemCount:
                        stories.length,

                    itemBuilder:
                        (
                      context,
                      index,
                    ) {

                      final story =
                          stories[index]
                              .data();

                      final storyId =
                          stories[index]
                              .id;

                      return Container(
                        margin:
                            const EdgeInsets.only(
                          bottom: 12,
                        ),

                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),

                        decoration:
                            BoxDecoration(
                          color:
                              const Color(
                            0xfff8fafc,
                          ),

                          borderRadius:
                              BorderRadius.circular(
                            18,
                          ),
                        ),

                        child: Row(
                          children: [

                            Expanded(
                              child: Text(
                                story["title"] ??
                                    l10n.title,

                                style:
                                    const TextStyle(
                                  fontSize:
                                      16,

                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                            ),

                            GestureDetector(
                              onTap:
                                  () async {

                                final albumRef =
                                    FirebaseFirestore
                                        .instance
                                        .collection(
                                          "albums",
                                        )
                                        .doc(
                                          widget.albumId,
                                        );

                                final album =
                                    await albumRef
                                        .get();

                                List storyIds =
                                    List.from(
                                  album.data()?[
                                          "storyIds"] ??
                                      [],
                                );

                                if (!storyIds
                                    .contains(
                                  storyId,
                                )) {

                                  storyIds.add(
                                    storyId,
                                  );

                                  await albumRef
                                      .update({

                                    "storyIds":
                                        storyIds,
                                  });
                                }

                                if (!mounted) {
                                  return;
                                }

                                Navigator.pop(
                                  context,
                                );

                                setState(() {});
                              },

                              child: Container(
                                width: 38,
                                height: 38,

                                decoration:
                                    BoxDecoration(
                                  color:
                                      const Color(
                                    0xff2563eb,
                                  ),

                                  borderRadius:
                                      BorderRadius.circular(
                                    12,
                                  ),
                                ),

                                child:
                                    const Icon(
                                  Icons.add,

                                  color:
                                      Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // =========================
  // BUILD IMAGE
  // =========================
  Widget buildImage(
    String path, {

    double? width,
    double? height,

    BorderRadius? radius,
  }) {

    Widget image;

    // NETWORK
    if (path.startsWith(
      "http",
    )) {

      image = Image.network(
        path,

        width: width,
        height: height,

        fit: BoxFit.cover,

        errorBuilder:
            (
          context,
          error,
          stackTrace,
        ) {

          return Image.asset(
            "assets/cover.png",

            width: width,
            height: height,

            fit: BoxFit.cover,
          );
        },
      );
    }

    // ASSET
    else if (path.startsWith(
      "assets/",
    )) {

      image = Image.asset(
        path,

        width: width,
        height: height,

        fit: BoxFit.cover,
      );
    }

    // FILE
    else {

      final file =
          File(path);

      if (!file.existsSync()) {

        image = Image.asset(
          "assets/cover.png",

          width: width,
          height: height,

          fit: BoxFit.cover,
        );

      } else {

        image = Image.file(
          file,

          width: width,
          height: height,

          fit: BoxFit.cover,

          errorBuilder:
              (
            context,
            error,
            stackTrace,
          ) {

            return Image.asset(
              "assets/cover.png",

              width: width,
              height: height,

              fit: BoxFit.cover,
            );
          },
        );
      }
    }

    if (radius != null) {

      return ClipRRect(
        borderRadius:
            radius,

        child: image,
      );
    }

    return image;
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

          // CONTENT
          SingleChildScrollView(
            child: ConstrainedBox(

              constraints:
                  BoxConstraints(
                minHeight:
                    MediaQuery.of(
                      context,
                    )
                        .size
                        .height,
              ),

              child: Column(
                children: [

                  // COVER
                  Stack(
                    children: [

                      buildImage(
                        currentCover,

                        width:
                            double.infinity,

                        height: 280,
                      ),

                      // EDIT OVERLAY
                      if (isEditMode)

                        Positioned.fill(
                          child:
                              GestureDetector(
                            onTap:
                                changeCover,

                            child:
                                Container(
                              color:
                                  Colors.black
                                      .withOpacity(
                                0.35,
                              ),

                              child:
                                  Center(
                                child: Column(
                                  mainAxisSize:
                                      MainAxisSize.min,

                                  children: [

                                    const Icon(
                                      Icons.image,

                                      color:
                                          Colors.white,

                                      size:
                                          42,
                                    ),

                                    const SizedBox(
                                      height:
                                          10,
                                    ),

                                    const Text(
                                      "Ganti Cover",

                                      style:
                                          TextStyle(
                                        color:
                                            Colors.white,

                                        fontSize:
                                            18,

                                        fontWeight:
                                            FontWeight.w700,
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

                  // BODY
                  Transform.translate(
                    offset:
                        const Offset(
                      0,
                      -8,
                    ),

                    child: Container(
                      width:
                          double.infinity,

                      padding:
                          const EdgeInsets.only(
                        left: 20,
                        right: 20,
                        top: 28,
                        bottom: 40,
                      ),

                      decoration:
                          const BoxDecoration(
                        color:
                            Colors.white,

                        borderRadius:
                            BorderRadius.only(
                          topLeft:
                              Radius.circular(
                            18,
                          ),

                          topRight:
                              Radius.circular(
                            18,
                          ),
                        ),
                      ),

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [

                          // TITLE + BUTTON
                          Row(
                            children: [

                              Expanded(
                                child:

                                    isEditMode

                                        ? GestureDetector(
                                            onTap: () {

                                              FocusScope.of(
                                                context,
                                              ).requestFocus(
                                                albumNameFocus,
                                              );
                                            },

                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 14,
                                                vertical: 10,
                                              ),

                                              decoration:
                                                  BoxDecoration(
                                                color:
                                                    const Color(
                                                  0xfff8fafc,
                                                ),

                                                borderRadius:
                                                    BorderRadius.circular(
                                                  14,
                                                ),

                                                border: Border.all(
                                                  color:
                                                      Colors.blue.withOpacity(
                                                    0.4,
                                                  ),
                                                ),
                                              ),

                                              child: TextField(
                                                controller:
                                                    albumNameController,

                                                focusNode:
                                                    albumNameFocus,

                                                autofocus:
                                                    false,

                                                onSubmitted:
                                                    (_) {

                                                  saveAlbumName();
                                                },

                                                onTapOutside:
                                                    (_) {

                                                  saveAlbumName();
                                                },

                                                style:
                                                    const TextStyle(
                                                  fontSize:
                                                      28,

                                                  fontWeight:
                                                      FontWeight.w800,

                                                  color:
                                                      Color(
                                                    0xff172554,
                                                  ),
                                                ),

                                                decoration:
                                                    const InputDecoration(
                                                  isDense:
                                                      true,

                                                  border:
                                                      InputBorder.none,

                                                  hintText:
                                                      "Nama album",
                                                ),
                                              ),
                                            ),
                                          )

                                        : Text(
                                            currentAlbumName,

                                            style:
                                                const TextStyle(
                                              fontSize:
                                                  30,

                                              fontWeight:
                                                  FontWeight.w800,

                                              color:
                                                  Color(
                                                0xff172554,
                                              ),
                                            ),
                                          ),
                              ),

                              GestureDetector(
                                onTap:
                                    showAddStoryPopup,

                                child: Text(
                                  "+ ${l10n.addStory}",

                                  style:
                                      const TextStyle(
                                    fontSize:
                                        15,

                                    fontWeight:
                                        FontWeight.w600,

                                    color:
                                        Color(
                                      0xff2563eb,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                            height: 18,
                          ),

                          // STORIES
                          FutureBuilder<
                              List<
                                  DocumentSnapshot>>(
                            future:
                                getStories(),

                            builder:
                                (
                              context,
                              snapshot,
                            ) {

                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {

                                return const Center(
                                  child: Padding(
                                    padding:
                                        EdgeInsets.all(
                                      40,
                                    ),

                                    child:
                                        CircularProgressIndicator(),
                                  ),
                                );
                              }

                              if (!snapshot.hasData ||
                                  snapshot.data!.isEmpty) {

                                return Container(
                                  width:
                                      double.infinity,

                                  padding:
                                      const EdgeInsets.all(
                                    25,
                                  ),

                                  decoration:
                                      BoxDecoration(
                                    color:
                                        const Color(
                                      0xfff8fafc,
                                    ),

                                    borderRadius:
                                        BorderRadius.circular(
                                      24,
                                    ),
                                  ),

                                  child:
                                      Center(
                                    child: Text(
                                      l10n.emptyStoryAlbum,
                                    ),
                                  ),
                                );
                              }

                              final stories =
                                  snapshot.data!;

                              return Column(
                                children:
                                    List.generate(
                                  stories.length,

                                  (index) {

                                    final story =
                                        stories[index]
                                                .data()
                                            as Map<
                                                String,
                                                dynamic>;

                                    final storyId =
                                        stories[index]
                                            .id;

                                    String cover =
                                        "assets/cover.png";

                                    if (story["coverImage"] !=
                                            null &&
                                        story["coverImage"]
                                            .toString()
                                            .isNotEmpty) {

                                      cover =
                                          story["coverImage"];
                                    }

                                    String date =
                                        "-";

                                    if (story["createdAt"] !=
                                        null) {

                                      date =
                                          DateFormat(
                                        "dd MMM yyyy",
                                      ).format(
                                        (
                                          story["createdAt"]
                                              as Timestamp
                                        ).toDate(),
                                      );
                                    }

                                    return GestureDetector(
                                      onTap: () {

                                        if (isEditMode) {
                                          return;
                                        }

                                        Navigator.push(
                                          context,

                                          MaterialPageRoute(
                                            builder:
                                                (_) =>
                                                    StoryOnClickPage(

                                              story:
                                                  story,

                                              storyId:
                                                  storyId,
                                            ),
                                          ),
                                        );
                                      },

                                      child: Container(
                                        margin:
                                            const EdgeInsets.only(
                                          bottom: 10,
                                        ),

                                        padding:
                                            const EdgeInsets.all(
                                          10,
                                        ),

                                        decoration:
                                            BoxDecoration(
                                          color:
                                              const Color(
                                            0xfff8fafc,
                                          ),

                                          borderRadius:
                                              BorderRadius.circular(
                                            20,
                                          ),
                                        ),

                                        child: Row(
                                          children: [

                                            // IMAGE
                                            buildImage(
                                              cover,

                                              width: 82,
                                              height: 82,

                                              radius:
                                                  BorderRadius.circular(
                                                16,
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

                                                  Text(
                                                    story["title"] ??
                                                        l10n.title,

                                                    maxLines: 2,

                                                    overflow:
                                                        TextOverflow.ellipsis,

                                                    style:
                                                        const TextStyle(
                                                      fontSize:
                                                          20,

                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),

                                                  const SizedBox(
                                                    height: 5,
                                                  ),

                                                  Text(
                                                    date,

                                                    style:
                                                        const TextStyle(
                                                      fontSize:
                                                          13,

                                                      color:
                                                          Colors.black54,
                                                    ),
                                                  ),

                                                  const SizedBox(
                                                    height: 5,
                                                  ),

                                                  Row(
                                                    children: [

                                                      const Icon(
                                                        Icons.location_on,

                                                        size: 15,

                                                        color:
                                                            Colors.black45,
                                                      ),

                                                      const SizedBox(
                                                        width: 4,
                                                      ),

                                                      Expanded(
                                                        child: Text(

                                                          story["location"] != null &&
                                                                  story["location"]
                                                                      .toString()
                                                                      .trim()
                                                                      .isNotEmpty

                                                              ? story["location"]

                                                              : l10n.emptyLocation,

                                                          style:
                                                              const TextStyle(
                                                            fontSize:
                                                                12,

                                                            color:
                                                                Colors.black45,
                                                          ),

                                                          overflow:
                                                              TextOverflow.ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),

                                            // DELETE / ARROW
                                            isEditMode

                                                ? GestureDetector(
                                                    onTap:
                                                        () async {

                                                      await removeFromAlbum(
                                                        storyId,
                                                      );
                                                    },

                                                    child: Container(
                                                      width: 38,
                                                      height: 38,

                                                      decoration:
                                                          BoxDecoration(
                                                        color: Colors.red
                                                            .withOpacity(
                                                          0.1,
                                                        ),

                                                        borderRadius:
                                                            BorderRadius.circular(
                                                          12,
                                                        ),
                                                      ),

                                                      child:
                                                          const Icon(
                                                        Icons.delete,

                                                        color:
                                                            Colors.red,
                                                      ),
                                                    ),
                                                  )

                                                : const Icon(
                                                    Icons.chevron_right,

                                                    color:
                                                        Colors.black38,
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
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // FLOATING BUTTONS
          SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),

              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment
                        .spaceBetween,

                children: [

                  // BACK
                  GestureDetector(
                    onTap: () {

                      Navigator.pop(
                        context,
                      );
                    },

                    child: Container(
                      width: 52,
                      height: 52,

                      decoration:
                          BoxDecoration(
                        color:
                            Colors.white,

                        borderRadius:
                            BorderRadius.circular(
                          18,
                        ),
                      ),

                      child:
                          const Icon(
                        Icons.arrow_back_ios_new,
                      ),
                    ),
                  ),

                  // EDIT
                  GestureDetector(
                    onTap:
                        () async {

                      if (isEditMode) {

                        await saveAlbumName();

                        albumNameFocus
                            .unfocus();
                      }

                      setState(() {

                        isEditMode =
                            !isEditMode;
                      });
                    },

                    child: Container(
                      width: 52,
                      height: 52,

                      decoration:
                          BoxDecoration(
                        color:
                            Colors.white,

                        borderRadius:
                            BorderRadius.circular(
                          18,
                        ),
                      ),

                      child:
                          Icon(

                        isEditMode

                            ? Icons.close

                            : Icons.edit,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}