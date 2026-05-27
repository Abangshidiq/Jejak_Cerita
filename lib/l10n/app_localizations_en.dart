// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Jejak Cerita';

  @override
  String get home => 'Home';

  @override
  String get story => 'Story';

  @override
  String get stories => 'Stories';

  @override
  String get album => 'Album';

  @override
  String get albums => 'Albums';

  @override
  String get profile => 'Profile';

  @override
  String get favorite => 'Favorite';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get login => 'Login';

  @override
  String get logout => 'Logout';

  @override
  String get register => 'Register';

  @override
  String get signUp => 'Sign Up';

  @override
  String get google => 'Google';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get alreadyHaveAccount => 'Already have an account?';

  @override
  String get dontHaveAccount => 'Don’t have an account?';

  @override
  String get welcomeBack => 'Welcome back!';

  @override
  String get loginContinue => 'Log in to continue.';

  @override
  String get orSignInWith => 'Or sign in with';

  @override
  String get orSignUpWith => 'Or sign up with';

  @override
  String get halo => 'Hello!';

  @override
  String haloName(Object name) {
    return 'Hello, $name!';
  }

  @override
  String get search => 'Search';

  @override
  String get searchAlbum => 'Search album...';

  @override
  String get searchStory => 'Search story...';

  @override
  String get searchLocation => 'Search location...';

  @override
  String get searchAll => 'Search albums, stories, or locations...';

  @override
  String get title => 'Title';

  @override
  String get description => 'Description';

  @override
  String get location => 'Location';

  @override
  String get pickLocation => 'Pick Location';

  @override
  String get chooseLocation => 'Choose location';

  @override
  String get save => 'Save';

  @override
  String get saveStory => 'Save Story';

  @override
  String get add => 'Add';

  @override
  String get addStory => 'Add Story';

  @override
  String get addPhoto => 'Add Photo';

  @override
  String get createStory => 'Create Story';

  @override
  String get createAlbum => 'Create Album';

  @override
  String get edit => 'Edit';

  @override
  String get editStory => 'Edit Story';

  @override
  String get editAlbum => 'Edit Album';

  @override
  String get editPhoto => 'Edit Photo';

  @override
  String get changePhoto => 'Change Photo';

  @override
  String get changeName => 'Change Name';

  @override
  String get delete => 'Delete';

  @override
  String get deleteStory => 'Delete Story';

  @override
  String get deleteAlbum => 'Delete Album';

  @override
  String get cancel => 'Cancel';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get warning => 'Warning';

  @override
  String get lastWarning => 'Final Warning';

  @override
  String get deleteAlbumQuestion => 'Delete album?';

  @override
  String get deleteAlbumConfirm =>
      'Are you sure you want to delete this album?';

  @override
  String get deleteStoryConfirm =>
      'Are you sure you want to delete this story?';

  @override
  String get deleteStoryWarning =>
      'Deleted stories will be permanently removed, are you sure you want to continue?';

  @override
  String get stillDeleteStory => 'Still want to delete this story?';

  @override
  String get storySaved => 'Story saved successfully';

  @override
  String get storyUpdated => 'Story updated successfully';

  @override
  String get storyDeleted => 'Story deleted successfully';

  @override
  String get albumCreated => 'Album created successfully';

  @override
  String get profilePhotoUpdated => 'Profile photo updated successfully';

  @override
  String get nameUpdated => 'Name updated successfully';

  @override
  String get loginGoogleSuccess => 'Google login successful';

  @override
  String get registerSuccess => 'Registration successful';

  @override
  String get emptyAlbum => 'No albums yet';

  @override
  String get emptyStory => 'No stories yet';

  @override
  String get emptyStoryAlbum => 'No stories in this album yet';

  @override
  String get emptyLocation => 'No location yet';

  @override
  String get latestStory => 'Latest Stories';

  @override
  String storyCount(Object count) {
    return '$count stories';
  }

  @override
  String get albumName => 'Album name';

  @override
  String get enterAlbumTitle => 'Enter album title';

  @override
  String get enterNewName => 'Enter new name';

  @override
  String get emptyField => 'All fields are required';

  @override
  String get titleRequired => 'Album title is required';

  @override
  String get titleContentRequired => 'Title and content are required';

  @override
  String get passwordNotMatch => 'Passwords do not match';

  @override
  String get albumNotFound => 'Album with that name was not found';

  @override
  String get allStoryAdded =>
      'All stories have already been added to the album';

  @override
  String get withoutAlbum => 'Leave empty if without album';

  @override
  String get copyIdSuccess => 'ID copied successfully';

  @override
  String get changeNameLimit => 'Name can only be changed every 14 days';

  @override
  String get joinJejakCerita => 'Join Jejak Cerita!';

  @override
  String errorTakePhoto(Object error) {
    return 'Failed to take photo: $error';
  }

  @override
  String errorChangeName(Object error) {
    return 'Failed to change name: $error';
  }

  @override
  String errorSaveStory(Object error) {
    return 'Failed to save story: $error';
  }

  @override
  String errorUpdate(Object error) {
    return 'Failed to update: $error';
  }

  @override
  String errorUploadPhoto(Object error) {
    return 'Failed to upload photo: $error';
  }

  @override
  String googleLoginError(Object error) {
    return 'Google login failed: $error';
  }

  @override
  String generalError(Object error) {
    return 'Error: $error';
  }

  @override
  String get id => 'ID';

  @override
  String get locationPermissionsDenied => 'Location permission denied';
}
