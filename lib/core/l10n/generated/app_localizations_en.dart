// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Food Rescue';

  @override
  String get appTagline => 'Connecting surplus food with people who need it, so less food goes to waste.';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageSwitchTooltip => 'Switch to Arabic';

  @override
  String get heroEyebrow => 'Less waste, more meals';

  @override
  String get heroTitle => 'Rescue food. Feed people.';

  @override
  String get logIn => 'Log in';

  @override
  String get joinNow => 'Join now';

  @override
  String get logOut => 'Log out';

  @override
  String get continueAction => 'Continue';

  @override
  String get orDivider => 'or';

  @override
  String get retry => 'Try again';

  @override
  String get backToHome => 'Back to home';

  @override
  String get useAnotherAccount => 'Use another account';

  @override
  String get howTitle => 'How it works';

  @override
  String stepLabel(int n) {
    return 'Step $n';
  }

  @override
  String get step1Title => 'Post surplus food';

  @override
  String get step1Text => 'A donor adds what they have, how much, and when it can be picked up.';

  @override
  String get step2Title => 'Reserve it nearby';

  @override
  String get step2Text => 'Receivers see the food closest to them and reserve it in one tap.';

  @override
  String get step3Title => 'Pick it up';

  @override
  String get step3Text => 'The donor confirms, you both see each other\'s phone number, and the food gets picked up.';

  @override
  String get splashError => 'We couldn\'t connect. Check your internet connection and try again.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get phoneLabel => 'Phone (optional)';

  @override
  String get phoneHint => 'Only shared after you confirm a reservation';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Log in to keep rescuing food.';

  @override
  String get forgotLink => 'Forgot password?';

  @override
  String get newHere => 'New here?';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get registerTitle => 'Create your account';

  @override
  String get registerSubtitle => 'It only takes a minute.';

  @override
  String get joinAs => 'I want to join as';

  @override
  String get donorTitle => 'Donor';

  @override
  String get donorText => 'I have surplus food to share';

  @override
  String get receiverTitle => 'Receiver';

  @override
  String get receiverText => 'I collect food for people in need';

  @override
  String get roleLockedNote => 'You can\'t change this later.';

  @override
  String get registerSubmit => 'Create account';

  @override
  String get haveAccount => 'Already have an account?';

  @override
  String get completeProfileTitle => 'One more step';

  @override
  String get completeProfileText => 'Tell us how you\'ll use Food Rescue.';

  @override
  String get verifyEyebrow => 'One last step';

  @override
  String get verifyTitle => 'Confirm your email';

  @override
  String verifyText(String email) {
    return 'We sent a confirmation link to $email. Open it, then come back and tap \"I\'ve confirmed my email\".';
  }

  @override
  String get verifyWhy =>
      'Confirming your email keeps fake accounts out, so donors and receivers can trust each other.';

  @override
  String get verifyCheck => 'I\'ve confirmed my email';

  @override
  String get verifyResend => 'Resend link';

  @override
  String verifyResendIn(int seconds) {
    return 'Resend link in ${seconds}s';
  }

  @override
  String get verifySent => 'A new link is on its way. Check your inbox (and spam folder).';

  @override
  String get verifyNotYet => 'Your email isn\'t confirmed yet. Open the link in the email, then try again.';

  @override
  String get forgotTitle => 'Reset your password';

  @override
  String get forgotSubtitle => 'Enter your account email. We\'ll send you a link to choose a new password.';

  @override
  String get forgotSubmit => 'Send link';

  @override
  String forgotSentText(String email) {
    return 'If an account exists for $email, we sent a link to it. Check your inbox (and spam folder).';
  }

  @override
  String get forgotBack => 'Back to log in';

  @override
  String get suspendedTitle => 'Your account is suspended';

  @override
  String get suspendedText =>
      'You can\'t use Food Rescue with this account right now. If you think this is a mistake, please contact the Food Rescue team.';

  @override
  String get navHome => 'Home';

  @override
  String get navMyDonations => 'My donations';

  @override
  String get navBrowse => 'Browse';

  @override
  String get navReservations => 'Reservations';

  @override
  String get navNotifications => 'Alerts';

  @override
  String get navProfile => 'Profile';

  @override
  String homeHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get homeDonorText => 'Have surplus food today? Post it, and a receiver nearby can reserve it.';

  @override
  String get homeReceiverText => 'Find food near you and reserve it in one tap.';

  @override
  String get homeAdminText => 'Admin tools will be added in a later step.';

  @override
  String get addDonation => 'Add a donation';

  @override
  String get browseFood => 'Browse food';

  @override
  String get myDonationsTitle => 'My donations';

  @override
  String get reservationsTitle => 'Reservations';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get profileTitle => 'Your profile';

  @override
  String get comingSoonTitle => 'Coming in the next step';

  @override
  String get comingSoonText => 'We\'re building this page. It will be ready in one of the next steps.';

  @override
  String get profileName => 'Name';

  @override
  String get profileEmail => 'Email';

  @override
  String get profileRole => 'Account type';

  @override
  String get profilePhone => 'Phone';

  @override
  String get profileNoPhone => 'Not added';

  @override
  String get profileRoleNote => 'Email and account type can\'t be changed.';

  @override
  String get emailConfirmed => 'Email confirmed';

  @override
  String get roleDonor => 'Donor';

  @override
  String get roleReceiver => 'Receiver';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get errorInvalidCredentials => 'Invalid email or password.';

  @override
  String get errorEmailTaken => 'An account with this email already exists. Try logging in instead.';

  @override
  String get errorWeakPassword => 'This password is too weak. Use at least 8 characters, mixing letters and numbers.';

  @override
  String get errorNoInternet => 'No internet connection. Check your connection and try again.';

  @override
  String get errorTooManyRequests => 'Too many attempts. Please wait a few minutes and try again.';

  @override
  String get errorAccountDisabled => 'This account has been disabled.';

  @override
  String get errorMethodDisabled => 'This sign-in method isn\'t turned on yet.';

  @override
  String get errorGoogleNotConfigured => 'Google sign-in isn\'t set up for this app yet.';

  @override
  String get errorGoogleFailed => 'Google sign-in didn\'t work. Please try again.';

  @override
  String get errorForbidden => 'You don\'t have permission to do this.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get nameRequired => 'Name is required.';

  @override
  String get nameMin => 'Name must be at least 2 characters.';

  @override
  String get nameMax => 'Name is too long.';

  @override
  String get emailRequired => 'Email is required.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordRequired => 'Password is required.';

  @override
  String get passwordMin => 'Password must be at least 8 characters.';

  @override
  String get passwordMax => 'Password is too long.';

  @override
  String get phoneMax => 'Phone is too long.';

  @override
  String get phoneInvalid => 'Use digits only (you can start with +).';

  @override
  String get roleRequired => 'Choose donor or receiver.';

  @override
  String get foodTypeCookedMeals => 'Cooked meals';

  @override
  String get foodTypeBakery => 'Bakery & bread';

  @override
  String get foodTypeFruitsVegetables => 'Fruits & vegetables';

  @override
  String get foodTypeDairy => 'Dairy';

  @override
  String get foodTypeMeatPoultry => 'Meat & poultry';

  @override
  String get foodTypeCannedGoods => 'Canned goods';

  @override
  String get foodTypeDryGoods => 'Dry goods (rice, pasta…)';

  @override
  String get foodTypeBeverages => 'Beverages';

  @override
  String get foodTypeOther => 'Other';

  @override
  String unitMeals(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'meals', one: 'meal');
    return '$_temp0';
  }

  @override
  String unitPortions(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'portions', one: 'portion');
    return '$_temp0';
  }

  @override
  String unitKg(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'kg');
    return '$_temp0';
  }

  @override
  String unitPieces(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'pieces', one: 'piece');
    return '$_temp0';
  }

  @override
  String unitBoxes(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'boxes', one: 'box');
    return '$_temp0';
  }

  @override
  String unitBags(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'bags', one: 'bag');
    return '$_temp0';
  }

  @override
  String unitLiters(num count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: 'liters', one: 'liter');
    return '$_temp0';
  }

  @override
  String get statusAvailable => 'Available';

  @override
  String get statusReserved => 'Reserved';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusExpired => 'Expired';

  @override
  String get statusRemoved => 'Removed';

  @override
  String expiresInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Expires in $count hrs',
      one: 'Expires in 1 hr',
    );
    return '$_temp0';
  }

  @override
  String expiresInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Expires in $count days',
      one: 'Expires in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get expiresSoon => 'Expires in < 1 hr';

  @override
  String get timeExpired => 'Expired';

  @override
  String kmAway(String km) {
    return '$km km';
  }

  @override
  String metersAway(int m) {
    return '$m m';
  }

  @override
  String get donationNewTitle => 'Add a donation';

  @override
  String get donationNewSubtitle => 'Tell receivers what you have and when they can pick it up.';

  @override
  String get donationEditTitle => 'Edit donation';

  @override
  String get fieldFoodType => 'Food type';

  @override
  String get fieldDescription => 'Description';

  @override
  String get descriptionPlaceholder => 'What is it, how is it packed, anything receivers should know?';

  @override
  String get sectionAmount => 'How much?';

  @override
  String get fieldQuantity => 'Quantity';

  @override
  String get fieldUnit => 'Unit';

  @override
  String get sectionWhen => 'When';

  @override
  String get pickupFrom => 'Pickup from';

  @override
  String get pickupUntil => 'Pickup until';

  @override
  String get expiresAt => 'Food expires at';

  @override
  String get timeHint => 'Pickup must end before (or when) the food expires.';

  @override
  String get chooseDateTime => 'Choose date and time';

  @override
  String get sectionWhere => 'Where';

  @override
  String get pickupAddress => 'Pickup address';

  @override
  String get useMyLocation => 'Use my current location';

  @override
  String get gettingLocation => 'Getting your location…';

  @override
  String get locationAdded => 'Location added.';

  @override
  String get locationFailed => 'Couldn\'t get your location. Place the pin on the map instead.';

  @override
  String get locationRequired => 'Add the pickup location: use the button or tap the map.';

  @override
  String get mapPickHint => 'Tap the map to set the location, or drag the pin to move it.';

  @override
  String get sectionPhoto => 'Photo (optional)';

  @override
  String get photoHint => 'One photo, up to 5 MB. We make it smaller and remove its location data before uploading.';

  @override
  String get takePhoto => 'Camera';

  @override
  String get chooseFromGallery => 'Gallery';

  @override
  String get replacePhoto => 'Replace photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get keepPhoto => 'Keep the photo';

  @override
  String get noPhoto => 'No photo yet';

  @override
  String get photoWillBeRemoved => 'The photo will be removed when you save.';

  @override
  String get preparingPhoto => 'Preparing the photo…';

  @override
  String uploadingPhoto(int percent) {
    return 'Uploading photo… $percent%';
  }

  @override
  String get fieldNotes => 'Notes for the receiver (optional)';

  @override
  String get notesPlaceholder => 'e.g. Ask for Ahmed at the back door.';

  @override
  String get publishDonation => 'Publish donation';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get saving => 'Saving…';

  @override
  String get fixFields => 'Please fix the highlighted fields.';

  @override
  String get donationPublished => 'Donation published.';

  @override
  String get changesSaved => 'Changes saved.';

  @override
  String notEditable(String status) {
    return 'This donation is $status and can no longer be edited.';
  }

  @override
  String get onlyOwner => 'Only the donor who posted this donation can edit it.';

  @override
  String get cancel => 'Cancel';

  @override
  String get foodTypeInvalid => 'Choose a food type from the list.';

  @override
  String get descriptionRequired => 'Description is required.';

  @override
  String get descriptionMin => 'Description must be at least 3 characters.';

  @override
  String get descriptionMax => 'Description is too long (max 1000 characters).';

  @override
  String get quantityNumber => 'Quantity must be a number.';

  @override
  String get quantityPositive => 'Quantity must be greater than 0.';

  @override
  String get quantityMax => 'Quantity is too large.';

  @override
  String get unitInvalid => 'Choose a unit from the list.';

  @override
  String get addressRequired => 'Address is required.';

  @override
  String get addressMax => 'Address is too long.';

  @override
  String get notesMax => 'Notes are too long (max 500 characters).';

  @override
  String get dateTimeRequired => 'Choose a date and time.';

  @override
  String get expiryFuture => 'Expiry time must be in the future.';

  @override
  String get pickupEndAfterStart => 'Pickup end must be after pickup start.';

  @override
  String get pickupBeforeExpiry => 'Pickup must end before (or when) the food expires.';

  @override
  String photoTooBig(int mb) {
    return 'The photo is too large. The maximum is $mb MB.';
  }

  @override
  String get photoUnreadable => 'This file couldn\'t be read as a photo. Try another one.';

  @override
  String get photoPickFailed => 'Couldn\'t open the camera or gallery. Please try again.';

  @override
  String get cameraDenied =>
      'Camera access is off for Food Rescue. You can turn it on in Settings, or choose a photo from the gallery.';

  @override
  String photoNotSaved(String error) {
    return 'Your other changes were saved, but the photo was not: $error';
  }

  @override
  String get errorDonationNotFound => 'Donation not found.';

  @override
  String get errorDonationChanged => 'This donation was just changed. Refresh and try again.';

  @override
  String get errorReservedNoDelete => 'This donation is reserved and can\'t be deleted.';

  @override
  String get browseSubtitle => 'Surplus food near you, ready to be picked up.';

  @override
  String get searchPlaceholder => 'Search food, description or area…';

  @override
  String get allFoodTypes => 'All food types';

  @override
  String get maxDistanceLabel => 'Maximum distance';

  @override
  String get anyDistance => 'Any distance';

  @override
  String withinKm(int km) {
    return 'Within $km km';
  }

  @override
  String get sortedByDistance => 'Sorted by distance from you';

  @override
  String get sortedBySoonest => 'Sorted by: expiring soonest';

  @override
  String browseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count donations available',
      one: '1 donation available',
    );
    return '$_temp0';
  }

  @override
  String get emptyTitle => 'No food available right now';

  @override
  String get emptyText => 'Check back soon: new donations are posted every day.';

  @override
  String get emptyFilteredTitle => 'No food matches your filters';

  @override
  String get emptyFilteredText => 'Try a different food type, a wider distance, or clear the search.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get viewList => 'List';

  @override
  String get viewMap => 'Map';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get locationOffBanner => 'Turn on location to see the nearest food first and filter by distance.';

  @override
  String get mapAttribution => 'OpenStreetMap contributors';

  @override
  String get youAreHere => 'You are here';

  @override
  String get viewDetails => 'View details';

  @override
  String get pinLabel => 'Chosen location';

  @override
  String get donationDetailsTitle => 'Donation';

  @override
  String get donatedBy => 'Donated by';

  @override
  String reviewsSummary(int count, String rating) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '★ $rating ($count reviews)',
      one: '★ $rating (1 review)',
    );
    return '$_temp0';
  }

  @override
  String get noReviews => 'No reviews yet';

  @override
  String get aboutTitle => 'About this food';

  @override
  String get pickupWindow => 'Pickup window';

  @override
  String get expiresLabel => 'Expires';

  @override
  String get addressLabel => 'Address';

  @override
  String get notesTitle => 'Notes from the donor';

  @override
  String get locationTitle => 'Pickup location';

  @override
  String get getDirections => 'Get directions';

  @override
  String get reserveNow => 'Reserve now';

  @override
  String get postedLabel => 'Posted';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get deleting => 'Deleting…';

  @override
  String get deleteConfirm => 'Delete this donation? This can\'t be undone.';

  @override
  String get donationDeleted => 'Donation deleted.';

  @override
  String get reservedCantChange => 'It\'s reserved, so it can\'t be edited or deleted.';

  @override
  String get mapsOpenFailed => 'Couldn\'t open the maps app.';

  @override
  String photoOf(String food) {
    return 'Photo of $food';
  }

  @override
  String get myDonationsEmptyTitle => 'You haven\'t posted any donations yet';

  @override
  String get myDonationsEmptyText => 'Have surplus food today? Post it and receivers nearby can reserve it.';

  @override
  String get postFirst => 'Post your first donation';

  @override
  String get locationWhyTitle => 'Use your location?';

  @override
  String get locationWhyText =>
      'Food Rescue uses your location only on this phone: to show the nearest food first, and to place the pickup pin. You can always set the place on the map yourself.';

  @override
  String get allow => 'Allow';

  @override
  String get notNow => 'Not now';

  @override
  String get locationDeniedForever => 'Location access is off for Food Rescue. You can turn it on in Settings.';

  @override
  String get locationServiceOff => 'Your phone\'s location (GPS) is off. Turn it on and try again.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get reserveHint => 'The donor will confirm, then you\'ll see their phone number.';

  @override
  String get reservedToast => 'Reserved! The donor will confirm, then you\'ll see their phone number.';

  @override
  String get yourReservation => 'Your reservation';

  @override
  String get pendingText => 'Waiting for the donor to confirm. You\'ll get a notification.';

  @override
  String get confirmedText => 'Confirmed! The donor\'s phone is on your Reservations page.';

  @override
  String get completedText => 'You picked this up. Thank you for rescuing food!';

  @override
  String get cancelledText => 'This reservation was cancelled.';

  @override
  String get goToReservations => 'Open in Reservations';

  @override
  String notReservable(String status) {
    return 'This donation is $status and can\'t be reserved.';
  }

  @override
  String reservedBy(String name) {
    return 'Reserved by $name';
  }

  @override
  String get manageInReservations => 'Manage in Reservations';

  @override
  String get verifyToReserve => 'Confirm your email to reserve food.';

  @override
  String get tabActive => 'Active';

  @override
  String get tabPast => 'Past';

  @override
  String get reservationsReceiverIntro => 'Food you reserved. The donor\'s phone appears once they confirm.';

  @override
  String get reservationsDonorIntro => 'People who reserved your donations. Confirm them, then mark them as picked up.';

  @override
  String get emptyActiveTitle => 'No active reservations';

  @override
  String get emptyActiveReceiver => 'Find food near you on the Browse page.';

  @override
  String get emptyActiveDonor => 'When a receiver reserves one of your donations, it shows up here.';

  @override
  String get emptyPastTitle => 'No past reservations yet';

  @override
  String get emptyPastText => 'Picked-up and cancelled reservations appear here.';

  @override
  String get reservationTitle => 'Reservation';

  @override
  String get reservationNotFound => 'This reservation doesn\'t exist, or it isn\'t yours.';

  @override
  String get reservationStatusPending => 'Waiting for confirmation';

  @override
  String get reservationStatusConfirmed => 'Confirmed';

  @override
  String get reservationStatusCompleted => 'Picked up';

  @override
  String get reservationStatusCancelled => 'Cancelled';

  @override
  String get stepReserved => 'Reserved';

  @override
  String get stepConfirmed => 'Confirmed';

  @override
  String get stepPickedUp => 'Picked up';

  @override
  String get stepCancelled => 'Cancelled';

  @override
  String get progressTitle => 'Pickup progress';

  @override
  String get cancelledByDonor => 'Cancelled by the donor';

  @override
  String get cancelledByReceiver => 'Cancelled by the receiver';

  @override
  String get cancelledByYou => 'You cancelled it';

  @override
  String get cancelledByAdmin => 'Cancelled by the admins';

  @override
  String reservedOn(String date) {
    return 'Reserved $date';
  }

  @override
  String get pickupLabel => 'Pickup';

  @override
  String get phoneTitle => 'Phone';

  @override
  String get phoneAfterConfirm => 'Phone shown after confirmation';

  @override
  String get noPhoneOnFile => 'No phone on file';

  @override
  String callPerson(String name) {
    return 'Call $name';
  }

  @override
  String get callFailed => 'Couldn\'t open the phone app.';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionComplete => 'Mark as picked up';

  @override
  String get actionCancel => 'Cancel reservation';

  @override
  String get cancelReservationTitle => 'Cancel this reservation?';

  @override
  String cancelReservationText(String name) {
    return '$name will be told. The food becomes available to others again.';
  }

  @override
  String get completeTitle => 'Mark as picked up?';

  @override
  String completeText(String name) {
    return 'Do this only once $name has picked up the food.';
  }

  @override
  String get keepIt => 'Keep it';

  @override
  String get yesCancel => 'Yes, cancel';

  @override
  String get yesPickedUp => 'Yes, picked up';

  @override
  String get confirmedToast => 'Confirmed. You can now see each other\'s phone numbers.';

  @override
  String get completedToast => 'Marked as picked up. Thank you for rescuing food!';

  @override
  String get cancelledToast => 'Reservation cancelled.';

  @override
  String get errorReservationTaken => 'Sorry, someone else reserved this food first.';

  @override
  String get errorDonationExpired => 'This donation has expired.';

  @override
  String get errorReservationTooSoon => 'Please wait a minute before reserving again.';

  @override
  String get errorReservationChanged => 'This reservation was just changed. Check it and try again.';

  @override
  String get errorReservationNotFound => 'This reservation no longer exists.';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get notificationsEmptyTitle => 'No notifications yet';

  @override
  String get notificationsEmptyText => 'We\'ll let you know when something happens with your reservations.';

  @override
  String unreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count unread', one: '1 unread');
    return '$_temp0';
  }

  @override
  String get allCaughtUp => 'All caught up';

  @override
  String get unreadLabel => 'Unread';

  @override
  String unreadBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread notifications',
      one: '1 unread notification',
    );
    return '$_temp0';
  }

  @override
  String quantityOf(String quantity, String food) {
    return '$quantity of $food';
  }

  @override
  String notifReservationCreated(String name, String what) {
    return '$name reserved your $what. Please confirm it.';
  }

  @override
  String notifReservationConfirmed(String name, String what) {
    return '$name confirmed your reservation for $what. You can now see their phone number.';
  }

  @override
  String notifReservationCompleted(String name, String what) {
    return '$name marked $what as picked up. Thank you for rescuing food!';
  }

  @override
  String notifReservationCancelled(String name, String what) {
    return '$name cancelled the reservation for $what.';
  }

  @override
  String notifReviewReceived(String name, String rating, String what) {
    return '$name rated you $rating ★ for $what.';
  }

  @override
  String notifDonationRemoved(String what) {
    return 'An admin removed your donation: $what.';
  }

  @override
  String notifReservationRemoved(String what) {
    return 'An admin removed $what, so your reservation was cancelled.';
  }

  @override
  String notifDonationNearby(String km, String what, String name) {
    return 'New near you ($km km): $what from $name.';
  }

  @override
  String get justNow => 'Just now';

  @override
  String minutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count min ago', one: '1 min ago');
    return '$_temp0';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count hrs ago', one: '1 hr ago');
    return '$_temp0';
  }
}
