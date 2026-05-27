import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:jejak_cerita/l10n/app_localizations.dart';
import 'package:latlong2/latlong.dart';
import 'package:path_provider/path_provider.dart';

const geoapifyApiKey =
    "933d1c6e4ec74b94a41b545b2f91ee45";

const unsplashAccessKey =
    "YOUR_UNSPLASH_ACCESS_KEY";

class CreateStoryPage extends StatefulWidget {

  const CreateStoryPage({
    super.key,
  });

  @override
  State<CreateStoryPage> createState() =>
      _CreateStoryPagePageState();
}

class _CreateStoryPagePageState
    extends State<CreateStoryPage> {

  // =========================
  // CONTROLLERS
  // =========================
  final titleC =
      TextEditingController();

  final contentC =
      TextEditingController();

  final locationC =
      TextEditingController();

  final albumC =
      TextEditingController();

  // =========================
  // STATES
  // =========================
  bool isLoading = false;

  Timer? debounce;

  // =========================
  // MAP
  // =========================
  final MapController mapController =
      MapController();

  LatLng? pickedLocation;

  double? currentLat;

  double? currentLng;

  // =========================
  // PHOTO
  // =========================
  List<XFile> photos = [];

  // =========================
  // ALBUM
  // =========================
  String? selectedAlbumId;

  List<QueryDocumentSnapshot>
      albumSuggestions = [];

  // =========================
  // LOCATION PERMISSION
  // =========================
  Future<bool>
      detectUserLocation() async {

    try {

      bool serviceEnabled =
          await Geolocator
              .isLocationServiceEnabled();

      if (!serviceEnabled) {

        await Geolocator
            .openLocationSettings();

        return false;
      }

      LocationPermission permission =
          await Geolocator
              .checkPermission();

      if (permission ==
          LocationPermission.denied) {

        permission =
            await Geolocator
                .requestPermission();
      }

      if (permission ==
          LocationPermission.denied) {

        return false;
      }

      if (permission ==
          LocationPermission
              .deniedForever) {

        await Geolocator
            .openAppSettings();

        return false;
      }

      final position =
          await Geolocator
              .getCurrentPosition(

        desiredAccuracy:
            LocationAccuracy.high,

        timeLimit:
            const Duration(
          seconds: 10,
        ),
      );

      currentLat =
          position.latitude;

      currentLng =
          position.longitude;

      return true;

    } catch (e) {

      debugPrint(
        "Location Error: $e",
      );

      return false;
    }
  }

  // =========================
  // REVERSE GEOCODE
  // ONLY FOR CURRENT LOCATION
  // =========================
  Future<String> reverseGeocode(
    double lat,
    double lng,
  ) async {

    try {

      final reverseUrl =
          "https://api.geoapify.com/v1/geocode/reverse"
          "?lat=$lat"
          "&lon=$lng"
          "&format=json"
          "&apiKey=$geoapifyApiKey";

      final reverseResponse =
          await http.get(
        Uri.parse(reverseUrl),
      );

      String district = "";

      String city = "";

      if (reverseResponse.statusCode ==
          200) {

        final data =
            jsonDecode(
          reverseResponse.body,
        );

        if (data["results"] != null &&
            data["results"]
                .isNotEmpty) {

          final result =
              data["results"][0];

          district =
              result["suburb"] ??
                  result["district"] ??
                  "";

          city =
              result["city"] ??
                  result["county"] ??
                  "";
        }
      }

      final fallback = [

        if (district.isNotEmpty)
          district,

        if (city.isNotEmpty)
          city,

      ].join(", ");

      if (fallback.trim().isEmpty) {

        return "Unknown Location";
      }

      return fallback;

    } catch (e) {

      debugPrint(
        "Reverse Error: $e",
      );

      return "Unknown Location";
    }
  }

  // =========================
  // DESTINATION IMAGE
  // =========================
  Future<String> getDestinationImage(
    double lat,
    double lng,
  ) async {

    try {

      final placesUrl =
          "https://api.geoapify.com/v2/places"
          "?categories="
          "tourism,"
          "entertainment,"
          "religion,"
          "commercial.shopping_mall,"
          "natural,"
          "accommodation.hotel"
          "&filter=circle:$lng,$lat,1000"
          "&bias=proximity:$lng,$lat"
          "&limit=1"
          "&apiKey=$geoapifyApiKey";

      final placesResponse =
          await http.get(
        Uri.parse(placesUrl),
      );

      String query = "";

      if (placesResponse.statusCode ==
          200) {

        final placesData =
            jsonDecode(
          placesResponse.body,
        );

        final features =
            placesData["features"];

        if (features != null &&
            features.isNotEmpty) {

          final props =
              features[0]
                  ["properties"];

          final name =
              props["name"] ??
                  "";

          final city =
              props["city"] ??
                  props["county"] ??
                  "";

          query = [
            name,
            city,
          ]
              .where(
                (e) =>
                    e.toString()
                        .trim()
                        .isNotEmpty,
              )
              .join(" ");
        }
      }

      if (query.trim().isEmpty) {

        query =
            locationC.text.trim();
      }

      final unsplashUrl =
          "https://api.unsplash.com/search/photos"
          "?query=$query"
          "&orientation=landscape"
          "&per_page=1"
          "&client_id=$unsplashAccessKey";

      final unsplashResponse =
          await http.get(
        Uri.parse(unsplashUrl),
      );

      if (unsplashResponse.statusCode ==
          200) {

        final unsplashData =
            jsonDecode(
          unsplashResponse.body,
        );

        final results =
            unsplashData["results"];

        if (results != null &&
            results.isNotEmpty) {

          return results[0]["urls"]
                  ["regular"] ??
              "";
        }
      }

      return "";

    } catch (e) {

      debugPrint(
        "Destination Image Error: $e",
      );

      return "";
    }
  }

  // =========================
  // CURRENT LOCATION
  // =========================
  Future<void>
      useCurrentLocation() async {

    final l10n =
        AppLocalizations.of(context)!;

    try {

      final success =
          await detectUserLocation();

      if (!success) {

        if (!mounted) return;

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(

          SnackBar(
            content: Text(
              l10n
                  .locationPermissionsDenied,
            ),
          ),
        );

        return;
      }

      if (currentLat == null ||
          currentLng == null) {

        return;
      }

      pickedLocation =
          LatLng(
        currentLat!,
        currentLng!,
      );

      final locationName =
          await reverseGeocode(
        currentLat!,
        currentLng!,
      );

      locationC.text =
          locationName;

      setState(() {});

    } catch (e) {

      debugPrint(
        "Current Location Error: $e",
      );
    }
  }

  // =========================
  // PICK PHOTOS
  // =========================
  Future<void> pickPhotos() async {

    try {

      final result =
          await ImagePicker()
              .pickMultiImage(
        imageQuality: 70,
      );

      if (result.isEmpty) {
        return;
      }

      final appDir =
          await getApplicationDocumentsDirectory();

      List<XFile> savedPhotos =
          [];

      for (var photo
          in result.take(7)) {

        final file =
            File(photo.path);

        final fileName =
            "${DateTime.now().millisecondsSinceEpoch}_${photo.name}";

        final newPath =
            "${appDir.path}/$fileName";

        final savedImage =
            await file.copy(
          newPath,
        );

        savedPhotos.add(
          XFile(savedImage.path),
        );
      }

      setState(() {

        photos = savedPhotos;
      });

    } catch (e) {

      debugPrint(
        "Photo Error: $e",
      );
    }
  }

  // =========================
  // SEARCH LOCATION
  // =========================
  Future<List<Map<String, dynamic>>>
      searchLocation(
    String query,
  ) async {

    if (query.trim().isEmpty) {
      return [];
    }

    try {

      String bias = "";

      if (currentLat != null &&
          currentLng != null) {

        bias =
            "&bias=proximity:"
            "$currentLng,"
            "$currentLat";
      }

      final url =
          "https://api.geoapify.com/v1/geocode/autocomplete"
          "?text=$query"
          "$bias"
          "&limit=10"
          "&apiKey=$geoapifyApiKey";

      final response =
          await http.get(
        Uri.parse(url),
      );

      if (response.statusCode !=
          200) {

        return [];
      }

      final data =
          jsonDecode(
        response.body,
      );

      final features =
          data["features"] ?? [];

      List<Map<String, dynamic>>
          results = [];

      for (var item
          in features) {

        try {

          final props =
              item["properties"] ??
                  {};

          results.add({

            "name":
                props["name"] ??
                    "Unknown Place",

            "fullAddress":
                props["formatted"] ??
                    "",

            "lat":
                props["lat"],

            "lng":
                props["lon"],

            "display":
                props["formatted"] ??
                    "",
          });

        } catch (_) {}
      }

      return results;

    } catch (e) {

      debugPrint(
        "Search Error: $e",
      );

      return [];
    }
  }

  // =========================
  // SEARCH ALBUM
  // =========================
  Future<void> searchAlbum(
    String query,
  ) async {

    final uid =
        FirebaseAuth
            .instance
            .currentUser
            ?.uid;

    if (uid == null ||
        query.trim().isEmpty) {

      setState(() {

        albumSuggestions =
            [];
      });

      return;
    }

    final snapshot =
        await FirebaseFirestore
            .instance
            .collection(
              "albums",
            )
            .where(
              "userId",
              isEqualTo: uid,
            )
            .get();

    final filtered =
        snapshot.docs.where(
      (doc) {

        final title =
            (doc["title"] ?? "")
                .toString()
                .toLowerCase();

        return title.contains(
          query.toLowerCase(),
        );
      },
    ).toList();

    setState(() {

      albumSuggestions =
          filtered;
    });
  }

  // =========================
  // MAP PICKER
  // =========================
  Future<void>
      openMapPicker() async {

    final l10n =
        AppLocalizations.of(context)!;

    await detectUserLocation();

    LatLng tempLocation =
        pickedLocation ??

            (currentLat != null &&
                    currentLng !=
                        null

                ? LatLng(
                    currentLat!,
                    currentLng!,
                  )

                : const LatLng(
                    -2.5489,
                    118.0149,
                  ));

    final searchC =
        TextEditingController();

    List<Map<String, dynamic>>
        results = [];

    String?
        selectedSearchLocation;

    await showModalBottomSheet(
      context: context,

      isScrollControlled:
          true,

      backgroundColor:
          Colors.white,

      builder: (_) {

        return StatefulBuilder(
          builder:
              (
            context,
            setSheetState,
          ) {

            return SizedBox(
              height:
                  MediaQuery.of(context)
                          .size
                          .height *
                      .88,

              child: Column(
                children: [

                  // SEARCH
                  Padding(
                    padding:
                        const EdgeInsets.all(
                      16,
                    ),

                    child: TextField(
                      controller:
                          searchC,

                      decoration:
                          InputDecoration(
                        hintText:
                            l10n
                                .searchLocation,

                        prefixIcon:
                            const Icon(
                          Icons.search,
                        ),

                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            14,
                          ),
                        ),
                      ),

                      onChanged:
                          (value) {

                        debounce?.cancel();

                        debounce = Timer(
                          const Duration(
                            milliseconds:
                                500,
                          ),

                          () async {

                            final data =
                                await searchLocation(
                              value,
                            );

                            setSheetState(
                              () {

                                results =
                                    data;
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),

                  // SEARCH RESULT
                  if (results
                      .isNotEmpty)

                    Expanded(
                      child:
                          ListView.builder(
                        itemCount:
                            results
                                .length,

                        itemBuilder:
                            (
                          context,
                          index,
                        ) {

                          final item =
                              results[
                                  index];

                          return ListTile(

                            title: Text(
                              item["name"],
                            ),

                            subtitle: Text(
                              item[
                                  "fullAddress"],
                            ),

                            onTap:
                                () {

                              tempLocation =
                                  LatLng(
                                item["lat"],
                                item["lng"],
                              );

                              selectedSearchLocation =
                                  item["name"] ??
                                      item[
                                          "display"];

                              mapController
                                  .move(
                                tempLocation,
                                17,
                              );

                              searchC.text =
                                  item[
                                      "display"];

                              setSheetState(
                                () {

                                  results =
                                      [];
                                },
                              );
                            },
                          );
                        },
                      ),
                    )

                  else

                    Expanded(
                      child:
                          FlutterMap(
                        mapController:
                            mapController,

                        options:
                            MapOptions(

                          initialCenter:
                              tempLocation,

                          initialZoom:
                              currentLat !=
                                      null
                                  ? 17
                                  : 10,

                          minZoom:
                              3,

                          maxZoom:
                              19,

                          onTap:
                              (
                            tapPosition,
                            point,
                          ) {

                            selectedSearchLocation =
                                null;

                            setSheetState(
                              () {

                                tempLocation =
                                    point;
                              },
                            );
                          },
                        ),

                        children: [

                          TileLayer(
                            urlTemplate:
                                "https://tile.openstreetmap.org/{z}/{x}/{y}.png",

                            userAgentPackageName:
                                "com.example.jejak_cerita",
                          ),

                          // USER LOCATION
                          if (currentLat !=
                                  null &&
                              currentLng !=
                                  null)

                            MarkerLayer(
                              markers: [

                                Marker(
                                  point:
                                      LatLng(
                                    currentLat!,
                                    currentLng!,
                                  ),

                                  width:
                                      35,

                                  height:
                                      35,

                                  child:
                                      Container(

                                    decoration:
                                        BoxDecoration(
                                      color:
                                          Colors.blue,

                                      shape:
                                          BoxShape.circle,

                                      border:
                                          Border.all(
                                        color:
                                            Colors.white,

                                        width:
                                            4,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                          // PICKED LOCATION
                          MarkerLayer(
                            markers: [

                              Marker(
                                point:
                                    tempLocation,

                                width:
                                    50,

                                height:
                                    50,

                                child:
                                    const Icon(
                                  Icons.location_on,

                                  size:
                                      42,

                                  color:
                                      Colors.red,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                  // PICK BUTTON
                  Padding(
                    padding:
                        const EdgeInsets.all(
                      16,
                    ),

                    child:
                        ElevatedButton(

                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.blue,

                        minimumSize:
                            const Size(
                          double.infinity,
                          52,
                        ),
                      ),

                      onPressed:
                          () async {

                        setState(() {

                          pickedLocation =
                              tempLocation;
                        });

                        // =========================
                        // SEARCH RESULT
                        // =========================
                        if (selectedSearchLocation !=
                                null &&
                            selectedSearchLocation!
                                .trim()
                                .isNotEmpty) {

                          locationC.text =
                              selectedSearchLocation!;

                        } else {

                          // =========================
                          // CURRENT LOCATION
                          // =========================
                          final locationName =
                              await reverseGeocode(
                            tempLocation
                                .latitude,

                            tempLocation
                                .longitude,
                          );

                          locationC.text =
                              locationName;
                        }

                        if (!mounted) {
                          return;
                        }

                        Navigator.pop(
                          context,
                        );
                      },

                      child: Text(
                        l10n.pickLocation,

                        style:
                            const TextStyle(
                          color:
                              Colors.white,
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
  // SAVE STORY
  // =========================
  Future<void> saveStory() async {

    final l10n =
        AppLocalizations.of(context)!;

    if (titleC.text
            .trim()
            .isEmpty ||
        contentC.text
            .trim()
            .isEmpty) {

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(

        SnackBar(
          content: Text(
            l10n
                .titleContentRequired,
          ),
        ),
      );

      return;
    }

    try {

      setState(() {

        isLoading =
            true;
      });

      final uid =
          FirebaseAuth
              .instance
              .currentUser
              ?.uid;

      if (uid == null) {
        return;
      }

      // =========================
      // DESTINATION IMAGE
      // =========================
      String destinationImage = "";

      if (pickedLocation != null) {

        destinationImage =
            await getDestinationImage(
          pickedLocation!.latitude,
          pickedLocation!.longitude,
        );
      }

      // =========================
      // PHOTOS
      // =========================
      final photoPaths =
          photos
              .map(
                (e) =>
                    e.path,
              )
              .toList();

      // =========================
      // SAVE
      // =========================
      final storyRef =
          await FirebaseFirestore
              .instance
              .collection(
                "stories",
              )
              .add({

        "userId":
            uid,

        "title":
            titleC.text
                .trim(),

        "content":
            contentC.text
                .trim(),

        "location":
            locationC.text
                .trim(),

        "latitude":
            pickedLocation
                ?.latitude,

        "longitude":
            pickedLocation
                ?.longitude,

        "destinationImage":
            destinationImage,

        "photos":
            photoPaths,

        "coverImage":
            photoPaths
                    .isNotEmpty
                ? photoPaths.first
                : "assets/cover.png",

        "createdAt":
            Timestamp.now(),
      });

      // =========================
      // ADD TO ALBUM
      // =========================
      if (selectedAlbumId !=
          null) {

        await FirebaseFirestore
            .instance
            .collection(
              "albums",
            )
            .doc(
              selectedAlbumId,
            )
            .update({

          "storyIds":
              FieldValue.arrayUnion([
            storyRef.id,
          ]),
        });
      }

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(

        SnackBar(
          content: Text(
            l10n.storySaved,
          ),
        ),
      );

      Navigator.pop(
        context,
      );

    } catch (e) {

      debugPrint(
        "Save Error: $e",
      );

    } finally {

      if (mounted) {

        setState(() {

          isLoading =
              false;
        });
      }
    }
  }

  // =========================
  // BOX DECORATION
  // =========================
  BoxDecoration boxDecoration() {

    return BoxDecoration(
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
            0.04,
          ),

          blurRadius:
              10,
        ),
      ],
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
        0xfff5f7ff,
      ),

      appBar: AppBar(

        backgroundColor:
            const Color(
          0xfff5f7ff,
        ),

        elevation: 0,

        centerTitle:
            true,

        title: Text(
          l10n.createStory,

          style:
              const TextStyle(
            color:
                Colors.black,
          ),
        ),
      ),

      body: SingleChildScrollView(
        padding:
            const EdgeInsets.all(
          20,
        ),

        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            // TITLE
            Text(
              l10n.title,

              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.w700,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            Container(
              decoration:
                  boxDecoration(),

              child: TextField(
                controller:
                    titleC,

                decoration:
                    InputDecoration(
                  hintText:
                      l10n.title,

                  border:
                      InputBorder.none,

                  contentPadding:
                      const EdgeInsets.all(
                    16,
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 22,
            ),

            // STORY
            Text(
              l10n.story,

              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.w700,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            Container(
              decoration:
                  boxDecoration(),

              child: TextField(
                controller:
                    contentC,

                maxLines: 6,

                decoration:
                    InputDecoration(
                  hintText:
                      l10n.description,

                  border:
                      InputBorder.none,

                  contentPadding:
                      const EdgeInsets.all(
                    16,
                  ),
                ),
              ),
            ),

            const SizedBox(
              height: 22,
            ),

            // LOCATION
            Text(
              l10n.location,

              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.w700,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            Row(
              children: [

                Expanded(
                  child:
                      GestureDetector(
                    onTap:
                        openMapPicker,

                    child:
                        AbsorbPointer(
                      child:
                          Container(
                        decoration:
                            boxDecoration(),

                        child:
                            TextField(
                          controller:
                              locationC,

                          decoration:
                              InputDecoration(
                            hintText:
                                l10n
                                    .chooseLocation,

                            prefixIcon:
                                const Icon(
                              Icons.location_on,
                            ),

                            border:
                                InputBorder.none,

                            contentPadding:
                                const EdgeInsets.all(
                              16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(
                  width: 12,
                ),

                GestureDetector(
                  onTap:
                      useCurrentLocation,

                  child:
                      Container(
                    width: 56,
                    height: 56,

                    decoration:
                        BoxDecoration(
                      color:
                          Colors.blue,

                      borderRadius:
                          BorderRadius.circular(
                        18,
                      ),
                    ),

                    child:
                        const Icon(
                      Icons.my_location,

                      color:
                          Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(
              height: 22,
            ),

            // ALBUM
            Text(
              l10n.album,

              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.w700,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            Container(
              decoration:
                  boxDecoration(),

              child: TextField(
                controller:
                    albumC,

                decoration:
                    InputDecoration(
                  hintText:
                      l10n.searchAlbum,

                  prefixIcon:
                      const Icon(
                    Icons.photo_album,
                  ),

                  border:
                      InputBorder.none,

                  contentPadding:
                      const EdgeInsets.all(
                    16,
                  ),
                ),

                onChanged:
                    searchAlbum,
              ),
            ),

            if (albumSuggestions
                .isNotEmpty)

              Container(
                margin:
                    const EdgeInsets.only(
                  top: 12,
                ),

                decoration:
                    boxDecoration(),

                child:
                    ListView.builder(

                  shrinkWrap: true,

                  physics:
                      const NeverScrollableScrollPhysics(),

                  itemCount:
                      albumSuggestions
                          .length,

                  itemBuilder:
                      (
                    context,
                    index,
                  ) {

                    final album =
                        albumSuggestions[
                            index];

                    return ListTile(

                      title: Text(
                        album["title"],
                      ),

                      onTap:
                          () {

                        selectedAlbumId =
                            album.id;

                        albumC.text =
                            album["title"];

                        setState(() {

                          albumSuggestions =
                              [];
                        });
                      },
                    );
                  },
                ),
              ),

            const SizedBox(
              height: 22,
            ),

            // PHOTOS
            Text(
              l10n.addPhoto,

              style:
                  const TextStyle(
                fontWeight:
                    FontWeight.w700,
              ),
            ),

            const SizedBox(
              height: 10,
            ),

            GestureDetector(
              onTap:
                  pickPhotos,

              child:
                  Container(
                width:
                    double.infinity,

                padding:
                    const EdgeInsets.all(
                  18,
                ),

                decoration:
                    boxDecoration(),

                child: Column(
                  children: [

                    const Icon(
                      Icons
                          .add_photo_alternate,

                      size:
                          45,

                      color:
                          Colors.blue,
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    Text(
                      photos.isEmpty

                          ? l10n.addPhoto

                          : "${photos.length} photos selected",
                    ),
                  ],
                ),
              ),
            ),

            if (photos.isNotEmpty)

              Container(
                margin:
                    const EdgeInsets.only(
                  top: 14,
                ),

                height:
                    100,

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

                    return Container(
                      width:
                          100,

                      margin:
                          const EdgeInsets.only(
                        right: 12,
                      ),

                      child:
                          ClipRRect(
                        borderRadius:
                            BorderRadius.circular(
                          18,
                        ),

                        child:
                            Image.file(
                          File(
                            photos[index]
                                .path,
                          ),

                          fit:
                              BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(
              height: 35,
            ),

            // SAVE
            SizedBox(
              width:
                  double.infinity,

              height:
                  55,

              child:
                  ElevatedButton(

                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.blue,

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                      18,
                    ),
                  ),
                ),

                onPressed:
                    isLoading
                        ? null
                        : saveStory,

                child:
                    isLoading

                        ? const SizedBox(
                            width:
                                22,

                            height:
                                22,

                            child:
                                CircularProgressIndicator(
                              color:
                                  Colors.white,

                              strokeWidth:
                                  2,
                            ),
                          )

                        : Text(
                            l10n.saveStory,

                            style:
                                const TextStyle(
                              fontSize:
                                  16,

                              color:
                                  Colors.white,

                              fontWeight:
                                  FontWeight.w700,
                            ),
                          ),
              ),
            ),

            const SizedBox(
              height: 50,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {

    titleC.dispose();

    contentC.dispose();

    locationC.dispose();

    albumC.dispose();

    debounce?.cancel();

    super.dispose();
  }
}