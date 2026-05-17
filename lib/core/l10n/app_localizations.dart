import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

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
    Locale('ru'),
    Locale('en'),
  ];

  /// Application title shown in AppBar and task switcher
  ///
  /// In en, this message translates to:
  /// **'Tea Collection'**
  String get appTitle;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get actionSearch;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @offlineMessage.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get offlineMessage;

  /// No description provided for @offlinePhotoMessage.
  ///
  /// In en, this message translates to:
  /// **'Photo upload requires a connection. You can fill in fields now and save when online.'**
  String get offlinePhotoMessage;

  /// No description provided for @offlineNewEntryMessage.
  ///
  /// In en, this message translates to:
  /// **'Adding new entries requires an internet connection.'**
  String get offlineNewEntryMessage;

  /// No description provided for @collectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collectionTitle;

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count,plural, =0{No items} =1{1 item} other{{count} items}}'**
  String itemCount(int count);

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @filterBy.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterBy;

  /// No description provided for @noItems.
  ///
  /// In en, this message translates to:
  /// **'Collection is empty'**
  String get noItems;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResults;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search collection…'**
  String get searchHint;

  /// No description provided for @addTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Tea Bag'**
  String get addTitle;

  /// No description provided for @editTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Tea Bag'**
  String get editTitle;

  /// No description provided for @fieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// No description provided for @fieldBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get fieldBrand;

  /// No description provided for @fieldTeaType.
  ///
  /// In en, this message translates to:
  /// **'Tea Type'**
  String get fieldTeaType;

  /// No description provided for @fieldCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get fieldCountry;

  /// No description provided for @fieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get fieldQuantity;

  /// No description provided for @fieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get fieldNotes;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @photoRequired.
  ///
  /// In en, this message translates to:
  /// **'Photo is required'**
  String get photoRequired;

  /// No description provided for @offlinePhotoWarning.
  ///
  /// In en, this message translates to:
  /// **'Photo upload requires a connection'**
  String get offlinePhotoWarning;

  /// No description provided for @aiAutofillButton.
  ///
  /// In en, this message translates to:
  /// **'Fill with AI'**
  String get aiAutofillButton;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete tea bag?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get deleteConfirmBody;

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @updateSuccess.
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get updateSuccess;

  /// No description provided for @deleteSuccess.
  ///
  /// In en, this message translates to:
  /// **'Tea bag deleted'**
  String get deleteSuccess;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @requestTrade.
  ///
  /// In en, this message translates to:
  /// **'Request Trade'**
  String get requestTrade;

  /// No description provided for @tradeMessage.
  ///
  /// In en, this message translates to:
  /// **'Message (optional)'**
  String get tradeMessage;

  /// No description provided for @submitProposal.
  ///
  /// In en, this message translates to:
  /// **'Submit Proposal'**
  String get submitProposal;

  /// No description provided for @proposalSent.
  ///
  /// In en, this message translates to:
  /// **'Proposal sent'**
  String get proposalSent;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// No description provided for @publicCatalogue.
  ///
  /// In en, this message translates to:
  /// **'Public Catalogue'**
  String get publicCatalogue;

  /// No description provided for @exportCollection.
  ///
  /// In en, this message translates to:
  /// **'Export Collection'**
  String get exportCollection;

  /// No description provided for @aiAnalysing.
  ///
  /// In en, this message translates to:
  /// **'Analysing…'**
  String get aiAnalysing;

  /// No description provided for @aiAutofillSuccess.
  ///
  /// In en, this message translates to:
  /// **'Fields pre-filled — review and edit'**
  String get aiAutofillSuccess;

  /// No description provided for @aiAutofillTimeout.
  ///
  /// In en, this message translates to:
  /// **'AI timed out — please fill in manually'**
  String get aiAutofillTimeout;

  /// No description provided for @aiAutofillOffline.
  ///
  /// In en, this message translates to:
  /// **'AI requires connectivity'**
  String get aiAutofillOffline;

  /// No description provided for @aiAutofillError.
  ///
  /// In en, this message translates to:
  /// **'AI error — please fill in manually'**
  String get aiAutofillError;

  /// No description provided for @userManagement.
  ///
  /// In en, this message translates to:
  /// **'User Management'**
  String get userManagement;

  /// No description provided for @grantAdmin.
  ///
  /// In en, this message translates to:
  /// **'Grant Admin'**
  String get grantAdmin;

  /// No description provided for @revokeAdmin.
  ///
  /// In en, this message translates to:
  /// **'Revoke Admin'**
  String get revokeAdmin;

  /// No description provided for @unreadProposals.
  ///
  /// In en, this message translates to:
  /// **'Unread proposals'**
  String get unreadProposals;

  /// No description provided for @proposalStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get proposalStatusPending;

  /// No description provided for @proposalStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get proposalStatusAccepted;

  /// No description provided for @proposalStatusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get proposalStatusDeclined;

  /// No description provided for @proposalStatusCounterOffered.
  ///
  /// In en, this message translates to:
  /// **'Counter-offered'**
  String get proposalStatusCounterOffered;

  /// No description provided for @updateProposalStatus.
  ///
  /// In en, this message translates to:
  /// **'Update Status'**
  String get updateProposalStatus;

  /// No description provided for @adminReplyLabel.
  ///
  /// In en, this message translates to:
  /// **'Admin reply'**
  String get adminReplyLabel;

  /// No description provided for @adminReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Enter reply…'**
  String get adminReplyHint;

  /// No description provided for @proposalUpdated.
  ///
  /// In en, this message translates to:
  /// **'Proposal status updated'**
  String get proposalUpdated;

  /// No description provided for @referenceData.
  ///
  /// In en, this message translates to:
  /// **'Reference Data'**
  String get referenceData;

  /// No description provided for @brandsTab.
  ///
  /// In en, this message translates to:
  /// **'Brands'**
  String get brandsTab;

  /// No description provided for @tagsTab.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsTab;

  /// No description provided for @addBrand.
  ///
  /// In en, this message translates to:
  /// **'Add brand'**
  String get addBrand;

  /// No description provided for @editBrand.
  ///
  /// In en, this message translates to:
  /// **'Edit brand'**
  String get editBrand;

  /// No description provided for @deleteBrand.
  ///
  /// In en, this message translates to:
  /// **'Delete brand'**
  String get deleteBrand;

  /// No description provided for @brandInUse.
  ///
  /// In en, this message translates to:
  /// **'Used by {count} entries — cannot delete'**
  String brandInUse(int count);

  /// No description provided for @addTag.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get addTag;

  /// No description provided for @editTag.
  ///
  /// In en, this message translates to:
  /// **'Edit tag'**
  String get editTag;

  /// No description provided for @deleteTag.
  ///
  /// In en, this message translates to:
  /// **'Delete tag'**
  String get deleteTag;

  /// No description provided for @tagInUse.
  ///
  /// In en, this message translates to:
  /// **'Used by {count} entries — cannot delete'**
  String tagInUse(int count);

  /// No description provided for @brandName.
  ///
  /// In en, this message translates to:
  /// **'Brand name'**
  String get brandName;

  /// No description provided for @brandCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get brandCountry;

  /// No description provided for @brandWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get brandWebsite;

  /// No description provided for @tagName.
  ///
  /// In en, this message translates to:
  /// **'Tag name'**
  String get tagName;

  /// No description provided for @tagColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get tagColor;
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
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
