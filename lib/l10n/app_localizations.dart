import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';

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
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
    Locale('ta'),
    Locale('te'),
  ];

  /// No description provided for @mota.
  ///
  /// In en, this message translates to:
  /// **'MINISTRY OF TRIBAL AFFAIRS'**
  String get mota;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Language'**
  String get chooseLanguage;

  /// No description provided for @selectPreferredLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language'**
  String get selectPreferredLanguage;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @hindi.
  ///
  /// In en, this message translates to:
  /// **'हिंदी'**
  String get hindi;

  /// No description provided for @marathi.
  ///
  /// In en, this message translates to:
  /// **'मराठी'**
  String get marathi;

  /// No description provided for @tamil.
  ///
  /// In en, this message translates to:
  /// **'தமிழ்'**
  String get tamil;

  /// No description provided for @telugu.
  ///
  /// In en, this message translates to:
  /// **'తెలుగు'**
  String get telugu;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'UNIFIED SCHOLARSHIP'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Empowering Tribal Youth with Seamless Access to Education'**
  String get tagline;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @step1Of4.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 4'**
  String get step1Of4;

  /// No description provided for @areYouSTStudent.
  ///
  /// In en, this message translates to:
  /// **'Are you a Scheduled Tribe (ST) student?'**
  String get areYouSTStudent;

  /// No description provided for @stStudentDescription.
  ///
  /// In en, this message translates to:
  /// **'This application provides scholarship and fellowship services for Scheduled Tribe students.'**
  String get stStudentDescription;

  /// No description provided for @yesBelongToST.
  ///
  /// In en, this message translates to:
  /// **'Yes, I belong to the ST category'**
  String get yesBelongToST;

  /// No description provided for @directsToSTVerification.
  ///
  /// In en, this message translates to:
  /// **'Directs to Identity & ST Verification'**
  String get directsToSTVerification;

  /// No description provided for @eligibilityVerifiedDigilocker.
  ///
  /// In en, this message translates to:
  /// **'Eligibility will be verified with Central/State digital records via DigiLocker in subsequent steps.'**
  String get eligibilityVerifiedDigilocker;

  /// No description provided for @protectedByNSP.
  ///
  /// In en, this message translates to:
  /// **'Protected by National Scholarship Portal (NSP) Security'**
  String get protectedByNSP;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @accessScholarshipServices.
  ///
  /// In en, this message translates to:
  /// **'Access your scholarship services'**
  String get accessScholarshipServices;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @enterMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter 10-digit mobile number'**
  String get enterMobileNumber;

  /// No description provided for @sendOtpVerification.
  ///
  /// In en, this message translates to:
  /// **'We will send an OTP for secure verification'**
  String get sendOtpVerification;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @forgotMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Forgot or changed your mobile number?'**
  String get forgotMobileNumber;

  /// No description provided for @verifyMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Mobile Number'**
  String get verifyMobileNumber;

  /// No description provided for @enterOtpSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit OTP sent to'**
  String get enterOtpSentTo;

  /// No description provided for @authenticationCode.
  ///
  /// In en, this message translates to:
  /// **'AUTHENTICATION CODE'**
  String get authenticationCode;

  /// No description provided for @autoDetect.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect'**
  String get autoDetect;

  /// No description provided for @otpAutoReadEnabled.
  ///
  /// In en, this message translates to:
  /// **'OTP auto-read is enabled via SMS'**
  String get otpAutoReadEnabled;

  /// No description provided for @verifyAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify & Continue'**
  String get verifyAndContinue;

  /// No description provided for @didntReceiveOtp.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive the OTP?'**
  String get didntReceiveOtp;

  /// No description provided for @resendCodeIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in'**
  String get resendCodeIn;

  /// No description provided for @changeMobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Change Mobile Number'**
  String get changeMobileNumber;

  /// No description provided for @sslInfrastructure.
  ///
  /// In en, this message translates to:
  /// **'256-Bit SSL Public Digital Infrastructure'**
  String get sslInfrastructure;

  /// No description provided for @academicYear.
  ///
  /// In en, this message translates to:
  /// **'ACADEMIC YEAR 2024-25'**
  String get academicYear;

  /// No description provided for @scholarPortal.
  ///
  /// In en, this message translates to:
  /// **'Scholar Portal'**
  String get scholarPortal;

  /// No description provided for @dbtActionReq.
  ///
  /// In en, this message translates to:
  /// **'DBT Action Req.'**
  String get dbtActionReq;

  /// No description provided for @activeStatus.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeStatus;

  /// No description provided for @inProcessStatus.
  ///
  /// In en, this message translates to:
  /// **'In Process'**
  String get inProcessStatus;

  /// No description provided for @sanctionedStatus.
  ///
  /// In en, this message translates to:
  /// **'Sanctioned'**
  String get sanctionedStatus;

  /// No description provided for @detailsLink.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsLink;

  /// No description provided for @availableScholarships.
  ///
  /// In en, this message translates to:
  /// **'Available Scholarships'**
  String get availableScholarships;

  /// No description provided for @schemesCount.
  ///
  /// In en, this message translates to:
  /// **'5 Schemes'**
  String get schemesCount;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @potentiallyEligible.
  ///
  /// In en, this message translates to:
  /// **'Potentially Eligible'**
  String get potentiallyEligible;

  /// No description provided for @preMatricScholarship.
  ///
  /// In en, this message translates to:
  /// **'Pre-Matric Scholarship'**
  String get preMatricScholarship;

  /// No description provided for @class9and10.
  ///
  /// In en, this message translates to:
  /// **'Class 9 & 10'**
  String get class9and10;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @underVerification.
  ///
  /// In en, this message translates to:
  /// **'Under Verification'**
  String get underVerification;

  /// No description provided for @postMatricScholarship.
  ///
  /// In en, this message translates to:
  /// **'Post-Matric Scholarship'**
  String get postMatricScholarship;

  /// No description provided for @class11and12.
  ///
  /// In en, this message translates to:
  /// **'Class 11, 12 & Degree'**
  String get class11and12;

  /// No description provided for @track.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get track;

  /// No description provided for @applicationHealth.
  ///
  /// In en, this message translates to:
  /// **'Application Health'**
  String get applicationHealth;

  /// No description provided for @actionItemsCount.
  ///
  /// In en, this message translates to:
  /// **'2 Action Items'**
  String get actionItemsCount;

  /// No description provided for @healthIssueDesc.
  ///
  /// In en, this message translates to:
  /// **'Awaiting updated FY 24-25 income certificate & Bank NPCI seeding check.'**
  String get healthIssueDesc;

  /// No description provided for @resolveIssues.
  ///
  /// In en, this message translates to:
  /// **'Resolve Issues'**
  String get resolveIssues;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @directServices.
  ///
  /// In en, this message translates to:
  /// **'Direct Services'**
  String get directServices;

  /// No description provided for @applyForScholarship.
  ///
  /// In en, this message translates to:
  /// **'Apply for Scholarship'**
  String get applyForScholarship;

  /// No description provided for @startNewApplication.
  ///
  /// In en, this message translates to:
  /// **'Start a new application'**
  String get startNewApplication;

  /// No description provided for @jago.
  ///
  /// In en, this message translates to:
  /// **'JAGO'**
  String get jago;

  /// No description provided for @jagoDesc.
  ///
  /// In en, this message translates to:
  /// **'Personalized scholarship guidance'**
  String get jagoDesc;

  /// No description provided for @trackStatus.
  ///
  /// In en, this message translates to:
  /// **'Track Status'**
  String get trackStatus;

  /// No description provided for @checkYourApplication.
  ///
  /// In en, this message translates to:
  /// **'Check your application'**
  String get checkYourApplication;

  /// No description provided for @notSureWhichScheme.
  ///
  /// In en, this message translates to:
  /// **'Not sure which scheme fits?'**
  String get notSureWhichScheme;

  /// No description provided for @checkEligibility.
  ///
  /// In en, this message translates to:
  /// **'Check Eligibility'**
  String get checkEligibility;

  /// No description provided for @latestUpdates.
  ///
  /// In en, this message translates to:
  /// **'Latest Updates'**
  String get latestUpdates;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @uploadRequiredDoc.
  ///
  /// In en, this message translates to:
  /// **'Upload Required Document'**
  String get uploadRequiredDoc;

  /// No description provided for @twoHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'2h ago'**
  String get twoHoursAgo;

  /// No description provided for @uploadDocDesc.
  ///
  /// In en, this message translates to:
  /// **'Income certificate pending verification by District Officer.'**
  String get uploadDocDesc;

  /// No description provided for @applicationVerified.
  ///
  /// In en, this message translates to:
  /// **'Application Verified'**
  String get applicationVerified;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @appVerifiedDesc.
  ///
  /// In en, this message translates to:
  /// **'Post-Matric application verified by Govt. Tribal High School, Nandurbar.'**
  String get appVerifiedDesc;

  /// No description provided for @dbtPaymentUpdate.
  ///
  /// In en, this message translates to:
  /// **'DBT Payment Update'**
  String get dbtPaymentUpdate;

  /// No description provided for @threeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'3 days ago'**
  String get threeDaysAgo;

  /// No description provided for @dbtPaymentDesc.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar-seeded bank account validation completed successfully via NPCI.'**
  String get dbtPaymentDesc;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navApplications.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get navApplications;

  /// No description provided for @navDigiVault.
  ///
  /// In en, this message translates to:
  /// **'DigiVault'**
  String get navDigiVault;

  /// No description provided for @navPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get navPayments;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @motaScholar.
  ///
  /// In en, this message translates to:
  /// **'MoTA Scholar'**
  String get motaScholar;

  /// No description provided for @rupeeSymbol.
  ///
  /// In en, this message translates to:
  /// **'₹'**
  String get rupeeSymbol;

  /// No description provided for @motaScholarshipDesc.
  ///
  /// In en, this message translates to:
  /// **'MoTA administers five scholarship schemes for Scheduled Tribe (ST) students, Pre-Matric, Post-Matric, Top Class, National Fellowship (NFST), and National Overseas Scholarship (NOS), spread across three disconnected systems: the National Scholarship Portal (NSP), the Scholarship Fellowship Management Portal / SFMP (Canara Bank), and the standalone NOS Portal. A student availing any scheme, or a family with children across schemes, must track applications, verification stages and disbursements separately, with no single view of scholarship status or funds received. Further, under the existing system, a student can avail only one scholarship/fellowship scheme at a time, making it important to have a unified view of the student’s existing scholarship status and eligibility before applying for another scheme.'**
  String get motaScholarshipDesc;

  /// No description provided for @topClassScholarship.
  ///
  /// In en, this message translates to:
  /// **'Top Class'**
  String get topClassScholarship;

  /// No description provided for @nfstScholarship.
  ///
  /// In en, this message translates to:
  /// **'National Fellowship (NFST)'**
  String get nfstScholarship;

  /// No description provided for @nosScholarship.
  ///
  /// In en, this message translates to:
  /// **'National Overseas Scholarship (NOS)'**
  String get nosScholarship;

  /// No description provided for @higherEducation.
  ///
  /// In en, this message translates to:
  /// **'Higher Education'**
  String get higherEducation;

  /// No description provided for @researchScholars.
  ///
  /// In en, this message translates to:
  /// **'Research Scholars'**
  String get researchScholars;

  /// No description provided for @studyAbroad.
  ///
  /// In en, this message translates to:
  /// **'Study Abroad'**
  String get studyAbroad;

  /// No description provided for @step2Of4.
  ///
  /// In en, this message translates to:
  /// **'Step 2 of 4'**
  String get step2Of4;

  /// No description provided for @identitySTVerification.
  ///
  /// In en, this message translates to:
  /// **'Identity & ST Verification'**
  String get identitySTVerification;

  /// No description provided for @verifyAadhaarSTCert.
  ///
  /// In en, this message translates to:
  /// **'Verify your Aadhaar and Scheduled Tribe certificate for seamless scholarship disbursement.'**
  String get verifyAadhaarSTCert;

  /// No description provided for @aadhaarIdentityVerification.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Identity Verification'**
  String get aadhaarIdentityVerification;

  /// No description provided for @tapToLinkDigilocker.
  ///
  /// In en, this message translates to:
  /// **'Tap to link with DigiLocker'**
  String get tapToLinkDigilocker;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @connectedViaDigilocker.
  ///
  /// In en, this message translates to:
  /// **'Connected via DigiLocker'**
  String get connectedViaDigilocker;

  /// No description provided for @actionRequired.
  ///
  /// In en, this message translates to:
  /// **'Action Required'**
  String get actionRequired;

  /// No description provided for @stCasteCertificate.
  ///
  /// In en, this message translates to:
  /// **'ST Caste Certificate'**
  String get stCasteCertificate;

  /// No description provided for @verifyViaDigilockerStatePortal.
  ///
  /// In en, this message translates to:
  /// **'Verify via DigiLocker / State Portal'**
  String get verifyViaDigilockerStatePortal;

  /// No description provided for @communityTribe.
  ///
  /// In en, this message translates to:
  /// **'Community / Tribe'**
  String get communityTribe;

  /// No description provided for @santhalRecognizedST.
  ///
  /// In en, this message translates to:
  /// **'Santhal (Recognized ST)'**
  String get santhalRecognizedST;

  /// No description provided for @issuingState.
  ///
  /// In en, this message translates to:
  /// **'Issuing State'**
  String get issuingState;

  /// No description provided for @jharkhandDeptOfTW.
  ///
  /// In en, this message translates to:
  /// **'Jharkhand (Dept. of TW)'**
  String get jharkhandDeptOfTW;

  /// No description provided for @applicationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Applications'**
  String get applicationsTitle;

  /// No description provided for @trackManageScholarships.
  ///
  /// In en, this message translates to:
  /// **'Track & manage your scholarships'**
  String get trackManageScholarships;

  /// No description provided for @newApplication.
  ///
  /// In en, this message translates to:
  /// **'New Application'**
  String get newApplication;

  /// No description provided for @startApplyingForNew.
  ///
  /// In en, this message translates to:
  /// **'Start applying for a new scholarship scheme'**
  String get startApplyingForNew;

  /// No description provided for @myApplications.
  ///
  /// In en, this message translates to:
  /// **'My Applications'**
  String get myApplications;

  /// No description provided for @activeCount.
  ///
  /// In en, this message translates to:
  /// **'2 Active'**
  String get activeCount;

  /// No description provided for @updatedToday.
  ///
  /// In en, this message translates to:
  /// **'Updated today'**
  String get updatedToday;

  /// No description provided for @postMatricScholar.
  ///
  /// In en, this message translates to:
  /// **'Post-Matric Scholar'**
  String get postMatricScholar;

  /// No description provided for @ay202425MotaScheme.
  ///
  /// In en, this message translates to:
  /// **'AY 2024–25 • MoTA Scheme'**
  String get ay202425MotaScheme;

  /// No description provided for @stepSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get stepSubmitted;

  /// No description provided for @stepVerification.
  ///
  /// In en, this message translates to:
  /// **'Verification'**
  String get stepVerification;

  /// No description provided for @stepSanction.
  ///
  /// In en, this message translates to:
  /// **'Sanction'**
  String get stepSanction;

  /// No description provided for @stepPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get stepPayment;

  /// No description provided for @applicationId.
  ///
  /// In en, this message translates to:
  /// **'Application ID'**
  String get applicationId;

  /// No description provided for @submittedOn.
  ///
  /// In en, this message translates to:
  /// **'Submitted on'**
  String get submittedOn;

  /// No description provided for @viewApplicationDetails.
  ///
  /// In en, this message translates to:
  /// **'View Application Details'**
  String get viewApplicationDetails;

  /// No description provided for @ay202425HigherEd.
  ///
  /// In en, this message translates to:
  /// **'AY 2024–25 • Higher Education'**
  String get ay202425HigherEd;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @pausedAtStep3.
  ///
  /// In en, this message translates to:
  /// **'Paused at Step 3 of 4: Course Details'**
  String get pausedAtStep3;

  /// No description provided for @infoSavedSafely.
  ///
  /// In en, this message translates to:
  /// **'Your entered information is saved safely.'**
  String get infoSavedSafely;

  /// No description provided for @continueApplication.
  ///
  /// In en, this message translates to:
  /// **'Continue Application'**
  String get continueApplication;

  /// No description provided for @needHelpWithApplication.
  ///
  /// In en, this message translates to:
  /// **'Need help with your application?'**
  String get needHelpWithApplication;

  /// No description provided for @askJagoVoiceHelp.
  ///
  /// In en, this message translates to:
  /// **'Ask JAGO for voice help'**
  String get askJagoVoiceHelp;

  /// No description provided for @tapToSpeakLocalLang.
  ///
  /// In en, this message translates to:
  /// **'Tap to speak in your local language'**
  String get tapToSpeakLocalLang;

  /// No description provided for @chooseScholarship.
  ///
  /// In en, this message translates to:
  /// **'Choose Scholarship'**
  String get chooseScholarship;

  /// No description provided for @selectScholarshipScheme.
  ///
  /// In en, this message translates to:
  /// **'Select a scholarship scheme to continue'**
  String get selectScholarshipScheme;

  /// No description provided for @forClass9And10.
  ///
  /// In en, this message translates to:
  /// **'For Class 9 and 10 students'**
  String get forClass9And10;

  /// No description provided for @forClass11And12.
  ///
  /// In en, this message translates to:
  /// **'For Class 11, 12, Degree & Diploma'**
  String get forClass11And12;

  /// No description provided for @forPremierInstitutes.
  ///
  /// In en, this message translates to:
  /// **'For premier institutes (IITs, NITs, IIMs)'**
  String get forPremierInstitutes;

  /// No description provided for @forMphilPhd.
  ///
  /// In en, this message translates to:
  /// **'For M.Phil and Ph.D. scholars'**
  String get forMphilPhd;

  /// No description provided for @forPostgradAbroad.
  ///
  /// In en, this message translates to:
  /// **'For postgraduate studies abroad'**
  String get forPostgradAbroad;

  /// No description provided for @keyEligibility.
  ///
  /// In en, this message translates to:
  /// **'Key Eligibility'**
  String get keyEligibility;

  /// No description provided for @education.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get education;

  /// No description provided for @postMatricHigherEd.
  ///
  /// In en, this message translates to:
  /// **'Post-Matric / Higher Education'**
  String get postMatricHigherEd;

  /// No description provided for @familyIncome.
  ///
  /// In en, this message translates to:
  /// **'Family Income'**
  String get familyIncome;

  /// No description provided for @withinRequiredLimit.
  ///
  /// In en, this message translates to:
  /// **'Within required limit'**
  String get withinRequiredLimit;

  /// No description provided for @stStatus.
  ///
  /// In en, this message translates to:
  /// **'ST Status'**
  String get stStatus;

  /// No description provided for @statusVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get statusVerified;

  /// No description provided for @institution.
  ///
  /// In en, this message translates to:
  /// **'Institution'**
  String get institution;

  /// No description provided for @eligible.
  ///
  /// In en, this message translates to:
  /// **'Eligible'**
  String get eligible;

  /// No description provided for @applicationDeadline.
  ///
  /// In en, this message translates to:
  /// **'Application Deadline'**
  String get applicationDeadline;

  /// No description provided for @october31.
  ///
  /// In en, this message translates to:
  /// **'31 October 2024'**
  String get october31;

  /// No description provided for @startApplication.
  ///
  /// In en, this message translates to:
  /// **'Start Application'**
  String get startApplication;

  /// No description provided for @appliedScholarshipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Applied Scholarships'**
  String get appliedScholarshipsTitle;

  /// No description provided for @confirmedCount.
  ///
  /// In en, this message translates to:
  /// **'6 Confirmed'**
  String get confirmedCount;

  /// No description provided for @yourInformation.
  ///
  /// In en, this message translates to:
  /// **'Your Information'**
  String get yourInformation;

  /// No description provided for @prefilledFromPassport.
  ///
  /// In en, this message translates to:
  /// **'Pre-filled from your official Scholar Digital Passport'**
  String get prefilledFromPassport;

  /// No description provided for @verifiedCredentialsLedger.
  ///
  /// In en, this message translates to:
  /// **'Verified Credentials Ledger'**
  String get verifiedCredentialsLedger;

  /// No description provided for @activeSync.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE SYNC'**
  String get activeSync;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'NAME'**
  String get nameLabel;

  /// No description provided for @educationLabel.
  ///
  /// In en, this message translates to:
  /// **'EDUCATION'**
  String get educationLabel;

  /// No description provided for @institutionLabel.
  ///
  /// In en, this message translates to:
  /// **'INSTITUTION'**
  String get institutionLabel;

  /// No description provided for @familyIncomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Family Income'**
  String get familyIncomeLabel;

  /// No description provided for @withinLimit.
  ///
  /// In en, this message translates to:
  /// **'(Within Limit)'**
  String get withinLimit;

  /// No description provided for @domicileLabel.
  ///
  /// In en, this message translates to:
  /// **'Domicile'**
  String get domicileLabel;

  /// No description provided for @stStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'ST STATUS'**
  String get stStatusLabel;

  /// No description provided for @scheduledTribe.
  ///
  /// In en, this message translates to:
  /// **'(Scheduled Tribe)'**
  String get scheduledTribe;

  /// No description provided for @verifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verifiedBadge;

  /// No description provided for @documentsHeading.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsHeading;

  /// No description provided for @requiredForApplication.
  ///
  /// In en, this message translates to:
  /// **'Required for your application'**
  String get requiredForApplication;

  /// No description provided for @fourDocuments.
  ///
  /// In en, this message translates to:
  /// **'4 Documents'**
  String get fourDocuments;

  /// No description provided for @scholarDigiVaultRecord.
  ///
  /// In en, this message translates to:
  /// **'Scholar DigiVault Record'**
  String get scholarDigiVaultRecord;

  /// No description provided for @twoOfFourReady.
  ///
  /// In en, this message translates to:
  /// **'2 OF 4 READY'**
  String get twoOfFourReady;

  /// No description provided for @stCertificate.
  ///
  /// In en, this message translates to:
  /// **'ST Certificate'**
  String get stCertificate;

  /// No description provided for @verifiedFromDigiVault.
  ///
  /// In en, this message translates to:
  /// **'Verified • From DigiVault'**
  String get verifiedFromDigiVault;

  /// No description provided for @incomeCertificate.
  ///
  /// In en, this message translates to:
  /// **'Income Certificate'**
  String get incomeCertificate;

  /// No description provided for @recentMarksheet.
  ///
  /// In en, this message translates to:
  /// **'Recent Marksheet'**
  String get recentMarksheet;

  /// No description provided for @requiredNotYetLinked.
  ///
  /// In en, this message translates to:
  /// **'Required • Not yet linked'**
  String get requiredNotYetLinked;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// No description provided for @selectSource.
  ///
  /// In en, this message translates to:
  /// **'SELECT SOURCE'**
  String get selectSource;

  /// No description provided for @digilockerSource.
  ///
  /// In en, this message translates to:
  /// **'DigiLocker'**
  String get digilockerSource;

  /// No description provided for @digilockerDesc.
  ///
  /// In en, this message translates to:
  /// **'Fetch an official document'**
  String get digilockerDesc;

  /// No description provided for @digivaultSource.
  ///
  /// In en, this message translates to:
  /// **'DigiVault'**
  String get digivaultSource;

  /// No description provided for @digivaultDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose an existing saved document'**
  String get digivaultDesc;

  /// No description provided for @uploadSource.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get uploadSource;

  /// No description provided for @uploadDesc.
  ///
  /// In en, this message translates to:
  /// **'Add a document from the phone'**
  String get uploadDesc;

  /// No description provided for @institutionVerificationCert.
  ///
  /// In en, this message translates to:
  /// **'Institution Verification Certificate'**
  String get institutionVerificationCert;

  /// No description provided for @requiredAvailableInDigivault.
  ///
  /// In en, this message translates to:
  /// **'Required • Available in DigiVault'**
  String get requiredAvailableInDigivault;

  /// No description provided for @finalVerification.
  ///
  /// In en, this message translates to:
  /// **'FINAL VERIFICATION'**
  String get finalVerification;

  /// No description provided for @motaAy2425.
  ///
  /// In en, this message translates to:
  /// **'Ministry of Tribal Affairs • AY 2024–25'**
  String get motaAy2425;

  /// No description provided for @applicationReadiness.
  ///
  /// In en, this message translates to:
  /// **'Application Readiness'**
  String get applicationReadiness;

  /// No description provided for @fourOfFourCompleted.
  ///
  /// In en, this message translates to:
  /// **'4 of 4 Completed'**
  String get fourOfFourCompleted;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @rahulGavitStCategory.
  ///
  /// In en, this message translates to:
  /// **'Rahul Gavit • ST Category'**
  String get rahulGavitStCategory;

  /// No description provided for @educationAndInstitution.
  ///
  /// In en, this message translates to:
  /// **'Education & Institution'**
  String get educationAndInstitution;

  /// No description provided for @govtTribalSchool.
  ///
  /// In en, this message translates to:
  /// **'Govt. Tribal Higher Secondary School'**
  String get govtTribalSchool;

  /// No description provided for @documentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsLabel;

  /// No description provided for @fourRequiredDocs.
  ///
  /// In en, this message translates to:
  /// **'4 required documents'**
  String get fourRequiredDocs;

  /// No description provided for @bankDbt.
  ///
  /// In en, this message translates to:
  /// **'Bank / DBT'**
  String get bankDbt;

  /// No description provided for @aadhaarSeeded.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar seeded'**
  String get aadhaarSeeded;

  /// No description provided for @readyBadge.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get readyBadge;

  /// No description provided for @confirmationText.
  ///
  /// In en, this message translates to:
  /// **'I confirm that the information provided is correct and matches all official tribal records.'**
  String get confirmationText;

  /// No description provided for @submitApplication.
  ///
  /// In en, this message translates to:
  /// **'Submit Application'**
  String get submitApplication;

  /// No description provided for @dbtEnabledUnderPfms.
  ///
  /// In en, this message translates to:
  /// **'Direct Benefit Transfer (DBT) enabled under PFMS'**
  String get dbtEnabledUnderPfms;

  /// No description provided for @applicationSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Application Submitted'**
  String get applicationSubmittedTitle;

  /// No description provided for @applicationSubmittedDesc.
  ///
  /// In en, this message translates to:
  /// **'Your scholarship application has been successfully submitted to the Ministry of Tribal Affairs.'**
  String get applicationSubmittedDesc;

  /// No description provided for @scholarshipLabel.
  ///
  /// In en, this message translates to:
  /// **'Scholarship'**
  String get scholarshipLabel;

  /// No description provided for @ay202425Pill.
  ///
  /// In en, this message translates to:
  /// **'AY 2024–25'**
  String get ay202425Pill;

  /// No description provided for @copyBtn.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyBtn;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @submittedStatusPill.
  ///
  /// In en, this message translates to:
  /// **'SUBMITTED'**
  String get submittedStatusPill;

  /// No description provided for @submittedOnLabel.
  ///
  /// In en, this message translates to:
  /// **'Submitted On'**
  String get submittedOnLabel;

  /// No description provided for @todayTime.
  ///
  /// In en, this message translates to:
  /// **'Today, 10:45 AM'**
  String get todayTime;

  /// No description provided for @viewApplicationBtn.
  ///
  /// In en, this message translates to:
  /// **'View Application'**
  String get viewApplicationBtn;

  /// No description provided for @doneBtn.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get doneBtn;

  /// No description provided for @motaGovIndiaFooter.
  ///
  /// In en, this message translates to:
  /// **'MINISTRY OF TRIBAL AFFAIRS • GOVERNMENT OF INDIA'**
  String get motaGovIndiaFooter;

  /// No description provided for @applicationDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Application Details'**
  String get applicationDetailsTitle;

  /// No description provided for @schemeLabel.
  ///
  /// In en, this message translates to:
  /// **'SCHEME'**
  String get schemeLabel;

  /// No description provided for @idLabel.
  ///
  /// In en, this message translates to:
  /// **'ID'**
  String get idLabel;

  /// No description provided for @documentChecking.
  ///
  /// In en, this message translates to:
  /// **'DOCUMENT CHECKING'**
  String get documentChecking;

  /// No description provided for @applicationProgress.
  ///
  /// In en, this message translates to:
  /// **'Application Progress'**
  String get applicationProgress;

  /// No description provided for @step3Of7.
  ///
  /// In en, this message translates to:
  /// **'STEP 3 OF 7'**
  String get step3Of7;

  /// No description provided for @whereIsMyApplication.
  ///
  /// In en, this message translates to:
  /// **'Where is my application?'**
  String get whereIsMyApplication;

  /// No description provided for @statusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get statusSubmitted;

  /// No description provided for @statusInstituteCheck.
  ///
  /// In en, this message translates to:
  /// **'Institute Check'**
  String get statusInstituteCheck;

  /// No description provided for @statusDocumentCheck.
  ///
  /// In en, this message translates to:
  /// **'Document Check'**
  String get statusDocumentCheck;

  /// No description provided for @checkingYourDocuments.
  ///
  /// In en, this message translates to:
  /// **'Checking your documents'**
  String get checkingYourDocuments;

  /// No description provided for @statusFinalCheck.
  ///
  /// In en, this message translates to:
  /// **'Final Check'**
  String get statusFinalCheck;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusDbtMandate.
  ///
  /// In en, this message translates to:
  /// **'DBT Mandate'**
  String get statusDbtMandate;

  /// No description provided for @statusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get statusPaid;

  /// No description provided for @applicationHealthTitle.
  ///
  /// In en, this message translates to:
  /// **'Application Health'**
  String get applicationHealthTitle;

  /// No description provided for @isEverythingReady.
  ///
  /// In en, this message translates to:
  /// **'Is everything ready?'**
  String get isEverythingReady;

  /// No description provided for @fourOfFive.
  ///
  /// In en, this message translates to:
  /// **'4 / 5'**
  String get fourOfFive;

  /// No description provided for @healthReady.
  ///
  /// In en, this message translates to:
  /// **'READY'**
  String get healthReady;

  /// No description provided for @healthPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get healthPersonal;

  /// No description provided for @healthStStatus.
  ///
  /// In en, this message translates to:
  /// **'ST Status'**
  String get healthStStatus;

  /// No description provided for @healthEducation.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get healthEducation;

  /// No description provided for @healthInstitution.
  ///
  /// In en, this message translates to:
  /// **'Institution'**
  String get healthInstitution;

  /// No description provided for @healthDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get healthDocuments;

  /// No description provided for @actionNeededTitle.
  ///
  /// In en, this message translates to:
  /// **'Action Needed'**
  String get actionNeededTitle;

  /// No description provided for @whatDoINeedToFix.
  ///
  /// In en, this message translates to:
  /// **'What do I need to fix?'**
  String get whatDoINeedToFix;

  /// No description provided for @incomeCertFix.
  ///
  /// In en, this message translates to:
  /// **'Income Certificate'**
  String get incomeCertFix;

  /// No description provided for @needsCorrection.
  ///
  /// In en, this message translates to:
  /// **'Needs correction'**
  String get needsCorrection;

  /// No description provided for @fixBtn.
  ///
  /// In en, this message translates to:
  /// **'Fix'**
  String get fixBtn;

  /// No description provided for @documentsSummary.
  ///
  /// In en, this message translates to:
  /// **'4 ready · 1 need...'**
  String get documentsSummary;

  /// No description provided for @paymentTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentTitle;

  /// No description provided for @notPaidYet.
  ///
  /// In en, this message translates to:
  /// **'Not paid yet'**
  String get notPaidYet;

  /// No description provided for @motaUnifiedPortal.
  ///
  /// In en, this message translates to:
  /// **'MOTA UNIFIED PORTAL'**
  String get motaUnifiedPortal;

  /// No description provided for @documentVerification.
  ///
  /// In en, this message translates to:
  /// **'DOCUMENT VERIFICATION'**
  String get documentVerification;

  /// No description provided for @needsCorrectionBadge.
  ///
  /// In en, this message translates to:
  /// **'NEEDS CORRECTION'**
  String get needsCorrectionBadge;

  /// No description provided for @incomeCertificateFy.
  ///
  /// In en, this message translates to:
  /// **'Income Certificate\n(FY 2024–25)'**
  String get incomeCertificateFy;

  /// No description provided for @whatIsWrong.
  ///
  /// In en, this message translates to:
  /// **'WHAT IS WRONG?'**
  String get whatIsWrong;

  /// No description provided for @nameMismatchError.
  ///
  /// In en, this message translates to:
  /// **'Name does not match the application information.'**
  String get nameMismatchError;

  /// No description provided for @whatToDo.
  ///
  /// In en, this message translates to:
  /// **'WHAT TO DO'**
  String get whatToDo;

  /// No description provided for @uploadCorrectedCert.
  ///
  /// In en, this message translates to:
  /// **'Upload a corrected income certificate.'**
  String get uploadCorrectedCert;

  /// No description provided for @uploadAgainBtn.
  ///
  /// In en, this message translates to:
  /// **'Upload Again'**
  String get uploadAgainBtn;

  /// No description provided for @askJagoBtn.
  ///
  /// In en, this message translates to:
  /// **'Ask JAGO'**
  String get askJagoBtn;

  /// No description provided for @documentUploadMta.
  ///
  /// In en, this message translates to:
  /// **'DOCUMENT UPLOAD • MTA PORTAL'**
  String get documentUploadMta;

  /// No description provided for @incomeCertificateTitle.
  ///
  /// In en, this message translates to:
  /// **'Income Certificate'**
  String get incomeCertificateTitle;

  /// No description provided for @chooseLinkValidCert.
  ///
  /// In en, this message translates to:
  /// **'Choose and link your valid income certificate.'**
  String get chooseLinkValidCert;

  /// No description provided for @chooseDocSource.
  ///
  /// In en, this message translates to:
  /// **'CHOOSE DOCUMENT SOURCE'**
  String get chooseDocSource;

  /// No description provided for @digilockerFetchVerified.
  ///
  /// In en, this message translates to:
  /// **'Fetch verified digital document'**
  String get digilockerFetchVerified;

  /// No description provided for @digivaultChooseSaved.
  ///
  /// In en, this message translates to:
  /// **'Choose a saved verified document'**
  String get digivaultChooseSaved;

  /// No description provided for @uploadFromPhone.
  ///
  /// In en, this message translates to:
  /// **'Upload from Phone'**
  String get uploadFromPhone;

  /// No description provided for @uploadPhoneDesc.
  ///
  /// In en, this message translates to:
  /// **'PDF, JPG or PNG file • Option to take photo'**
  String get uploadPhoneDesc;

  /// No description provided for @selectedBtn.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selectedBtn;

  /// No description provided for @selectedDocumentLabel.
  ///
  /// In en, this message translates to:
  /// **'SELECTED DOCUMENT'**
  String get selectedDocumentLabel;

  /// No description provided for @verifiedBadgeGreen.
  ///
  /// In en, this message translates to:
  /// **'VERIFIED'**
  String get verifiedBadgeGreen;

  /// No description provided for @annualFamilyIncome.
  ///
  /// In en, this message translates to:
  /// **'Annual Family Income'**
  String get annualFamilyIncome;

  /// No description provided for @fromDigivault.
  ///
  /// In en, this message translates to:
  /// **'From DigiVault'**
  String get fromDigivault;

  /// No description provided for @changeBtn.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get changeBtn;

  /// No description provided for @continueArrowBtn.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueArrowBtn;

  /// No description provided for @verifiedDocsLinkDesc.
  ///
  /// In en, this message translates to:
  /// **'Verified documents link directly to your scholarship application.'**
  String get verifiedDocsLinkDesc;

  /// No description provided for @applicationRefLabel.
  ///
  /// In en, this message translates to:
  /// **'APPLICATION REF'**
  String get applicationRefLabel;

  /// No description provided for @eLockerSyncBadge.
  ///
  /// In en, this message translates to:
  /// **'e-Locker Sync'**
  String get eLockerSyncBadge;

  /// No description provided for @stateRevenueRegistry.
  ///
  /// In en, this message translates to:
  /// **'State Revenue & Land Registry • Issued 2024'**
  String get stateRevenueRegistry;

  /// No description provided for @statusCheckingBadge.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get statusCheckingBadge;

  /// No description provided for @statusUploadedTitle.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get statusUploadedTitle;

  /// No description provided for @statusUploadedDesc.
  ///
  /// In en, this message translates to:
  /// **'Document securely received'**
  String get statusUploadedDesc;

  /// No description provided for @statusCheckingTitle.
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get statusCheckingTitle;

  /// No description provided for @statusCheckingDesc.
  ///
  /// In en, this message translates to:
  /// **'Automated seal & validity validation'**
  String get statusCheckingDesc;

  /// No description provided for @statusVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get statusVerifiedTitle;

  /// No description provided for @statusVerifiedDesc.
  ///
  /// In en, this message translates to:
  /// **'Ready for final dossier submission'**
  String get statusVerifiedDesc;

  /// No description provided for @documentBeingChecked.
  ///
  /// In en, this message translates to:
  /// **'Your document is being checked.'**
  String get documentBeingChecked;

  /// No description provided for @nationalTribalPortalFooter.
  ///
  /// In en, this message translates to:
  /// **'NATIONAL TRIBAL SCHOLARSHIP PORTAL • DIRECT BENEFIT TRANSFER'**
  String get nationalTribalPortalFooter;

  /// No description provided for @applicationUnderVerificationMsg.
  ///
  /// In en, this message translates to:
  /// **'Application is under verification'**
  String get applicationUnderVerificationMsg;

  /// No description provided for @newApplicationTitle.
  ///
  /// In en, this message translates to:
  /// **'New Application'**
  String get newApplicationTitle;

  /// No description provided for @backToApplications.
  ///
  /// In en, this message translates to:
  /// **'Back to Applications'**
  String get backToApplications;

  /// No description provided for @checkScholarshipStatus.
  ///
  /// In en, this message translates to:
  /// **'Check Scholarship Status'**
  String get checkScholarshipStatus;

  /// No description provided for @verifyingActiveScholarships.
  ///
  /// In en, this message translates to:
  /// **'Verifying active scholarships for Academic Year 2024–25.'**
  String get verifyingActiveScholarships;

  /// No description provided for @underVerificationBadge.
  ///
  /// In en, this message translates to:
  /// **'UNDER VERIFICATION'**
  String get underVerificationBadge;

  /// No description provided for @academicYearLabel.
  ///
  /// In en, this message translates to:
  /// **'Academic Year: AY 2024–25'**
  String get academicYearLabel;

  /// No description provided for @applicationIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Application ID: #MOTA-2024-88412'**
  String get applicationIdLabel;

  /// No description provided for @currentStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Status'**
  String get currentStatusLabel;

  /// No description provided for @underVerificationStatus.
  ///
  /// In en, this message translates to:
  /// **'Under Verification'**
  String get underVerificationStatus;

  /// No description provided for @alreadyHaveAppTitle.
  ///
  /// In en, this message translates to:
  /// **'You already have a scholarship application in progress.'**
  String get alreadyHaveAppTitle;

  /// No description provided for @alreadyHaveAppDesc.
  ///
  /// In en, this message translates to:
  /// **'A student can receive only one scholarship at a time under Ministry guidelines.'**
  String get alreadyHaveAppDesc;

  /// No description provided for @backBtn.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backBtn;

  /// No description provided for @askJagoTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask JAGO'**
  String get askJagoTitle;

  /// No description provided for @askJagoDesc.
  ///
  /// In en, this message translates to:
  /// **'TRIBAL VOICE ASSISTANT'**
  String get askJagoDesc;

  /// No description provided for @bolKeJaaneinBtn.
  ///
  /// In en, this message translates to:
  /// **'Bol Ke Jaanein'**
  String get bolKeJaaneinBtn;

  /// No description provided for @govtOfIndia.
  ///
  /// In en, this message translates to:
  /// **'Government of India'**
  String get govtOfIndia;

  /// No description provided for @verifyYourIdentity.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Identity'**
  String get verifyYourIdentity;

  /// No description provided for @govIndiaVerification.
  ///
  /// In en, this message translates to:
  /// **'Government of India Verification'**
  String get govIndiaVerification;

  /// No description provided for @verifyThroughDigilocker.
  ///
  /// In en, this message translates to:
  /// **'Verify through\nDigiLocker'**
  String get verifyThroughDigilocker;

  /// No description provided for @verifyAction.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyAction;

  /// No description provided for @fetchCertDigilocker.
  ///
  /// In en, this message translates to:
  /// **'Fetch your official Scheduled Tribe certificate securely from DigiLocker'**
  String get fetchCertDigilocker;

  /// No description provided for @stCasteCertificateTitle.
  ///
  /// In en, this message translates to:
  /// **'ST Caste Certificate'**
  String get stCasteCertificateTitle;

  /// No description provided for @digivaultStored.
  ///
  /// In en, this message translates to:
  /// **'DigiVault\nStored'**
  String get digivaultStored;

  /// No description provided for @certificateNo.
  ///
  /// In en, this message translates to:
  /// **'Certificate No.'**
  String get certificateNo;

  /// No description provided for @issuedAuthority.
  ///
  /// In en, this message translates to:
  /// **'Issued Authority'**
  String get issuedAuthority;

  /// No description provided for @createProfile.
  ///
  /// In en, this message translates to:
  /// **'Create Profile'**
  String get createProfile;

  /// No description provided for @yourDetails.
  ///
  /// In en, this message translates to:
  /// **'Your Details'**
  String get yourDetails;

  /// No description provided for @verifyProfileInfo.
  ///
  /// In en, this message translates to:
  /// **'Verify and complete your profile information'**
  String get verifyProfileInfo;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @enterEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter email address'**
  String get enterEmailAddress;

  /// No description provided for @stateTitle.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get stateTitle;

  /// No description provided for @districtTitle.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get districtTitle;

  /// No description provided for @documentProvisioning.
  ///
  /// In en, this message translates to:
  /// **'Document Provisioning'**
  String get documentProvisioning;

  /// No description provided for @nationalTribalScholarshipPortal.
  ///
  /// In en, this message translates to:
  /// **'NATIONAL TRIBAL SCHOLARSHIP PORTAL'**
  String get nationalTribalScholarshipPortal;

  /// No description provided for @addDocuments.
  ///
  /// In en, this message translates to:
  /// **'Add Documents'**
  String get addDocuments;

  /// No description provided for @collectAndStoreDocs.
  ///
  /// In en, this message translates to:
  /// **'Collect and store your scholarship documents in one place.'**
  String get collectAndStoreDocs;

  /// No description provided for @selectDocument.
  ///
  /// In en, this message translates to:
  /// **'Select Document'**
  String get selectDocument;

  /// No description provided for @targetDocument.
  ///
  /// In en, this message translates to:
  /// **'TARGET DOCUMENT'**
  String get targetDocument;

  /// No description provided for @selectTrustedMethod.
  ///
  /// In en, this message translates to:
  /// **'Select a trusted method to import this credential:'**
  String get selectTrustedMethod;

  /// No description provided for @digilockerPreferred.
  ///
  /// In en, this message translates to:
  /// **'DigiLocker'**
  String get digilockerPreferred;

  /// No description provided for @preferred.
  ///
  /// In en, this message translates to:
  /// **'Preferred'**
  String get preferred;

  /// No description provided for @fetchOfficialRecord.
  ///
  /// In en, this message translates to:
  /// **'Fetch official record'**
  String get fetchOfficialRecord;

  /// No description provided for @uploadPhoneFile.
  ///
  /// In en, this message translates to:
  /// **'Phone file or photo'**
  String get uploadPhoneFile;

  /// No description provided for @uploadedDocuments.
  ///
  /// In en, this message translates to:
  /// **'Uploaded Documents'**
  String get uploadedDocuments;

  /// No description provided for @allVerified.
  ///
  /// In en, this message translates to:
  /// **'ALL VERIFIED'**
  String get allVerified;

  /// No description provided for @readyLabel.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get readyLabel;

  /// No description provided for @storeInDigiVault.
  ///
  /// In en, this message translates to:
  /// **'Store in DigiVault'**
  String get storeInDigiVault;

  /// No description provided for @nextButton.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextButton;

  /// No description provided for @docDeclaration.
  ///
  /// In en, this message translates to:
  /// **'Declaration'**
  String get docDeclaration;

  /// No description provided for @docBonafide.
  ///
  /// In en, this message translates to:
  /// **'Bonafide Certificate'**
  String get docBonafide;

  /// No description provided for @docDomicileAndNationality.
  ///
  /// In en, this message translates to:
  /// **'Domicile and Nationality'**
  String get docDomicileAndNationality;

  /// No description provided for @docRationCard.
  ///
  /// In en, this message translates to:
  /// **'Ration Card'**
  String get docRationCard;

  /// No description provided for @motaStScholarship.
  ///
  /// In en, this message translates to:
  /// **'MOTA ST SCHOLARSHIP'**
  String get motaStScholarship;

  /// No description provided for @motaRegisteredScholar.
  ///
  /// In en, this message translates to:
  /// **'MOTA REGISTERED SCHOLAR'**
  String get motaRegisteredScholar;

  /// No description provided for @profileInformation.
  ///
  /// In en, this message translates to:
  /// **'Profile Information'**
  String get profileInformation;

  /// No description provided for @verifiedViaDigiLocker.
  ///
  /// In en, this message translates to:
  /// **'Verified via DigiLocker & State Portal'**
  String get verifiedViaDigiLocker;

  /// No description provided for @certified100.
  ///
  /// In en, this message translates to:
  /// **'100% Certified'**
  String get certified100;

  /// No description provided for @familyScholarship.
  ///
  /// In en, this message translates to:
  /// **'Family Scholarship'**
  String get familyScholarship;

  /// No description provided for @familyScholarshipDesc.
  ///
  /// In en, this message translates to:
  /// **'View scholarships in your family'**
  String get familyScholarshipDesc;

  /// No description provided for @trustVerification.
  ///
  /// In en, this message translates to:
  /// **'Trust & Verification'**
  String get trustVerification;

  /// No description provided for @trustVerificationDesc.
  ///
  /// In en, this message translates to:
  /// **'View verification status'**
  String get trustVerificationDesc;

  /// No description provided for @notificationsSettings.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSettings;

  /// No description provided for @notificationsSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Scholarship alerts and updates'**
  String get notificationsSettingsDesc;

  /// No description provided for @settingsLabel.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsLabel;

  /// No description provided for @settingsDesc.
  ///
  /// In en, this message translates to:
  /// **'App preferences'**
  String get settingsDesc;

  /// No description provided for @ministryOfTribalAffairs.
  ///
  /// In en, this message translates to:
  /// **'MINISTRY OF TRIBAL AFFAIRS • GOVT OF INDIA'**
  String get ministryOfTribalAffairs;

  /// No description provided for @class12Text.
  ///
  /// In en, this message translates to:
  /// **'Class 12 (Higher Secondary)'**
  String get class12Text;

  /// No description provided for @backToProfile.
  ///
  /// In en, this message translates to:
  /// **'Back to Profile'**
  String get backToProfile;

  /// No description provided for @rationIdLabel.
  ///
  /// In en, this message translates to:
  /// **'RATION ID: MH-NDB-4921'**
  String get rationIdLabel;

  /// No description provided for @householdEntitlementLedger.
  ///
  /// In en, this message translates to:
  /// **'HOUSEHOLD ENTITLEMENT LEDGER'**
  String get householdEntitlementLedger;

  /// No description provided for @fy2024_25.
  ///
  /// In en, this message translates to:
  /// **'FY 2024-25'**
  String get fy2024_25;

  /// No description provided for @totalDisbursed.
  ///
  /// In en, this message translates to:
  /// **'TOTAL DISBURSED'**
  String get totalDisbursed;

  /// No description provided for @directToLinkedAccounts.
  ///
  /// In en, this message translates to:
  /// **'Direct to linked accounts'**
  String get directToLinkedAccounts;

  /// No description provided for @pendingActions.
  ///
  /// In en, this message translates to:
  /// **'PENDING ACTIONS'**
  String get pendingActions;

  /// No description provided for @verificationUnderway.
  ///
  /// In en, this message translates to:
  /// **'Verification underway'**
  String get verificationUnderway;

  /// No description provided for @familyScholarshipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Family Scholarships'**
  String get familyScholarshipsTitle;

  /// No description provided for @familyScholarshipsDesc.
  ///
  /// In en, this message translates to:
  /// **'Scholarships linked to your family ration record'**
  String get familyScholarshipsDesc;

  /// No description provided for @members4.
  ///
  /// In en, this message translates to:
  /// **'4 MEMBERS'**
  String get members4;

  /// No description provided for @sisterLabel.
  ///
  /// In en, this message translates to:
  /// **'SISTER'**
  String get sisterLabel;

  /// No description provided for @selfLabel.
  ///
  /// In en, this message translates to:
  /// **'SELF'**
  String get selfLabel;

  /// No description provided for @brotherLabel.
  ///
  /// In en, this message translates to:
  /// **'BROTHER'**
  String get brotherLabel;

  /// No description provided for @receivingLabel.
  ///
  /// In en, this message translates to:
  /// **'RECEIVING'**
  String get receivingLabel;

  /// No description provided for @inProcessLabel.
  ///
  /// In en, this message translates to:
  /// **'IN PROCESS'**
  String get inProcessLabel;

  /// No description provided for @nationalOverseas.
  ///
  /// In en, this message translates to:
  /// **'National Overseas / Higher Education'**
  String get nationalOverseas;

  /// No description provided for @class10School.
  ///
  /// In en, this message translates to:
  /// **'Class 10 • Govt. Tribal High School'**
  String get class10School;

  /// No description provided for @class12School.
  ///
  /// In en, this message translates to:
  /// **'Class 12 • Govt. Tribal Higher Secondary'**
  String get class12School;

  /// No description provided for @undergrad1stYear.
  ///
  /// In en, this message translates to:
  /// **'Undergraduate 1st Year • Tribal University'**
  String get undergrad1stYear;

  /// No description provided for @annualSanction.
  ///
  /// In en, this message translates to:
  /// **'ANNUAL SANCTION'**
  String get annualSanction;

  /// No description provided for @currentStage.
  ///
  /// In en, this message translates to:
  /// **'CURRENT STAGE'**
  String get currentStage;

  /// No description provided for @verificationWithDistrictOfficer.
  ///
  /// In en, this message translates to:
  /// **'Verification with District Officer'**
  String get verificationWithDistrictOfficer;

  /// No description provided for @dataSyncedWithNationalPortal.
  ///
  /// In en, this message translates to:
  /// **'Data synced with National Tribal Scholarship Portal and State Civil Supplies Database.'**
  String get dataSyncedWithNationalPortal;

  /// No description provided for @ministryOfTribalAffairsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'MINISTRY OF TRIBAL AFFAIRS'**
  String get ministryOfTribalAffairsSubtitle;

  /// No description provided for @officialStudentRecord.
  ///
  /// In en, this message translates to:
  /// **'OFFICIAL STUDENT RECORD'**
  String get officialStudentRecord;

  /// No description provided for @verificationStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification Status'**
  String get verificationStatusTitle;

  /// No description provided for @verificationStatusDesc.
  ///
  /// In en, this message translates to:
  /// **'Official verification status of your scholarship profile credentials.'**
  String get verificationStatusDesc;

  /// No description provided for @identityLabel.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get identityLabel;

  /// No description provided for @stCertificateLabel.
  ///
  /// In en, this message translates to:
  /// **'ST Certificate'**
  String get stCertificateLabel;

  /// No description provided for @bankDbtLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank / DBT'**
  String get bankDbtLabel;

  /// No description provided for @verifiedCredentialsAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'Verified credentials are authenticated through national and state registries via DigiLocker.'**
  String get verifiedCredentialsAuthenticated;

  /// No description provided for @studentAlertsLabel.
  ///
  /// In en, this message translates to:
  /// **'STUDENT ALERTS'**
  String get studentAlertsLabel;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @recentUpdatesLabel.
  ///
  /// In en, this message translates to:
  /// **'RECENT UPDATES'**
  String get recentUpdatesLabel;

  /// No description provided for @notificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Important alerts and status updates for your scholarship applications.'**
  String get notificationsDesc;

  /// No description provided for @docNeedsCorrection.
  ///
  /// In en, this message translates to:
  /// **'Document needs correction'**
  String get docNeedsCorrection;

  /// No description provided for @docNeedsCorrectionDesc.
  ///
  /// In en, this message translates to:
  /// **'Your Income Certificate needs attention.'**
  String get docNeedsCorrectionDesc;

  /// No description provided for @fixIssue.
  ///
  /// In en, this message translates to:
  /// **'Fix Issue'**
  String get fixIssue;

  /// No description provided for @time2hAgo.
  ///
  /// In en, this message translates to:
  /// **'2h ago'**
  String get time2hAgo;

  /// No description provided for @scholarshipApplication.
  ///
  /// In en, this message translates to:
  /// **'Scholarship application'**
  String get scholarshipApplication;

  /// No description provided for @scholarshipAppDesc.
  ///
  /// In en, this message translates to:
  /// **'Your application status has changed.'**
  String get scholarshipAppDesc;

  /// No description provided for @applicationDetails.
  ///
  /// In en, this message translates to:
  /// **'Application Details'**
  String get applicationDetails;

  /// No description provided for @timeYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get timeYesterday;

  /// No description provided for @dbtVerificationRequire.
  ///
  /// In en, this message translates to:
  /// **'DBT verification require'**
  String get dbtVerificationRequire;

  /// No description provided for @dbtVerificationDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete DBT verification to receive payments.'**
  String get dbtVerificationDesc;

  /// No description provided for @dbtReadiness.
  ///
  /// In en, this message translates to:
  /// **'DBT Readiness'**
  String get dbtReadiness;

  /// No description provided for @time2DaysAgo.
  ///
  /// In en, this message translates to:
  /// **'2 days ago'**
  String get time2DaysAgo;

  /// No description provided for @scholarshipDeadline.
  ///
  /// In en, this message translates to:
  /// **'Scholarship deadline'**
  String get scholarshipDeadline;

  /// No description provided for @scholarshipDeadlineDesc.
  ///
  /// In en, this message translates to:
  /// **'Your scholarship application deadline is approaching.'**
  String get scholarshipDeadlineDesc;

  /// No description provided for @scholarshipDetails.
  ///
  /// In en, this message translates to:
  /// **'Scholarship Details'**
  String get scholarshipDetails;

  /// No description provided for @time3DaysAgo.
  ///
  /// In en, this message translates to:
  /// **'3 days ago'**
  String get time3DaysAgo;

  /// No description provided for @alertsTriggeredByPortal.
  ///
  /// In en, this message translates to:
  /// **'Alerts are automatically triggered by the National Tribal Scholarship Portal.'**
  String get alertsTriggeredByPortal;

  /// No description provided for @preferencesSupportLabel.
  ///
  /// In en, this message translates to:
  /// **'PREFERENCES & SUPPORT'**
  String get preferencesSupportLabel;

  /// No description provided for @settingsDescLong.
  ///
  /// In en, this message translates to:
  /// **'Manage your app language, notifications, and support.'**
  String get settingsDescLong;

  /// No description provided for @languageLabel.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// No description provided for @regionalDisplayPref.
  ///
  /// In en, this message translates to:
  /// **'Regional display preference'**
  String get regionalDisplayPref;

  /// No description provided for @privacyLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyLabel;

  /// No description provided for @dataPermissions.
  ///
  /// In en, this message translates to:
  /// **'Data & Permissions'**
  String get dataPermissions;

  /// No description provided for @helpSupportLabel.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpSupportLabel;

  /// No description provided for @askJagoFaqs.
  ///
  /// In en, this message translates to:
  /// **'Ask JAGO & FAQs'**
  String get askJagoFaqs;

  /// No description provided for @aboutLabel.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutLabel;

  /// No description provided for @unifiedPortal.
  ///
  /// In en, this message translates to:
  /// **'Unified Scholarship Portal'**
  String get unifiedPortal;

  /// No description provided for @sessionLabel.
  ///
  /// In en, this message translates to:
  /// **'SESSION'**
  String get sessionLabel;

  /// No description provided for @logOutLabel.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get logOutLabel;

  /// No description provided for @signOutSession.
  ///
  /// In en, this message translates to:
  /// **'Sign out of scholarship session'**
  String get signOutSession;

  /// No description provided for @securedPortal.
  ///
  /// In en, this message translates to:
  /// **'SECURED NATIONAL TRIBAL SCHOLARSHIP PORTAL'**
  String get securedPortal;

  /// No description provided for @motaGovIndia.
  ///
  /// In en, this message translates to:
  /// **'Ministry of Tribal Affairs • Government of India'**
  String get motaGovIndia;

  /// No description provided for @v240Mota.
  ///
  /// In en, this message translates to:
  /// **'v2.4.0 (MoTA)'**
  String get v240Mota;

  /// No description provided for @step2Of4ScholarVerification.
  ///
  /// In en, this message translates to:
  /// **'STEP 2 OF 4 • SCHOLAR VERIFICATION'**
  String get step2Of4ScholarVerification;

  /// No description provided for @yourInformationTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Information'**
  String get yourInformationTitle;

  /// No description provided for @completeYourInfoToContinue.
  ///
  /// In en, this message translates to:
  /// **'Complete your information to continue'**
  String get completeYourInfoToContinue;

  /// No description provided for @scholarProfileDetails.
  ///
  /// In en, this message translates to:
  /// **'Scholar Profile Details'**
  String get scholarProfileDetails;

  /// No description provided for @preFilledOfficialScholarInfo.
  ///
  /// In en, this message translates to:
  /// **'Pre-filled official scholar information from Digital Passport & DigiVault'**
  String get preFilledOfficialScholarInfo;

  /// No description provided for @scholarNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Scholar Name'**
  String get scholarNameLabel;

  /// No description provided for @dobLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dobLabel;

  /// No description provided for @genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get genderLabel;

  /// No description provided for @stTribeCommunityLabel.
  ///
  /// In en, this message translates to:
  /// **'ST Tribe Community'**
  String get stTribeCommunityLabel;

  /// No description provided for @stateDomicileLabel.
  ///
  /// In en, this message translates to:
  /// **'State Domicile'**
  String get stateDomicileLabel;

  /// No description provided for @priorQualificationLabel.
  ///
  /// In en, this message translates to:
  /// **'Prior Qualification'**
  String get priorQualificationLabel;

  /// No description provided for @qualifyingInstitutionLabel.
  ///
  /// In en, this message translates to:
  /// **'Qualifying Institution'**
  String get qualifyingInstitutionLabel;

  /// No description provided for @annualFamilyIncomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Annual Family Income'**
  String get annualFamilyIncomeLabel;

  /// No description provided for @requiredInformationLabel.
  ///
  /// In en, this message translates to:
  /// **'Required Information'**
  String get requiredInformationLabel;

  /// No description provided for @fillRemainingDetails.
  ///
  /// In en, this message translates to:
  /// **'Please fill in the remaining details for scholarship processing and DBT bank transfer'**
  String get fillRemainingDetails;

  /// No description provided for @mobileNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumberLabel;

  /// No description provided for @emailAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddressLabel;

  /// No description provided for @currentAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'Current Address'**
  String get currentAddressLabel;

  /// No description provided for @courseYearOfStudyLabel.
  ///
  /// In en, this message translates to:
  /// **'Course / Year of Study'**
  String get courseYearOfStudyLabel;

  /// No description provided for @bankDbtDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank & DBT Details (For Direct Benefit Transfer)'**
  String get bankDbtDetailsLabel;

  /// No description provided for @ensureAadhaarSeeded.
  ///
  /// In en, this message translates to:
  /// **'Ensure this bank account is Aadhaar-seeded for smooth DBT disbursal.'**
  String get ensureAadhaarSeeded;

  /// No description provided for @bankAccountNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank Account Number'**
  String get bankAccountNumberLabel;

  /// No description provided for @confirmBankAccountNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm Bank Account Number'**
  String get confirmBankAccountNumberLabel;

  /// No description provided for @ifscCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'IFSC Code'**
  String get ifscCodeLabel;

  /// No description provided for @bankNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Bank Name'**
  String get bankNameLabel;

  /// No description provided for @accountHolderNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Account Holder Name'**
  String get accountHolderNameLabel;

  /// No description provided for @mustMatchStudentName.
  ///
  /// In en, this message translates to:
  /// **'Must match student name exactly as verified above'**
  String get mustMatchStudentName;

  /// No description provided for @saveAndContinueLabel.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get saveAndContinueLabel;

  /// No description provided for @infoVerifiedUnderNationalTribal.
  ///
  /// In en, this message translates to:
  /// **'Information verified under National Tribal Digital Framework • Bank details protected by NPCI DBT protocols'**
  String get infoVerifiedUnderNationalTribal;

  /// No description provided for @autoDetectedLabel.
  ///
  /// In en, this message translates to:
  /// **'AUTO-DETECTED'**
  String get autoDetectedLabel;

  /// No description provided for @motaDirectMandate.
  ///
  /// In en, this message translates to:
  /// **'Ministry of Tribal Affairs Direct Mandate'**
  String get motaDirectMandate;

  /// No description provided for @dbtLinked.
  ///
  /// In en, this message translates to:
  /// **'DBT Linked'**
  String get dbtLinked;

  /// No description provided for @applicationIdShort.
  ///
  /// In en, this message translates to:
  /// **'APPLICATION #MOTA-24-08172'**
  String get applicationIdShort;

  /// No description provided for @onTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get onTrack;

  /// No description provided for @attestedByNodal.
  ///
  /// In en, this message translates to:
  /// **'Attested by District Nodal Officer · awaiting sanction'**
  String get attestedByNodal;

  /// No description provided for @stepApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied'**
  String get stepApplied;

  /// No description provided for @stepSchoolVerified.
  ///
  /// In en, this message translates to:
  /// **'School\nverified'**
  String get stepSchoolVerified;

  /// No description provided for @stepDistrictAttested.
  ///
  /// In en, this message translates to:
  /// **'District\nattested'**
  String get stepDistrictAttested;

  /// No description provided for @stepPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get stepPaid;

  /// No description provided for @doc.
  ///
  /// In en, this message translates to:
  /// **'doc'**
  String get doc;

  /// No description provided for @incomeCertIssue.
  ///
  /// In en, this message translates to:
  /// **'Income certificate\nneeds correction'**
  String get incomeCertIssue;

  /// No description provided for @fixDocument.
  ///
  /// In en, this message translates to:
  /// **'Fix document'**
  String get fixDocument;

  /// No description provided for @expectedAmount.
  ///
  /// In en, this message translates to:
  /// **'EXPECTED AMOUNT'**
  String get expectedAmount;

  /// No description provided for @sanctionInProgress.
  ///
  /// In en, this message translates to:
  /// **'Sanction in progress'**
  String get sanctionInProgress;

  /// No description provided for @viewBreakdown.
  ///
  /// In en, this message translates to:
  /// **'View breakdown'**
  String get viewBreakdown;

  /// No description provided for @seeMatchingTribalSchemes.
  ///
  /// In en, this message translates to:
  /// **'See matching tribal schemes'**
  String get seeMatchingTribalSchemes;

  /// No description provided for @dhritiMota.
  ///
  /// In en, this message translates to:
  /// **'DHRITI • MOTA'**
  String get dhritiMota;

  /// No description provided for @documentVerificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Document Verification'**
  String get documentVerificationTitle;

  /// No description provided for @verifyYourDocuments.
  ///
  /// In en, this message translates to:
  /// **'Verify Your Documents'**
  String get verifyYourDocuments;

  /// No description provided for @connectDigilockerDesc.
  ///
  /// In en, this message translates to:
  /// **'Connect with DigiLocker to securely verify your ST and income certificates.'**
  String get connectDigilockerDesc;

  /// No description provided for @stCertificateTitle.
  ///
  /// In en, this message translates to:
  /// **'ST Certificate'**
  String get stCertificateTitle;

  /// No description provided for @stCertificateDesc.
  ///
  /// In en, this message translates to:
  /// **'Required for ST category verification'**
  String get stCertificateDesc;

  /// No description provided for @notVerified.
  ///
  /// In en, this message translates to:
  /// **'NOT VERIFIED'**
  String get notVerified;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'VERIFIED'**
  String get verified;

  /// No description provided for @verifyWithDigilocker.
  ///
  /// In en, this message translates to:
  /// **'Verify with DigiLocker'**
  String get verifyWithDigilocker;

  /// No description provided for @incomeCertificateDesc.
  ///
  /// In en, this message translates to:
  /// **'Required for scholarship eligibility'**
  String get incomeCertificateDesc;

  /// No description provided for @directlyAuthenticatedInfo.
  ///
  /// In en, this message translates to:
  /// **'Directly authenticated via Government of India DigiLocker API'**
  String get directlyAuthenticatedInfo;

  /// No description provided for @reusedDocumentsInfo.
  ///
  /// In en, this message translates to:
  /// **'Your verified documents can be reused in DHRITI where permitted.'**
  String get reusedDocumentsInfo;

  /// No description provided for @protectedNspProtocol.
  ///
  /// In en, this message translates to:
  /// **'PROTECTED BY NATIONAL SCHOLARSHIP PORTAL (NSP) PROTOCOL'**
  String get protectedNspProtocol;

  /// No description provided for @uploadFromMobile.
  ///
  /// In en, this message translates to:
  /// **'Upload from Mobile Drive'**
  String get uploadFromMobile;

  /// No description provided for @fetchFromDigilocker.
  ///
  /// In en, this message translates to:
  /// **'Fetch from DigiLocker'**
  String get fetchFromDigilocker;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @chooseUploadSource.
  ///
  /// In en, this message translates to:
  /// **'Choose Upload Source'**
  String get chooseUploadSource;

  /// No description provided for @scholarIdentity.
  ///
  /// In en, this message translates to:
  /// **'Scholar Identity'**
  String get scholarIdentity;

  /// No description provided for @createYourProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Create Your Profile'**
  String get createYourProfileTitle;

  /// No description provided for @enterBasicDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter your basic details to continue.'**
  String get enterBasicDetails;

  /// No description provided for @eKycPrePopulated.
  ///
  /// In en, this message translates to:
  /// **'e-KYC Pre-Populated'**
  String get eKycPrePopulated;

  /// No description provided for @identityVerifiedDesc.
  ///
  /// In en, this message translates to:
  /// **'Identity verified via DigiLocker Tribal Scholar Registry. Verified fields are secured.'**
  String get identityVerifiedDesc;

  /// No description provided for @asInAadhaar.
  ///
  /// In en, this message translates to:
  /// **'As in Aadhaar / Caste Certificate'**
  String get asInAadhaar;

  /// No description provided for @autoFilledFromVerification.
  ///
  /// In en, this message translates to:
  /// **'Auto-filled from verification'**
  String get autoFilledFromVerification;

  /// No description provided for @stScheduledTribe.
  ///
  /// In en, this message translates to:
  /// **'ST (Scheduled Tribe)'**
  String get stScheduledTribe;

  /// No description provided for @verifiedViaOtp.
  ///
  /// In en, this message translates to:
  /// **'Verified via OTP'**
  String get verifiedViaOtp;

  /// No description provided for @verifyViaOtp.
  ///
  /// In en, this message translates to:
  /// **'Verify via OTP'**
  String get verifyViaOtp;

  /// No description provided for @forNotifications.
  ///
  /// In en, this message translates to:
  /// **'For notifications'**
  String get forNotifications;

  /// No description provided for @addressTitle.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressTitle;

  /// No description provided for @saveAndContinue.
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get saveAndContinue;

  /// No description provided for @personalizeExperienceDesc.
  ///
  /// In en, this message translates to:
  /// **'Your profile details help us personalize your DHRITI experience.'**
  String get personalizeExperienceDesc;

  /// No description provided for @enterOtpTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get enterOtpTitle;

  /// No description provided for @enterOtpDesc.
  ///
  /// In en, this message translates to:
  /// **'Please enter the 4-digit OTP sent to your device.'**
  String get enterOtpDesc;

  /// No description provided for @verifyBtn.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verifyBtn;

  /// No description provided for @otpSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'OTP sent successfully!'**
  String get otpSentSuccess;

  /// No description provided for @mobileNumberHint.
  ///
  /// In en, this message translates to:
  /// **'+91 00000 00000'**
  String get mobileNumberHint;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. rahul.gavit@gmail.com'**
  String get emailHint;

  /// No description provided for @otpVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Invalid OTP. Please try again.'**
  String get otpVerificationFailed;

  /// No description provided for @otpVerifiedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Verified successfully!'**
  String get otpVerifiedSuccess;

  /// No description provided for @docAadhar.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar Card'**
  String get docAadhar;

  /// No description provided for @doc10thMarksheet.
  ///
  /// In en, this message translates to:
  /// **'10th Marksheet'**
  String get doc10thMarksheet;

  /// No description provided for @doc12thMarksheet.
  ///
  /// In en, this message translates to:
  /// **'12th Marksheet'**
  String get doc12thMarksheet;

  /// No description provided for @docCasteValidity.
  ///
  /// In en, this message translates to:
  /// **'Caste Validity'**
  String get docCasteValidity;

  /// No description provided for @uploadPdfPng.
  ///
  /// In en, this message translates to:
  /// **'Upload (PNG/PDF)'**
  String get uploadPdfPng;

  /// No description provided for @mobileDrivePreferred.
  ///
  /// In en, this message translates to:
  /// **'Mobile Drive'**
  String get mobileDrivePreferred;

  /// No description provided for @allDocumentsVerified.
  ///
  /// In en, this message translates to:
  /// **'All Documents Verified'**
  String get allDocumentsVerified;

  /// No description provided for @allDocsVerifiedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Aadhaar, ST Caste & Income are authenticated & synced with DigiVault'**
  String get allDocsVerifiedSubtitle;

  /// No description provided for @resyncDigiLocker.
  ///
  /// In en, this message translates to:
  /// **'Re-sync DigiLocker'**
  String get resyncDigiLocker;

  /// No description provided for @alreadyFetchedDigiLocker.
  ///
  /// In en, this message translates to:
  /// **'Already Fetched via DigiLocker'**
  String get alreadyFetchedDigiLocker;

  /// No description provided for @viewVerifiedCertificate.
  ///
  /// In en, this message translates to:
  /// **'View Verified Certificate'**
  String get viewVerifiedCertificate;

  /// No description provided for @refetchUpdateDigiLocker.
  ///
  /// In en, this message translates to:
  /// **'Re-fetch / Update via DigiLocker'**
  String get refetchUpdateDigiLocker;

  /// No description provided for @digilockerVerificationBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'DigiLocker Verification'**
  String get digilockerVerificationBannerTitle;

  /// No description provided for @digilockerVerificationBannerSub.
  ///
  /// In en, this message translates to:
  /// **'Verify Aadhaar, ST Caste & Income in one tap'**
  String get digilockerVerificationBannerSub;

  /// No description provided for @fetchAllViaDigiLocker.
  ///
  /// In en, this message translates to:
  /// **'Fetch All via DigiLocker'**
  String get fetchAllViaDigiLocker;

  /// No description provided for @permanentValidity.
  ///
  /// In en, this message translates to:
  /// **'Permanent'**
  String get permanentValidity;

  /// No description provided for @validFY.
  ///
  /// In en, this message translates to:
  /// **'Valid FY 24-25'**
  String get validFY;

  /// No description provided for @certNoLabel.
  ///
  /// In en, this message translates to:
  /// **'Cert No'**
  String get certNoLabel;

  /// No description provided for @issuedDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get issuedDateLabel;

  /// No description provided for @directGovtApiRecommended.
  ///
  /// In en, this message translates to:
  /// **'Direct Government API verification (Recommended)'**
  String get directGovtApiRecommended;

  /// No description provided for @processingDocument.
  ///
  /// In en, this message translates to:
  /// **'Processing Document...'**
  String get processingDocument;

  /// No description provided for @documentRepository.
  ///
  /// In en, this message translates to:
  /// **'DOCUMENT REPOSITORY'**
  String get documentRepository;

  /// No description provided for @manageReuseDocumentsDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage and reuse verified scholarship documents.'**
  String get manageReuseDocumentsDesc;

  /// No description provided for @myDocumentsTitle.
  ///
  /// In en, this message translates to:
  /// **'My Documents'**
  String get myDocumentsTitle;

  /// No description provided for @syncDigiLockerBtn.
  ///
  /// In en, this message translates to:
  /// **'Sync DigiLocker'**
  String get syncDigiLockerBtn;

  /// No description provided for @addDocumentBtn.
  ///
  /// In en, this message translates to:
  /// **'Add Document'**
  String get addDocumentBtn;

  /// No description provided for @digilockerVerifiedBadge.
  ///
  /// In en, this message translates to:
  /// **'DigiLocker Verified'**
  String get digilockerVerifiedBadge;

  /// No description provided for @uploadedFileBadge.
  ///
  /// In en, this message translates to:
  /// **'Uploaded File'**
  String get uploadedFileBadge;

  /// No description provided for @vaultSecureStorageInfo.
  ///
  /// In en, this message translates to:
  /// **'Verified documents stored securely in your National Scholarship DigiVault.'**
  String get vaultSecureStorageInfo;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @otpLoginPill.
  ///
  /// In en, this message translates to:
  /// **'OTP Login'**
  String get otpLoginPill;

  /// No description provided for @enterTenDigitHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 10-digit number'**
  String get enterTenDigitHint;

  /// No description provided for @getOtpButton.
  ///
  /// In en, this message translates to:
  /// **'Get OTP'**
  String get getOtpButton;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orDivider;

  /// No description provided for @protectedNspDigiLocker.
  ///
  /// In en, this message translates to:
  /// **'Protected by NSP & DigiLocker Security'**
  String get protectedNspDigiLocker;

  /// No description provided for @identityVerification.
  ///
  /// In en, this message translates to:
  /// **'Identity Verification'**
  String get identityVerification;

  /// No description provided for @weSentCodeTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a 6-digit code to'**
  String get weSentCodeTo;

  /// No description provided for @autoDetectingSms.
  ///
  /// In en, this message translates to:
  /// **'Auto-detecting SMS verification...'**
  String get autoDetectingSms;

  /// No description provided for @didntReceiveCode.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive code?'**
  String get didntReceiveCode;

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @securedEncryption.
  ///
  /// In en, this message translates to:
  /// **'Secured by 256-bit encryption'**
  String get securedEncryption;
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
      <String>['en', 'hi', 'mr', 'ta', 'te'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
