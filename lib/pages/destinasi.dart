import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:jejak_cerita/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DestinasiPage extends StatefulWidget {
  const DestinasiPage({
    super.key,
  });

  @override
  State<DestinasiPage> createState() =>
      _DestinasiPageState();
}

class _DestinasiPageState
    extends State<DestinasiPage> {

  String searchQuery = "";

  // FAVORITE
  final Set<String> favorites =
      {};

  // =========================
  // INIT
  // =========================
  @override
  void initState() {

    super.initState();

    loadFavorites();
  }

  // =========================
  // LOAD FAVORITES
  // =========================
  Future<void> loadFavorites() async {

    final prefs =
        await SharedPreferences
            .getInstance();

    final saved =
        prefs.getStringList(
              "favorite_locations",
            ) ??
            [];

    setState(() {

      favorites.addAll(
        saved,
      );
    });
  }

  // =========================
  // SAVE FAVORITES
  // =========================
  Future<void> saveFavorites() async {

    final prefs =
        await SharedPreferences
            .getInstance();

    await prefs.setStringList(
      "favorite_locations",

      favorites.toList(),
    );
  }

  // =========================
  // GET DESTINATIONS
  // =========================
  Stream<QuerySnapshot>
      getDestinations() {

    return FirebaseFirestore
        .instance
        .collection("stories")
        .snapshots();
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
                  height: 18,
                ),

                // =========================
                // SEARCH BAR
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

                  height: 55,

                  decoration:
                      BoxDecoration(
                    color: Colors.white
                        .withOpacity(
                      0.92,
                    ),

                    borderRadius:
                        BorderRadius.circular(
                      16,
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
                                l10n
                                    .searchLocation,

                            border:
                                InputBorder.none,

                            hintStyle:
                                const TextStyle(
                              color:
                                  Colors.grey,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(
                  height: 20,
                ),

                // =========================
                // CONTENT
                // =========================
                Expanded(
                  child:
                      StreamBuilder<
                          QuerySnapshot>(

                    stream:
                        getDestinations(),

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

                      // =========================
                      // UNIQUE LOCATION
                      // =========================
                      final Map<
                          String,
                          Map<String,
                              dynamic>> uniqueLocations = {};

                      for (var doc
                          in snapshot
                              .data!
                              .docs) {

                        final data =
                            doc.data()
                                as Map<
                                    String,
                                    dynamic>;

                        final location =
                            (data["location"] ??
                                    "")
                                .toString()
                                .trim();

                        if (location
                            .isEmpty) {

                          continue;
                        }

                        // SEARCH FILTER
                        if (!location
                            .toLowerCase()
                            .contains(
                              searchQuery
                                  .toLowerCase(),
                            )) {

                          continue;
                        }

                        // UNIQUE
                        if (!uniqueLocations
                            .containsKey(
                              location,
                            )) {

                          uniqueLocations[
                              location] = {

                            "location":
                                location,

                            "lat":
                                data["lat"],

                            "lng":
                                data["lng"],
                          };
                        }
                      }

                      final locations =
                          uniqueLocations
                              .values
                              .toList();

                      // =========================
                      // SORT
                      // FAVORITE TOP
                      // A-Z
                      // =========================
                      locations.sort(
                        (a, b) {

                          final aFav =
                              favorites
                                  .contains(
                            a["location"],
                          );

                          final bFav =
                              favorites
                                  .contains(
                            b["location"],
                          );

                          // FAVORITE TO TOP
                          if (aFav &&
                              !bFav) {

                            return -1;
                          }

                          if (!aFav &&
                              bFav) {

                            return 1;
                          }

                          // A-Z
                          return a["location"]
                              .toString()
                              .toLowerCase()
                              .compareTo(
                                b["location"]
                                    .toString()
                                    .toLowerCase(),
                              );
                        },
                      );

                      // FAVORITES
                      final favoriteList =
                          locations.where(
                        (e) {

                          return favorites
                              .contains(
                            e["location"],
                          );
                        },
                      ).toList();

                      // NORMAL
                      final normalList =
                          locations.where(
                        (e) {

                          return !favorites
                              .contains(
                            e["location"],
                          );
                        },
                      ).toList();

                      // EMPTY
                      if (locations
                          .isEmpty) {

                        return Center(
                          child: Text(
                            l10n
                                .emptyLocation,

                            style:
                                const TextStyle(
                              fontSize:
                                  16,

                              color:
                                  Colors.black54,
                            ),
                          ),
                        );
                      }

                      return SingleChildScrollView(
                        padding:
                            const EdgeInsets.only(
                          left: 20,
                          right: 20,
                          bottom: 90,
                        ),

                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            // =========================
                            // FAVORITE SECTION
                            // =========================
                            AnimatedSwitcher(

                              duration:
                                  const Duration(
                                milliseconds:
                                    300,
                              ),

                              child:
                                  favoriteList
                                          .isEmpty

                                      ? const SizedBox()

                                      : Column(

                                          key:
                                              ValueKey(
                                            favoriteList
                                                .length,
                                          ),

                                          crossAxisAlignment:
                                              CrossAxisAlignment
                                                  .start,

                                          children: [

                                            Text(
                                              l10n.favorite,

                                              style:
                                                  const TextStyle(
                                                fontSize:
                                                    22,

                                                fontWeight:
                                                    FontWeight.w700,

                                                color:
                                                    Color(
                                                  0xff2c2c54,
                                                ),
                                              ),
                                            ),

                                            const SizedBox(
                                              height:
                                                  16,
                                            ),

                                            // FAVORITE LIST
                                            ListView.builder(

                                              shrinkWrap:
                                                  true,

                                              physics:
                                                  const NeverScrollableScrollPhysics(),

                                              itemCount:
                                                  favoriteList
                                                      .length,

                                              itemBuilder:
                                                  (
                                                context,
                                                i,
                                              ) {

                                                return buildCard(
                                                  favoriteList[
                                                      i],
                                                );
                                              },
                                            ),

                                            const SizedBox(
                                              height:
                                                  20,
                                            ),

                                            Container(
                                              width:
                                                  double.infinity,

                                              height:
                                                  1.2,

                                              color:
                                                  Colors.black12,
                                            ),

                                            const SizedBox(
                                              height:
                                                  24,
                                            ),
                                          ],
                                        ),
                            ),

                            // =========================
                            // ALL DESTINATION
                            // =========================
                            ListView.builder(

                              shrinkWrap:
                                  true,

                              physics:
                                  const NeverScrollableScrollPhysics(),

                              itemCount:
                                  normalList
                                      .length,

                              itemBuilder:
                                  (
                                context,
                                i,
                              ) {

                                return buildCard(
                                  normalList[
                                      i],
                                );
                              },
                            ),
                          ],
                        ),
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

  // =========================
  // LIST TILE
  // =========================
  Widget buildCard(
    Map<String, dynamic> data,
  ) {

    final location =
        data["location"];

    final isFavorite =
        favorites.contains(
      location,
    );

    return Container(

      margin:
          const EdgeInsets.only(
        bottom: 12,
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
            color: Colors.black
                .withOpacity(
              0.05,
            ),

            blurRadius: 8,

            offset:
                const Offset(
              0,
              3,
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
            18,
          ),

          onTap: () {

            // OPEN MAP PAGE
          },

          child: Padding(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),

            child: Row(
              children: [

                // LOCATION ICON
                Container(
                  width: 42,
                  height: 42,

                  decoration:
                      BoxDecoration(
                    color:
                        const Color(
                      0xff2D63C8,
                    ).withOpacity(
                      0.1,
                    ),

                    shape:
                        BoxShape.circle,
                  ),

                  child:
                      const Icon(
                    Icons
                        .location_on_rounded,

                    color:
                        Color(
                      0xff2D63C8,
                    ),

                    size: 22,
                  ),
                ),

                const SizedBox(
                  width: 14,
                ),

                // LOCATION NAME
                Expanded(
                  child: Text(
                    location,

                    maxLines: 1,

                    overflow:
                        TextOverflow
                            .ellipsis,

                    style:
                        const TextStyle(
                      fontSize: 16,

                      fontWeight:
                          FontWeight
                              .w700,

                      color:
                          Color(
                        0xff2c2c54,
                      ),
                    ),
                  ),
                ),

                // FAVORITE
                GestureDetector(
                  onTap:
                      () async {

                    setState(() {

                      if (isFavorite) {

                        favorites
                            .remove(
                          location,
                        );

                      } else {

                        favorites
                            .add(
                          location,
                        );
                      }
                    });

                    await saveFavorites();
                  },

                  child:
                      AnimatedSwitcher(

                    duration:
                        const Duration(
                      milliseconds:
                          250,
                    ),

                    child: Icon(
                      isFavorite

                          ? Icons.favorite

                          : Icons
                              .favorite_border,

                      key: ValueKey(
                        isFavorite,
                      ),

                      color:
                          Colors.red,

                      size: 24,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}