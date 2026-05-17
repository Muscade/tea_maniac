// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Tea Collection';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionSearch => 'Search';

  @override
  String get actionClose => 'Close';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionRetry => 'Retry';

  @override
  String get loading => 'Loading…';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get offlineMessage => 'No internet connection';

  @override
  String get offlinePhotoMessage =>
      'Photo upload requires a connection. You can fill in fields now and save when online.';

  @override
  String get offlineNewEntryMessage =>
      'Adding new entries requires an internet connection.';

  @override
  String get collectionTitle => 'Collection';

  @override
  String itemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get sortBy => 'Sort by';

  @override
  String get filterBy => 'Filter';

  @override
  String get noItems => 'Collection is empty';

  @override
  String get noResults => 'No results found';

  @override
  String get searchHint => 'Search collection…';

  @override
  String get addTitle => 'Add Tea Bag';

  @override
  String get editTitle => 'Edit Tea Bag';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldBrand => 'Brand';

  @override
  String get fieldTeaType => 'Tea Type';

  @override
  String get fieldCountry => 'Country';

  @override
  String get fieldQuantity => 'Quantity';

  @override
  String get fieldNotes => 'Notes';

  @override
  String get saveButton => 'Save';

  @override
  String get photoRequired => 'Photo is required';

  @override
  String get offlinePhotoWarning => 'Photo upload requires a connection';

  @override
  String get aiAutofillButton => 'Fill with AI';

  @override
  String get deleteConfirmTitle => 'Delete tea bag?';

  @override
  String get deleteConfirmBody => 'This action cannot be undone.';

  @override
  String get deleteButton => 'Delete';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get updateSuccess => 'Changes saved';

  @override
  String get deleteSuccess => 'Tea bag deleted';

  @override
  String get signIn => 'Sign In';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signInWithGoogle => 'Sign in with Google';

  @override
  String get requestTrade => 'Request Trade';

  @override
  String get tradeMessage => 'Message (optional)';

  @override
  String get submitProposal => 'Submit Proposal';

  @override
  String get proposalSent => 'Proposal sent';

  @override
  String get languageLabel => 'Language';

  @override
  String get themeLabel => 'Theme';

  @override
  String get publicCatalogue => 'Public Catalogue';

  @override
  String get exportCollection => 'Export Collection';

  @override
  String get aiAnalysing => 'Analysing…';

  @override
  String get aiAutofillSuccess => 'Fields pre-filled — review and edit';

  @override
  String get aiAutofillTimeout => 'AI timed out — please fill in manually';

  @override
  String get aiAutofillOffline => 'AI requires connectivity';

  @override
  String get aiAutofillError => 'AI error — please fill in manually';

  @override
  String get userManagement => 'User Management';

  @override
  String get grantAdmin => 'Grant Admin';

  @override
  String get revokeAdmin => 'Revoke Admin';

  @override
  String get unreadProposals => 'Unread proposals';

  @override
  String get proposalStatusPending => 'Pending';

  @override
  String get proposalStatusAccepted => 'Accepted';

  @override
  String get proposalStatusDeclined => 'Declined';

  @override
  String get proposalStatusCounterOffered => 'Counter-offered';

  @override
  String get updateProposalStatus => 'Update Status';

  @override
  String get adminReplyLabel => 'Admin reply';

  @override
  String get adminReplyHint => 'Enter reply…';

  @override
  String get proposalUpdated => 'Proposal status updated';

  @override
  String get referenceData => 'Reference Data';

  @override
  String get brandsTab => 'Brands';

  @override
  String get tagsTab => 'Tags';

  @override
  String get addBrand => 'Add brand';

  @override
  String get editBrand => 'Edit brand';

  @override
  String get deleteBrand => 'Delete brand';

  @override
  String brandInUse(int count) {
    return 'Used by $count entries — cannot delete';
  }

  @override
  String get addTag => 'Add tag';

  @override
  String get editTag => 'Edit tag';

  @override
  String get deleteTag => 'Delete tag';

  @override
  String tagInUse(int count) {
    return 'Used by $count entries — cannot delete';
  }

  @override
  String get brandName => 'Brand name';

  @override
  String get brandCountry => 'Country';

  @override
  String get brandWebsite => 'Website';

  @override
  String get tagName => 'Tag name';

  @override
  String get tagColor => 'Color';
}
