import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:photo_view/photo_view.dart';


import 'package:jejak_cerita/l10n/app_localizations.dart';

class StoryOnClickPage extends StatefulWidget {

  final Map<String, dynamic> story;

  final String storyId;

  const StoryOnClickPage({
    super.key,
    required this.story,
    required this.storyId,
  });

  @override
  State<StoryOnClickPage> createState() =>
      _StoryOnClickPageState();
}

class _StoryOnClickPageState
    extends State<StoryOnClickPage> {

  // =========================
  // OPEN IMAGE
  // =========================
  void openImage(
    String currentPath,
  ) {

    final List photos =
        widget.story["photos"] ?? [];

    int initialIndex =
        photos.indexOf(
      currentPath,
    );

    if (initialIndex < 0) {
      initialIndex = 0;
    }

    final PageController
        pageController =
            PageController(
      initialPage:
          initialIndex,
    );

    showDialog(
      context: context,

      barrierColor:
          Colors.black,

      builder: (_) {

        int currentIndex =
            initialIndex;

        return StatefulBuilder(
          builder:
              (
            context,
            setState,
          ) {

            return Scaffold(
              backgroundColor:
                  Colors.black,

              body: Stack(
                children: [

                  // IMAGE SLIDER
                  PageView.builder(
                    controller:
                        pageController,

                    itemCount:
                        photos.length,

                    onPageChanged:
                        (index) {

                      setState(() {

                        currentIndex =
                            index;
                      });
                    },

                    itemBuilder:
                        (
                      context,
                      index,
                    ) {

                      final photo =
                          photos[index]
                              .toString();

                      ImageProvider
                          imageProvider;

                      // NETWORK
                      if (photo.startsWith(
                        "http",
                      )) {

                        imageProvider =
                            NetworkImage(
                          photo,
                        );
                      }

                      // ASSET
                      else if (photo.startsWith(
                        "assets/",
                      )) {

                        imageProvider =
                            AssetImage(
                          photo,
                        );
                      }

                      // FILE
                      else {

                        imageProvider =
                            FileImage(
                          File(photo),
                        );
                      }

                      return PhotoView(
                        imageProvider:
                            imageProvider,

                        backgroundDecoration:
                            const BoxDecoration(
                          color:
                              Colors.black,
                        ),

                        minScale:
                            PhotoViewComputedScale
                                .contained,

                        maxScale:
                            PhotoViewComputedScale
                                    .covered *
                                5,
                      );
                    },
                  ),

                  // CLOSE BUTTON
                  Positioned(
                    top: 50,
                    right: 20,

                    child:
                        GestureDetector(
                      onTap: () {

                        Navigator.pop(
                          context,
                        );
                      },

                      child: Container(
                        width: 45,
                        height: 45,

                        decoration:
                            BoxDecoration(
                          color: Colors
                              .white
                              .withOpacity(
                            0.2,
                          ),

                          shape:
                              BoxShape.circle,
                        ),

                        child:
                            const Icon(
                          Icons.close,

                          color:
                              Colors.white,
                        ),
                      ),
                    ),
                  ),

                  // INDICATOR
                  Positioned(
                    bottom: 40,
                    left: 0,
                    right: 0,

                    child: Center(
                      child: Container(
                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),

                        decoration:
                            BoxDecoration(
                          color: Colors
                              .black
                              .withOpacity(
                            0.4,
                          ),

                          borderRadius:
                              BorderRadius.circular(
                            20,
                          ),
                        ),

                        child: Text(

                          "${currentIndex + 1} / ${photos.length}",

                          style:
                              const TextStyle(
                            color:
                                Colors.white,

                            fontSize:
                                14,

                            fontWeight:
                                FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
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

    BoxFit fit =
        BoxFit.cover,
  }) {

    // NETWORK
    if (path.startsWith(
      "http",
    )) {

      return Image.network(
        path,

        width: width,
        height: height,

        fit: fit,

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

            fit: fit,
          );
        },
      );
    }

    // ASSET
    if (path.startsWith(
      "assets/",
    )) {

      return Image.asset(
        path,

        width: width,
        height: height,

        fit: fit,
      );
    }

    // FILE
    return Image.file(
      File(path),

      width: width,
      height: height,

      fit: fit,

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

          fit: fit,
        );
      },
    );
  }

  // =========================
  // EDIT STORY
  // =========================
  Future<void> editStory() async {

    final l10n =
    AppLocalizations.of(context)!;

    final titleC =
    TextEditingController(
    text:
    widget.story["title"],
    );

    final contentC =
    TextEditingController(
    text:
    widget.story["content"],
    );

    final locationC =
    TextEditingController(
    text:
    widget.story["location"],
    );

    List<dynamic> photos =
    List.from(
    widget.story["photos"] ?? [],
    );

    await showModalBottomSheet(
    context: context,

    
    isScrollControlled: true,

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

      return StatefulBuilder(
        builder:
            (
          context,
          setSheetState,
        ) {

          return Padding(
            padding:
                EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,

              bottom:
                  MediaQuery.of(
                context,
              ).viewInsets.bottom +
                      20,
            ),

            child:
                SingleChildScrollView(
              child: Column(
                mainAxisSize:
                    MainAxisSize.min,

                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,

                children: [

                  Text(
                    l10n.editStory,

                    style:
                        const TextStyle(
                      fontSize:
                          24,

                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  const SizedBox(
                    height: 24,
                  ),

                  TextField(
                    controller:
                        titleC,

                    decoration:
                        InputDecoration(
                      hintText:
                          l10n.title,

                      filled: true,

                      fillColor:
                          const Color(
                        0xfff3f4f6,
                      ),

                      border:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          16,
                        ),

                        borderSide:
                            BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  TextField(
                    controller:
                        locationC,

                    decoration:
                        InputDecoration(
                      hintText:
                          l10n.location,

                      filled: true,

                      fillColor:
                          const Color(
                        0xfff3f4f6,
                      ),

                      border:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          16,
                        ),

                        borderSide:
                            BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 16,
                  ),

                  TextField(
                    controller:
                        contentC,

                    maxLines: 5,

                    decoration:
                        InputDecoration(
                      hintText:
                          l10n.story,

                      filled: true,

                      fillColor:
                          const Color(
                        0xfff3f4f6,
                      ),

                      border:
                          OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(
                          16,
                        ),

                        borderSide:
                            BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(
                    height: 20,
                  ),

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,

                    children: [

                      ...photos.map(
                        (e) {

                          return Stack(
                            children: [

                              ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(
                                  18,
                                ),

                                child:
                                    buildImage(
                                  e.toString(),

                                  width:
                                      90,

                                  height:
                                      90,
                                ),
                              ),

                              Positioned(
                                right: 0,
                                top: 0,

                                child:
                                    GestureDetector(
                                  onTap: () {

                                    setSheetState(
                                      () {

                                        photos.remove(
                                          e,
                                        );
                                      },
                                    );
                                  },

                                  child:
                                      Container(
                                    padding:
                                        const EdgeInsets.all(
                                      4,
                                    ),

                                    decoration:
                                        const BoxDecoration(
                                      color:
                                          Colors.red,

                                      shape:
                                          BoxShape.circle,
                                    ),

                                    child:
                                        const Icon(
                                      Icons.close,

                                      size:
                                          14,

                                      color:
                                          Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                      GestureDetector(
                        onTap: () async {

                          final result =
                              await ImagePicker()
                                  .pickMultiImage(
                            imageQuality:
                                70,
                          );

                          if (result
                              .isEmpty) {
                            return;
                          }

                          setSheetState(
                            () {

                              photos.addAll(
                                result.map(
                                  (e) =>
                                      e.path,
                                ),
                              );
                            },
                          );
                        },

                        child: Container(
                          width: 90,
                          height: 90,

                          decoration:
                              BoxDecoration(
                            color:
                                const Color(
                              0xfff3f4f6,
                            ),

                            borderRadius:
                                BorderRadius.circular(
                              18,
                            ),
                          ),

                          child:
                              const Icon(
                            Icons.add,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 30,
                  ),

                  SizedBox(
                    width:
                        double.infinity,

                    child:
                        ElevatedButton(
                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(
                          0xff2563eb,
                        ),

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                            18,
                          ),
                        ),

                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),

                      onPressed:
                          () async {

                        try {

                          await FirebaseFirestore
                              .instance
                              .collection(
                                "stories",
                              )
                              .doc(
                                widget.storyId,
                              )
                              .update({

                            "title":
                                titleC.text
                                    .trim(),

                            "location":
                                locationC.text
                                    .trim(),

                            "content":
                                contentC.text
                                    .trim(),

                            "photos":
                                photos,

                            "coverImage":
                                photos.isNotEmpty
                                    ? photos.first
                                    : "assets/cover.png",
                          });

                          if (!mounted) {
                            return;
                          }

                          Navigator.pop(
                            context,
                          );

                          setState(() {

                            widget.story[
                                    "title"] =
                                titleC.text;

                            widget.story[
                                    "location"] =
                                locationC.text;

                            widget.story[
                                    "content"] =
                                contentC.text;

                            widget.story[
                                    "photos"] =
                                photos;

                            widget.story[
                                    "coverImage"] =
                                photos.isNotEmpty
                                    ? photos.first
                                    : "assets/cover.png";
                          });

                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n.storyUpdated,
                              ),
                            ),
                          );

                        } catch (e) {

                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(
                            SnackBar(
                              content: Text(
                                l10n.errorUpdate(
                                e.toString(),
                                ),
                              ),
                            ),
                          );
                        }
                      },

                      child:
                          Text(
                        l10n.save,
                      ),
                    ),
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

  // =========================
  // DELETE STORY
  // =========================
  Future<void> deleteStory() async {

    final l10n =
        AppLocalizations.of(context)!;

    final confirm =
        await showDialog<bool>(
      context: context,

      builder: (_) {

        return AlertDialog(
          title: Text(
            l10n.deleteStory,
          ),

          content: Text(
            l10n.stillDeleteStory,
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

            TextButton(
              onPressed: () {

                Navigator.pop(
                  context,
                  true,
                );
              },

              child: Text(
                l10n.yes,

                style:
                    const TextStyle(
                  color:
                      Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    try {

      final firestore =
          FirebaseFirestore
              .instance;

      await firestore
          .collection("stories")
          .doc(widget.storyId)
          .delete();

      if (!mounted) {
        return;
      }

      Navigator.pop(
        context,
        true,
      );

    } catch (e) {

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) {

    final story =
        widget.story;

    final title =
        story["title"] ?? "";

    final content =
        story["content"] ?? "";

    final location =
        story["location"] ?? "";

    final lat =
        story["latitude"];

    final lng =
        story["longitude"];

    final List photos =
        story["photos"] ?? [];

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

    String date = "-";

    if (story["createdAt"] !=
        null) {

      final createdAt =
          (story["createdAt"]
                  as Timestamp)
              .toDate();

      date = DateFormat(
        "dd MMM yyyy",
      ).format(
        createdAt,
      );
    }

    return Scaffold(
      backgroundColor:
          const Color(
        0xfff5f5f2,
      ),

      body: Stack(
        children: [

          // CONTENT
          SingleChildScrollView(
            child: Column(
              children: [

                // HEADER IMAGE
                SizedBox(
                  width:
                      double.infinity,

                  height: 340,

                  child: buildImage(
                    cover,
                  ),
                ),

                // BODY
                Transform.translate(
                  offset:
                      const Offset(
                    0,
                    -35,
                  ),

                  child: Container(
                    width:
                        double.infinity,

                    padding:
                        const EdgeInsets.only(
                      left: 24,
                      right: 24,
                      top: 32,
                      bottom: 40,
                    ),

                    decoration:
                        const BoxDecoration(
                      color:
                          Color(
                        0xfff8f6f2,
                      ),

                      borderRadius:
                          BorderRadius.only(
                        topLeft:
                            Radius.circular(
                          36,
                        ),

                        topRight:
                            Radius.circular(
                          36,
                        ),
                      ),
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,

                      children: [

                        // TITLE
                        Text(
                          title,

                          style:
                              const TextStyle(
                            fontSize:
                                36,

                            fontWeight:
                                FontWeight.w800,

                            color:
                                Color(
                              0xff172554,
                            ),

                            height:
                                1.2,
                          ),
                        ),

                        const SizedBox(
                          height: 18,
                        ),

                        // DATE
                        Row(
                          children: [

                            const Icon(
                              Icons.calendar_month,

                              color:
                                  Colors.grey,

                              size:
                                  20,
                            ),

                            const SizedBox(
                              width: 8,
                            ),

                            Text(
                              date,

                              style:
                                  const TextStyle(
                                fontSize:
                                    16,

                                fontWeight:
                                    FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(
                          height: 30,
                        ),

                        // MAP
                        if (lat != null &&
                            lng != null)

                          Container(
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
                                      12,

                                  offset:
                                      const Offset(
                                    0,
                                    4,
                                  ),
                                ),
                              ],
                            ),

                            child: Column(
                              children: [

                                ClipRRect(
                                  borderRadius:
                                      const BorderRadius.only(
                                    topLeft:
                                        Radius.circular(
                                      24,
                                    ),

                                    topRight:
                                        Radius.circular(
                                      24,
                                    ),
                                  ),

                                  child:
                                      SizedBox(
                                    height:
                                        220,

                                    width:
                                        double.infinity,

                                    child:
                                        FlutterMap(
                                      options:
                                          MapOptions(
                                        initialCenter:
                                            LatLng(
                                          lat.toDouble(),
                                          lng.toDouble(),
                                        ),

                                        initialZoom:
                                            13,
                                      ),

                                      children: [

                                        TileLayer(
                                          urlTemplate:
                                              "https://tile.openstreetmap.org/{z}/{x}/{y}.png",

                                          userAgentPackageName:
                                              "com.jejakcerita.app",
                                        ),

                                        MarkerLayer(
                                          markers: [

                                            Marker(
                                              point:
                                                  LatLng(
                                                lat.toDouble(),
                                                lng.toDouble(),
                                              ),

                                              width:
                                                  50,

                                              height:
                                                  50,

                                              child:
                                                  const Icon(
                                                Icons.location_on,

                                                size:
                                                    45,

                                                color:
                                                    Colors.red,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                Padding(
                                  padding:
                                      const EdgeInsets.all(
                                    16,
                                  ),

                                  child: Row(
                                    children: [

                                      const Icon(
                                        Icons.location_on,

                                        color:
                                            Colors.blue,
                                      ),

                                      const SizedBox(
                                        width:
                                            8,
                                      ),

                                      Expanded(
                                        child:
                                            Text(
                                          location,

                                          style:
                                              const TextStyle(
                                            fontSize:
                                                15,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                        const SizedBox(
                          height: 30,
                        ),

                        // PHOTOS
                        if (photos.isNotEmpty)

                          SizedBox(
                            height: 120,

                            child:
                                ListView.builder(
                              scrollDirection:
                                  Axis.horizontal,

                              itemCount:
                                  photos.length,

                              itemBuilder:
                                  (
                                context,
                                index,
                              ) {

                                final photo =
                                    photos[index]
                                        .toString();

                                return GestureDetector(
                                  onTap: () {

                                    openImage(
                                      photo,
                                    );
                                  },

                                  child:
                                      Container(
                                    width:
                                        120,

                                    margin:
                                        const EdgeInsets.only(
                                      right:
                                          12,
                                    ),

                                    child:
                                        ClipRRect(
                                      borderRadius:
                                          BorderRadius.circular(
                                        20,
                                      ),

                                      child:
                                          buildImage(
                                        photo,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                        if (photos.isNotEmpty)

                          const SizedBox(
                            height: 30,
                          ),

                        // CONTENT
                        Container(
                          width:
                              double.infinity,

                          padding:
                              const EdgeInsets.all(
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
                          ),

                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,

                            children: [

                              Text(
                                title,

                                style:
                                    const TextStyle(
                                  fontSize:
                                      26,

                                  fontWeight:
                                      FontWeight.bold,

                                  color:
                                      Color(
                                    0xff172554,
                                  ),
                                ),
                              ),

                              const SizedBox(
                                height: 18,
                              ),

                              Text(
                                content,

                                style:
                                    const TextStyle(
                                  fontSize:
                                      17,

                                  height:
                                      2,

                                  color:
                                      Color(
                                    0xff374151,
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

          // TOP BUTTONS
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
                      width: 54,
                      height: 54,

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
                            color: Colors.black
                                .withOpacity(
                              0.08,
                            ),

                            blurRadius:
                                10,
                          ),
                        ],
                      ),

                      child:
                          const Icon(
                        Icons.arrow_back_ios_new,
                      ),
                    ),
                  ),

                  Row(
                    children: [

                      // EDIT
                      GestureDetector(
                        onTap:
                            editStory,

                        child: Container(
                          width: 54,
                          height: 54,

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
                                color: Colors.black
                                    .withOpacity(
                                  0.08,
                                ),

                                blurRadius:
                                    10,
                              ),
                            ],
                          ),

                          child:
                              const Icon(
                            Icons.edit,
                          ),
                        ),
                      ),

                      const SizedBox(
                        width: 12,
                      ),

                      // DELETE
                      GestureDetector(
                        onTap:
                            deleteStory,

                        child: Container(
                          width: 54,
                          height: 54,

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
                                color: Colors.black
                                    .withOpacity(
                                  0.08,
                                ),

                                blurRadius:
                                    10,
                              ),
                            ],
                          ),

                          child:
                              const Icon(
                            Icons.delete,

                            color:
                                Colors.red,
                          ),
                        ),
                      ),
                    ],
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