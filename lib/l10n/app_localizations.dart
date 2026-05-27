import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('id'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Jejak Cerita'**
  String get appName;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @story.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get story;

  /// No description provided for @stories.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get stories;

  /// No description provided for @album.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get album;

  /// No description provided for @albums.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get albums;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @google.
  ///
  /// In en, this message translates to:
  /// **'Google'**
  String get google;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBack;

  /// No description provided for @loginContinue.
  ///
  /// In en, this message translates to:
  /// **'Log in to continue.'**
  String get loginContinue;

  /// No description provided for @orSignInWith.
  ///
  /// In en, this message translates to:
  /// **'Or sign in with'**
  String get orSignInWith;

  /// No description provided for @orSignUpWith.
  ///
  /// In en, this message translates to:
  /// **'Or sign up with'**
  String get orSignUpWith;

  /// No description provided for @halo.
  ///
  /// In en, this message translates to:
  /// **'Hello!'**
  String get halo;

  /// No description provided for @haloName.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}!'**
  String haloName(Object name);

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchAlbum.
  ///
  /// In en, this message translates to:
  /// **'Search album...'**
  String get searchAlbum;

  /// No description provided for @searchStory.
  ///
  /// In en, this message translates to:
  /// **'Search story...'**
  String get searchStory;

  /// No description provided for @searchLocation.
  ///
  /// In en, this message translates to:
  /// **'Search location...'**
  String get searchLocation;

  /// No description provided for @searchAll.
  ///
  /// In en, this message translates to:
  /// **'Search albums, stories, or locations...'**
  String get searchAll;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @pickLocation.
  ///
  /// In en, this message translates to:
  /// **'Pick Location'**
  String get pickLocation;

  /// No description provided for @chooseLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose location'**
  String get chooseLocation;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saveStory.
  ///
  /// In en, this message translates to:
  /// **'Save Story'**
  String get saveStory;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addStory.
  ///
  /// In en, this message translates to:
  /// **'Add Story'**
  String get addStory;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Photo'**
  String get addPhoto;

  /// No description provided for @createStory.
  ///
  /// In en, this message translates to:
  /// **'Create Story'**
  String get createStory;

  /// No description provided for @createAlbum.
  ///
  /// In en, this message translates to:
  /// **'Create Album'**
  String get createAlbum;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @editStory.
  ///
  /// In en, this message translates to:
  /// **'Edit Story'**
  String get editStory;

  /// No description provided for @editAlbum.
  ///
  /// In en, this message translates to:
  /// **'Edit Album'**
  String get editAlbum;

  /// No description provided for @editPhoto.
  ///
  /// In en, this message translates to:
  /// **'Edit Photo'**
  String get editPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change Photo'**
  String get changePhoto;

  /// No description provided for @changeName.
  ///
  /// In en, this message translates to:
  /// **'Change Name'**
  String get changeName;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteStory.
  ///
  /// In en, this message translates to:
  /// **'Delete Story'**
  String get deleteStory;

  /// No description provided for @deleteAlbum.
  ///
  /// In en, this message translates to:
  /// **'Delete Album'**
  String get deleteAlbum;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// No description provided for @lastWarning.
  ///
  /// In en, this message translates to:
  /// **'Final Warning'**
  String get lastWarning;

  /// No description provided for @deleteAlbumQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete album?'**
  String get deleteAlbumQuestion;

  /// No description provided for @deleteAlbumConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this album?'**
  String get deleteAlbumConfirm;

  /// No description provided for @deleteStoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this story?'**
  String get deleteStoryConfirm;

  /// No description provided for @deleteStoryWarning.
  ///
  /// In en, this message translates to:
  /// **'Deleted stories will be permanently removed, are you sure you want to continue?'**
  String get deleteStoryWarning;

  /// No description provided for @stillDeleteStory.
  ///
  /// In en, this message translates to:
  /// **'Still want to delete this story?'**
  String get stillDeleteStory;

  /// No description provided for @storySaved.
  ///
  /// In en, this message translates to:
  /// **'Story saved successfully'**
  String get storySaved;

  /// No description provided for @storyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Story updated successfully'**
  String get storyUpdated;

  /// No description provided for @storyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Story deleted successfully'**
  String get storyDeleted;

  /// No description provided for @albumCreated.
  ///
  /// In en, this message translates to:
  /// **'Album created successfully'**
  String get albumCreated;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated successfully'**
  String get profilePhotoUpdated;

  /// No description provided for @nameUpdated.
  ///
  /// In en, this message translates to:
  /// **'Name updated successfully'**
  String get nameUpdated;

  /// No description provided for @loginGoogleSuccess.
  ///
  /// In en, this message translates to:
  /// **'Google login successful'**
  String get loginGoogleSuccess;

  /// No description provided for @registerSuccess.
  ///
  /// In en, this message translates to:
  /// **'Registration successful'**
  String get registerSuccess;

  /// No description provided for @emptyAlbum.
  ///
  /// In en, this message translates to:
  /// **'No albums yet'**
  String get emptyAlbum;

  /// No description provided for @emptyStory.
  ///
  /// In en, this message translates to:
  /// **'No stories yet'**
  String get emptyStory;

  /// No description provided for @emptyStoryAlbum.
  ///
  /// In en, this message translates to:
  /// **'No stories in this album yet'**
  String get emptyStoryAlbum;

  /// No description provided for @emptyLocation.
  ///
  /// In en, this message translates to:
  /// **'No location yet'**
  String get emptyLocation;

  /// No description provided for @latestStory.
  ///
  /// In en, this message translates to:
  /// **'Latest Stories'**
  String get latestStory;

  /// No description provided for @storyCount.
  ///
  /// In en, this message translates to:
  /// **'{count} stories'**
  String storyCount(Object count);

  /// No description provided for @albumName.
  ///
  /// In en, this message translates to:
  /// **'Album name'**
  String get albumName;

  /// No description provided for @enterAlbumTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter album title'**
  String get enterAlbumTitle;

  /// No description provided for @enterNewName.
  ///
  /// In en, this message translates to:
  /// **'Enter new name'**
  String get enterNewName;

  /// No description provided for @emptyField.
  ///
  /// In en, this message translates to:
  /// **'All fields are required'**
  String get emptyField;

  /// No description provided for @titleRequired.
  ///
  /// In en, this message translates to:
  /// **'Album title is required'**
  String get titleRequired;

  /// No description provided for @titleContentRequired.
  ///
  /// In en, this message translates to:
  /// **'Title and content are required'**
  String get titleContentRequired;

  /// No description provided for @passwordNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordNotMatch;

  /// No description provided for @albumNotFound.
  ///
  /// In en, this message translates to:
  /// **'Album with that name was not found'**
  String get albumNotFound;

  /// No description provided for @allStoryAdded.
  ///
  /// In en, this message translates to:
  /// **'All stories have already been added to the album'**
  String get allStoryAdded;

  /// No description provided for @withoutAlbum.
  ///
  /// In en, this message translates to:
  /// **'Leave empty if without album'**
  String get withoutAlbum;

  /// No description provided for @copyIdSuccess.
  ///
  /// In en, this message translates to:
  /// **'ID copied successfully'**
  String get copyIdSuccess;

  /// No description provided for @changeNameLimit.
  ///
  /// In en, this message translates to:
  /// **'Name can only be changed every 14 days'**
  String get changeNameLimit;

  /// No description provided for @joinJejakCerita.
  ///
  /// In en, this message translates to:
  /// **'Join Jejak Cerita!'**
  String get joinJejakCerita;

  /// No description provided for @errorTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Failed to take photo: {error}'**
  String errorTakePhoto(Object error);

  /// No description provided for @errorChangeName.
  ///
  /// In en, this message translates to:
  /// **'Failed to change name: {error}'**
  String errorChangeName(Object error);

  /// No description provided for @errorSaveStory.
  ///
  /// In en, this message translates to:
  /// **'Failed to save story: {error}'**
  String errorSaveStory(Object error);

  /// No description provided for @errorUpdate.
  ///
  /// In en, this message translates to:
  /// **'Failed to update: {error}'**
  String errorUpdate(Object error);

  /// No description provided for @errorUploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload photo: {error}'**
  String errorUploadPhoto(Object error);

  /// No description provided for @googleLoginError.
  ///
  /// In en, this message translates to:
  /// **'Google login failed: {error}'**
  String googleLoginError(Object error);

  /// No description provided for @generalError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String generalError(Object error);

  /// No description provided for @id.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get id;

  /// No description provided for @locationPermissionsDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied'**
  String get locationPermissionsDenied;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
