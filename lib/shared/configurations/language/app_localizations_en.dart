// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'NEXO';

  @override
  String get tabHome => 'Home';

  @override
  String get tabActivity => 'Transactions';

  @override
  String get tabIntelligence => 'Insights';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabGoals => 'Goals';

  @override
  String get tabSettings => 'Settings';

  @override
  String get profileAvatar => 'Household profile';

  @override
  String get homeGreeting => 'Hi';

  @override
  String get homeSummaryEmptyTitle => 'Your financial summary';

  @override
  String get homeSummaryEmptyMessage =>
      'Add your household account with today\'s balance. From there NEXO will know how much you have, what comes in and what goes out.';

  @override
  String get activityEmptyTitle => 'No movements yet';

  @override
  String get activityEmptyMessage =>
      'Record your income and expenses here. Later they\'ll arrive on their own from your bank\'s emails.';

  @override
  String get goalsEmptyTitle => 'No goals yet';

  @override
  String get goalsEmptyMessage =>
      'Emergency fund, trips, home, vehicle… Create a goal and NEXO tells you how much to add each month to get there on time.';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceSystem => 'Same as the phone';

  @override
  String get loading => 'Loading';

  @override
  String get retry => 'Try again';

  @override
  String get genericError => 'Something went wrong. Please try again.';

  @override
  String get saveError => 'Could not save.';

  @override
  String get errorNetwork =>
      'No connection. Check your internet and try again.';

  @override
  String get aiErrorDailyLimit =>
      'You have used NEXO Intelligence the maximum number of times today. It will be available again tomorrow.';

  @override
  String get aiErrorRateLimited =>
      'Too many requests in a row. Please wait a moment.';

  @override
  String get aiErrorBusy =>
      'The AI is busy. Please try again in a few minutes.';

  @override
  String get settingsPinLock => 'PIN lock';

  @override
  String settingsBiometricUnlock(String method) {
    return 'Unlock with $method';
  }

  @override
  String get settingsChangePin => 'Change PIN';

  @override
  String get biometricFaceId => 'Face ID';

  @override
  String get biometricTouchId => 'Touch ID';

  @override
  String get biometricFace => 'face';

  @override
  String get biometricFingerprint => 'fingerprint';

  @override
  String get biometricOther => 'fingerprint or face';

  @override
  String get lockTitle => 'Welcome back';

  @override
  String get lockSubtitle => 'Enter your PIN to continue';

  @override
  String lockUseBiometrics(String method) {
    return 'Use $method';
  }

  @override
  String get lockBiometricReason => 'Unlock NEXO';

  @override
  String get lockBiometricEnableReason => 'Confirm to use it to unlock NEXO';

  @override
  String get lockForgotPin => 'Forgot your PIN?';

  @override
  String get lockForgotPinTitle => 'If you forget your PIN';

  @override
  String get lockForgotPinMessage =>
      'The PIN only exists on this phone and NEXO can\'t recover it. If you forgot it, unlink the phone: you\'ll sign in again with a code by email and create a new PIN. Your household data isn\'t lost.';

  @override
  String get lockLoadError => 'Couldn\'t read this phone\'s lock settings.';

  @override
  String pinDigits(int count, int total) {
    return '$count of $total digits';
  }

  @override
  String get pinDelete => 'Delete';

  @override
  String pinWrong(int remaining) {
    String _temp0 = intl.Intl.pluralLogic(
      remaining,
      locale: localeName,
      other: 'Wrong PIN. $remaining attempts left before you have to wait.',
      one: 'Wrong PIN. 1 attempt left before you have to wait.',
    );
    return '$_temp0';
  }

  @override
  String pinWaitSeconds(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Too many attempts. Wait $seconds seconds.',
      one: 'Too many attempts. Wait 1 second.',
    );
    return '$_temp0';
  }

  @override
  String pinWaitMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Too many attempts. Wait $minutes minutes.',
      one: 'Too many attempts. Wait 1 minute.',
    );
    return '$_temp0';
  }

  @override
  String pinInvalid(int length) {
    return 'The PIN must have $length digits.';
  }

  @override
  String get pinWeak =>
      'That PIN is easy to guess. Avoid repeated or consecutive numbers.';

  @override
  String get pinMismatch => 'The PINs don\'t match. Enter the new one again.';

  @override
  String get biometricsCancelled => 'Couldn\'t verify. Use your PIN.';

  @override
  String get biometricsUnavailable =>
      'This phone has no fingerprint or face set up.';

  @override
  String get pinChangeTitle => 'Change PIN';

  @override
  String get pinStepCurrent => 'Enter your current PIN';

  @override
  String pinStepNew(int length) {
    return 'Enter a new $length-digit PIN';
  }

  @override
  String get pinStepConfirm => 'Repeat the new PIN';

  @override
  String get pinChanged => 'PIN changed';

  @override
  String homeGreetingName(String name) {
    return 'Hi, $name';
  }

  @override
  String get signInTitle => 'Sign in to NEXO';

  @override
  String get signInSubtitle =>
      'We\'ll email you a code. Each household member signs in with their own email.';

  @override
  String signInCodeSent(String email) {
    return 'Enter the code sent to $email. If you don\'t see it, check your spam folder.';
  }

  @override
  String get signInEmail => 'Email';

  @override
  String get signInEmailInvalid => 'Enter a valid email.';

  @override
  String get signInCode => 'Code';

  @override
  String get signInCodeInvalid => 'The code has 6 to 10 digits.';

  @override
  String get signInSend => 'Send code';

  @override
  String get signInVerify => 'Sign in';

  @override
  String get signInSendError =>
      'Couldn\'t send the code. Check the email and your connection and try again.';

  @override
  String get signInVerifyError =>
      'The code is wrong or expired. Check it or request a new one.';

  @override
  String get signInChangeEmail => 'Use another email';

  @override
  String get signOut => 'Sign out';

  @override
  String get cancel => 'Cancel';

  @override
  String get welcomeTitle => 'Welcome to NEXO';

  @override
  String get welcomeIntro =>
      'Before you start: the name your household will see and how NEXO uses your data.';

  @override
  String get welcomeNameLabel => 'Your name';

  @override
  String get welcomeNameHint => 'What your partner calls you';

  @override
  String get welcomeNameRequired => 'Enter your name.';

  @override
  String get welcomeDataTitle => 'Your data in NEXO';

  @override
  String get welcomeShared =>
      'Everyone in the household sees its transactions, budgets and goals. Each bank account keeps its owner.';

  @override
  String get welcomeStorage =>
      'They\'re stored on NEXO\'s server (Supabase), protected so only your household can see them. NEXO never asks for or stores bank passwords.';

  @override
  String get welcomeAi =>
      'When you use NEXO Intelligence, only what\'s needed is sent to the AI: amounts, dates and categories, never account numbers or IDs.';

  @override
  String get welcomeApproval =>
      'NEXO prepares and you decide: it never moves money or changes your plan without your approval.';

  @override
  String get welcomeRights =>
      'You have the right to access, correct and request deletion of your data (Colombian Law 1581 of 2012).';

  @override
  String get welcomeAccept => 'I accept and continue';

  @override
  String get welcomeLeave => 'Leave';

  @override
  String get householdSetupTitle => 'Your household';

  @override
  String get householdSetupSubtitle =>
      'NEXO manages a household\'s money. One of you creates it and invites the other with a code.';

  @override
  String get householdSetupCreate => 'Create';

  @override
  String get householdSetupJoin => 'I have a code';

  @override
  String get householdSetupCreateHelp =>
      'Give it a name. You can then invite your partner from Settings.';

  @override
  String get householdSetupJoinHelp =>
      'Enter the 8-character code your partner gave you. It expires after 48 hours.';

  @override
  String get householdNameLabel => 'Household name';

  @override
  String get householdNameHint => 'Home, Our place…';

  @override
  String get householdCodeLabel => 'Invitation code';

  @override
  String get householdCodeHint => 'ABCD-EFGH';

  @override
  String get householdSetupCreateAction => 'Create household';

  @override
  String get householdSetupJoinAction => 'Join';

  @override
  String get householdErrorAlreadyMember =>
      'You already belong to a household.';

  @override
  String get householdErrorFull => 'The household already has two members.';

  @override
  String get householdErrorInvalidCode =>
      'The code is invalid, already used or expired. Ask for a new one.';

  @override
  String get householdErrorName => 'Enter a name of up to 60 characters.';

  @override
  String get householdErrorNotMember => 'First create a household or join one.';

  @override
  String get settingsHousehold => 'Household';

  @override
  String get settingsAccount => 'Account';

  @override
  String householdMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get householdRoleOwner => 'Created the household';

  @override
  String get householdRoleMember => 'Member';

  @override
  String get householdMemberUnnamed => 'No name';

  @override
  String householdMemberYou(String name) {
    return '$name (you)';
  }

  @override
  String get householdInvite => 'Invite your partner';

  @override
  String get householdInviteHelp => 'With a code valid for 48 hours';

  @override
  String get householdInviteTitle => 'Invitation code';

  @override
  String get householdInviteMessage =>
      'Give this code to your partner. On their phone, after signing in with their email, they choose «I have a code». It only works once.';

  @override
  String householdInviteCodeLabel(String code) {
    return 'Code $code';
  }

  @override
  String householdInviteExpires(String date) {
    return 'Valid until $date';
  }

  @override
  String get householdInviteCopy => 'Copy code';

  @override
  String get householdInviteCopied => 'Code copied';

  @override
  String get accountEmail => 'Email';

  @override
  String get save => 'Save';

  @override
  String get householdRenameTitle => 'Rename household';

  @override
  String get householdRenamed => 'Household renamed';

  @override
  String get accountNameEdit => 'Change your name';

  @override
  String get accountNameSaved => 'Name saved';

  @override
  String get unlinkDevice => 'Unlink this phone';

  @override
  String get unlinkDeviceHelp => 'Signs out here and deletes the PIN';

  @override
  String get unlinkConfirmTitle => 'Unlink this phone?';

  @override
  String get unlinkConfirmMessage =>
      'You\'ll be signed out on this phone and its PIN will be deleted. To use NEXO again you\'ll sign in with a code by email and create a new PIN. Your household data isn\'t lost.';

  @override
  String get unlinkAction => 'Unlink';

  @override
  String get useAnotherAccount => 'Use another account';

  @override
  String get pinSetupTitle => 'Create your PIN';

  @override
  String pinSetupSubtitle(int length) {
    return 'It opens NEXO on this phone. Enter $length digits.';
  }

  @override
  String biometricOfferTitle(String method) {
    return 'Unlock with $method?';
  }

  @override
  String get biometricOfferMessage =>
      'Open NEXO without typing the PIN. You can change it anytime in Settings.';

  @override
  String biometricOfferAccept(String method) {
    return 'Use $method';
  }

  @override
  String get biometricOfferSkip => 'Not now';

  @override
  String get accountAdd => 'Add account';

  @override
  String get accountBalanceHelp =>
      'It\'s the starting point: from here NEXO adds the income and subtracts the expenses you record.';

  @override
  String get accountBalanceLabel => 'Current balance';

  @override
  String get accountCreate => 'Save account';

  @override
  String get accountCreated => 'Account saved';

  @override
  String get accountFormTitle => 'New account';

  @override
  String get accountInstitutionHint => 'Optional';

  @override
  String get accountInstitutionLabel => 'Bank';

  @override
  String get accountKindCash => 'Cash';

  @override
  String get accountKindChecking => 'Checking account';

  @override
  String get accountKindCreditCard => 'Credit card';

  @override
  String get accountKindLabel => 'Type';

  @override
  String get accountKindOther => 'Other';

  @override
  String get accountKindSavings => 'Savings account';

  @override
  String get accountNameHint => 'Household account';

  @override
  String get accountNameLabel => 'Name';

  @override
  String get activityNoResultsMessage =>
      'Try other words or clear the filters.';

  @override
  String get activityNoResultsTitle => 'No matches';

  @override
  String get activitySearchHint => 'Search by description or note';

  @override
  String get amountHint => '\$ 0';

  @override
  String get balanceUpdate => 'Update with the bank balance';

  @override
  String get balanceUpdateMessage =>
      'Enter the balance and the date it belongs to: today if it\'s what the bank shows now, or an earlier date if it\'s the balance you started with. NEXO adds and subtracts the transactions from that date on.';

  @override
  String balanceUpdateTitle(String account) {
    return '$account balance';
  }

  @override
  String get balanceUpdated => 'Balance updated';

  @override
  String get categoryAutomatic => 'Automatic (by merchant)';

  @override
  String get categoryChoose => 'Choose a category';

  @override
  String get categoryDebt => 'Debt';

  @override
  String get categoryEducation => 'Education';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryFood => 'Groceries';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryHousing => 'Housing';

  @override
  String get categoryInvestments => 'Investments';

  @override
  String get categoryNone => 'Uncategorized';

  @override
  String get categoryOtherExpense => 'Other expenses';

  @override
  String get categoryOtherIncome => 'Other income';

  @override
  String get categoryRestaurants => 'Restaurants and delivery';

  @override
  String get categorySalary => 'Salary';

  @override
  String get categorySavings => 'Savings';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categorySubscriptions => 'Subscriptions';

  @override
  String get categoryTransport => 'Transport';

  @override
  String get categoryUtilities => 'Utilities';

  @override
  String get classificationAi => 'set by AI';

  @override
  String get classificationHistory => 'learned from you';

  @override
  String get classificationRule => 'set by NEXO';

  @override
  String get classificationUser => 'chosen by you';

  @override
  String get dayToday => 'Today';

  @override
  String get dayYesterday => 'Yesterday';

  @override
  String get filterAll => 'All';

  @override
  String get filterExpense => 'Expenses';

  @override
  String get filterIncome => 'Income';

  @override
  String get financeErrorAccount => 'That account no longer exists.';

  @override
  String get financeErrorAccountName => 'Enter a name of up to 60 characters.';

  @override
  String get financeErrorAmount => 'Enter an amount greater than zero.';

  @override
  String get financeErrorAmountEmpty => 'Enter the amount.';

  @override
  String get financeErrorCategory =>
      'That category doesn\'t fit this kind of transaction.';

  @override
  String get financeErrorDate => 'The date can\'t be in the future.';

  @override
  String get financeErrorNotReversible =>
      'Only manually recorded transactions can be voided.';

  @override
  String get financeErrorTransaction => 'That transaction no longer exists.';

  @override
  String get homeAddTransaction => 'Record a transaction';

  @override
  String get homeMonthExpense => 'Out';

  @override
  String get homeMonthIncome => 'In';

  @override
  String get homeRecentAll => 'See all';

  @override
  String get homeRecentEmpty =>
      'Income and expenses you record will show up here.';

  @override
  String get homeRecentTitle => 'Recent transactions';

  @override
  String get sourceEmail => 'Bank email';

  @override
  String get sourceManual => 'Recorded manually';

  @override
  String get sourceNotification => 'Bank notification';

  @override
  String get sourceOpenFinance => 'Bank connection';

  @override
  String get sourceStatement => 'Imported statement';

  @override
  String get transactionAdd => 'Record transaction';

  @override
  String get transactionAmountLabel => 'Amount';

  @override
  String get transactionCategoryLabel => 'Category';

  @override
  String get transactionCategoryLearned =>
      'Category changed. NEXO will use it for this merchant.';

  @override
  String get transactionDateLabel => 'Date';

  @override
  String get transactionDescriptionExpenseHint => 'Groceries, rent, taxi…';

  @override
  String get transactionDescriptionIncomeHint => 'Salary, sale, transfer…';

  @override
  String get transactionDescriptionLabel => 'Description';

  @override
  String get transactionExpenseSaved => 'Expense recorded';

  @override
  String get transactionIncomeSaved => 'Income recorded';

  @override
  String get transactionKindExpense => 'Expense';

  @override
  String get transactionKindIncome => 'Income';

  @override
  String get transactionNeedsAccountMessage =>
      'To record transactions, first add your account with today\'s balance.';

  @override
  String get transactionNeedsAccountTitle => 'No account yet';

  @override
  String get transactionNoDescription => 'No description';

  @override
  String get transactionNoteLabel => 'Note (optional)';

  @override
  String get transactionReversed => 'Voided';

  @override
  String get transactionReversedHelp =>
      'Voided: it doesn\'t count in the balance or the summary.';

  @override
  String get transactionSaveExpense => 'Save expense';

  @override
  String get transactionSaveIncome => 'Save income';

  @override
  String get transactionSourceLabel => 'Source';

  @override
  String accountAvailableCredit(String amount) {
    return 'Available: $amount';
  }

  @override
  String get accountDebtHelp =>
      'Enter what you owe on the card today (0 if it\'s paid off). Card purchases raise the debt and payments from another account lower it.';

  @override
  String get accountDebtLabel => 'Current debt';

  @override
  String get accountDebtShort => 'owed';

  @override
  String get accountLimitHint => 'Optional';

  @override
  String get accountLimitLabel => 'Credit limit';

  @override
  String get creditLimitEdit => 'Change the credit limit';

  @override
  String get creditLimitMessage =>
      'The total limit the bank gives you. NEXO uses it to work out how much is still available.';

  @override
  String get creditLimitSaved => 'Credit limit saved';

  @override
  String creditLimitTitle(String account) {
    return '$account credit limit';
  }

  @override
  String get debtUpdate => 'Update with the bank\'s debt';

  @override
  String get debtUpdateMessage =>
      'Enter what you owe and the date it belongs to: today if it\'s what the bank says now, or an earlier date if it\'s the debt you started with. NEXO adds purchases and subtracts payments from that date on.';

  @override
  String debtUpdateTitle(String account) {
    return '$account debt';
  }

  @override
  String get financeErrorSameAccount => 'Pick two different accounts.';

  @override
  String get transactionKindTransfer => 'Transfer';

  @override
  String get transferDescriptionHint => 'E.g. Credit card payment';

  @override
  String get transferFromLabel => 'From';

  @override
  String get transferHelp =>
      'A move between your accounts: it doesn\'t count as income or expense.';

  @override
  String get transferSave => 'Save transfer';

  @override
  String get transferSaved => 'Transfer saved';

  @override
  String get transferToLabel => 'To';

  @override
  String get financeErrorDigits =>
      'Enter groups of 4 digits separated by commas (up to 10).';

  @override
  String get financeErrorDigitsInUse =>
      'Those digits already belong to another account.';

  @override
  String get financeErrorNotConvertible =>
      'Only an active income or expense can be marked as a transfer.';

  @override
  String get digitsEdit => 'Last 4 digits';

  @override
  String digitsTitle(String account) {
    return '$account digits';
  }

  @override
  String get digitsLabel => 'Account and debit cards, separated by commas';

  @override
  String get digitsSaved => 'Digits saved';

  @override
  String digitsShort(String digits) {
    return '•••• $digits';
  }

  @override
  String get convertTransfer => 'It was between our accounts';

  @override
  String get convertTransferTitle => 'Which account was it?';

  @override
  String get convertTransferMessageIn =>
      'Pick the account the money came from. It will stop counting as income and become a transfer.';

  @override
  String get convertTransferMessageOut =>
      'Pick the account the money went to. It will stop counting as an expense and become a transfer.';

  @override
  String get convertTransferDone =>
      'It\'s now a transfer between your accounts';

  @override
  String get bankEmailTitle => 'Bancolombia email';

  @override
  String get bankEmailSubtitle =>
      'A script in your Gmail sends the bank\'s transaction alerts to NEXO. It only reads those emails.';

  @override
  String get bankEmailConnected => 'Script installed';

  @override
  String get bankEmailNotConnected => 'Not connected';

  @override
  String bankEmailLastEmail(String when) {
    return 'Last email: $when';
  }

  @override
  String get bankEmailNoEmailsYet => 'No emails have arrived yet';

  @override
  String get bankEmailSteps =>
      '1. Generate the script and copy it.\n2. Open script.google.com with the Gmail account that receives the alerts and create a new project.\n3. Paste the script, choose the «instalar» function and press Run. Accept the permissions.\nFrom then on it checks the inbox every 5 minutes.';

  @override
  String get bankEmailDigitsHint =>
      'So NEXO knows which account each alert belongs to, enter the last 4 digits of the account and the debit card in Settings → Accounts.';

  @override
  String get bankEmailKeyOnce =>
      'The script contains a key that won\'t be shown again. If you lose it, generate another one.';

  @override
  String get bankEmailCopy => 'Copy script';

  @override
  String get bankEmailCopied => 'Script copied';

  @override
  String get bankEmailGenerate => 'Generate script';

  @override
  String get bankEmailGenerateAgain => 'Generate a new script';

  @override
  String get bankEmailNewScriptTitle => 'Generate a new script?';

  @override
  String get bankEmailNewScriptMessage =>
      'The script you have installed will stop working. You\'ll need to paste the new one in script.google.com.';

  @override
  String get bankEmailRevoke => 'Disconnect';

  @override
  String get bankEmailRevokeTitle => 'Disconnect the email?';

  @override
  String get bankEmailRevokeMessage =>
      'The script will stop sending alerts. Transactions that already arrived stay.';

  @override
  String get bankEmailRevoked => 'Email disconnected';

  @override
  String bankEmailStale(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'No bank emails for $days days',
      one: 'No bank emails for 1 day',
    );
    return '$_temp0. Check the script.';
  }

  @override
  String get bankEmailErrorNotPending => 'That email was already reviewed.';

  @override
  String get bankReviewTitle => 'Emails to review';

  @override
  String get bankReviewSubtitle =>
      'Bank alerts NEXO couldn\'t record on its own.';

  @override
  String bankReviewBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bank emails to review',
      one: '1 bank email to review',
    );
    return '$_temp0';
  }

  @override
  String get bankReviewEmptyTitle => 'Nothing to review';

  @override
  String get bankReviewEmptyMessage => 'Every bank alert was recorded.';

  @override
  String get bankReviewUnreadable => 'Email not understood';

  @override
  String bankReviewNoAccount(String when) {
    return 'Arrived $when. We don\'t know which account it belongs to.';
  }

  @override
  String bankReviewUnreadableHelp(String when) {
    return 'Arrived $when. If it\'s a transaction, record it manually.';
  }

  @override
  String get bankReviewAssign => 'Choose account';

  @override
  String get bankReviewAssignTitle => 'Which account is it?';

  @override
  String bankReviewAssignDigits(String digits) {
    return 'The email mentions the digits $digits. NEXO will remember them for that account.';
  }

  @override
  String get bankReviewAssigned => 'Transaction recorded';

  @override
  String get bankReviewRecordManually => 'Record manually';

  @override
  String get bankReviewIgnore => 'Ignore';

  @override
  String get bankReviewIgnored => 'Email ignored';

  @override
  String get statementTitle => 'Import statement';

  @override
  String get statementHelp =>
      'Choose the monthly PDF statement as downloaded from the bank. For now NEXO reads Nu account statements. Before anything is saved you\'ll see the transactions and whether the statement adds up.';

  @override
  String get statementPick => 'Choose PDF';

  @override
  String get statementPickAnother => 'Choose another PDF';

  @override
  String statementPeriod(String month) {
    return '$month statement';
  }

  @override
  String statementBalanced(String opening, String closing) {
    return 'It adds up: it started at $opening and ended at $closing.';
  }

  @override
  String get statementNotBalanced =>
      'The statement doesn\'t add up, so it won\'t be imported. It may contain a transaction type NEXO doesn\'t know yet.';

  @override
  String statementUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows weren\'t understood and won\'t be imported:',
      one: '1 row wasn\'t understood and won\'t be imported:',
    );
    return '$_temp0';
  }

  @override
  String get statementDuplicatesHelp =>
      'Anything already recorded manually or by email on the same day and for the same amount isn\'t repeated. Importing the same statement again doesn\'t duplicate anything either.';

  @override
  String statementImport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count transactions',
      one: 'Import 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String statementImported(int created, int existing) {
    return 'Imported: $created. Already there: $existing.';
  }

  @override
  String get statementUnavailable =>
      'Importing statements needs a connection to the server.';

  @override
  String get statementErrorUnsupported =>
      'NEXO doesn\'t recognize that PDF. For now it only reads Nu account statements.';

  @override
  String get statementErrorUnreadable =>
      'The PDF couldn\'t be read. Download it again from the bank.';

  @override
  String get statementErrorTooLarge => 'The file is larger than 5 MB.';

  @override
  String get statementErrorInvalid =>
      'The statement has data that can\'t be saved.';

  @override
  String get budgetsTitle => 'Budgets';

  @override
  String get budgetsEmpty =>
      'You don\'t have budgets yet. Start with the categories where you spend most.';

  @override
  String budgetSpentOf(String spent, String limit) {
    return '$spent of $limit';
  }

  @override
  String budgetPercent(int percent) {
    return '$percent% of the budget';
  }

  @override
  String budgetLeft(String amount) {
    return '$amount left';
  }

  @override
  String budgetOver(String amount) {
    return 'Over by $amount';
  }

  @override
  String budgetsUnbudgeted(String amount) {
    return 'In categories without a budget: $amount';
  }

  @override
  String get budgetAdd => 'Add budget';

  @override
  String get budgetRemoveHelp => 'To remove a budget, tap it and enter 0.';

  @override
  String budgetEditTitle(String category) {
    return '$category budget';
  }

  @override
  String get budgetNewMessage =>
      'How much do you want to spend per month in this category? It applies from this month.';

  @override
  String get budgetEditMessage =>
      'The new limit applies from this month; earlier months keep theirs. Enter 0 to remove it.';

  @override
  String get budgetLimitLabel => 'Monthly limit';

  @override
  String get budgetSaved => 'Budget saved';

  @override
  String get frequencyOnce => 'Once';

  @override
  String get frequencyWeekly => 'Weekly';

  @override
  String get frequencyBiweekly => 'Every two weeks';

  @override
  String get frequencyMonthly => 'Monthly';

  @override
  String get frequencyQuarterly => 'Quarterly';

  @override
  String get frequencyYearly => 'Yearly';

  @override
  String get templateRent => 'Rent';

  @override
  String get templateAdministration => 'Building fee';

  @override
  String get templateUtilities => 'Utilities';

  @override
  String get templateInternet => 'Internet';

  @override
  String get templatePhone => 'Phone plan';

  @override
  String get templateCreditCard => 'Credit card payment';

  @override
  String get templateSoat => 'SOAT';

  @override
  String get templateVehicleTax => 'Vehicle tax';

  @override
  String get templatePropertyTax => 'Property tax';

  @override
  String get templateIncomeTax => 'Income tax return';

  @override
  String get obligationDueToday => 'Due today';

  @override
  String obligationDueIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in $days days',
      one: 'Due tomorrow',
    );
    return '$_temp0';
  }

  @override
  String obligationOverdue(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Was due $days days ago',
      one: 'Was due yesterday',
    );
    return '$_temp0';
  }

  @override
  String obligationDueOn(String date) {
    return 'Due on $date';
  }

  @override
  String get obligationErrorNotFound => 'That payment no longer exists.';

  @override
  String get obligationErrorName => 'Enter a name of up to 60 characters.';

  @override
  String get obligationErrorNotPayable =>
      'That transaction can\'t be the payment: no money goes out or it already pays another obligation.';

  @override
  String obligationPayTitle(String name) {
    return 'Did you pay $name?';
  }

  @override
  String get obligationPayMessage =>
      'The current due date is marked as paid and it moves to the next one.';

  @override
  String get obligationMarkPaid => 'Mark as paid';

  @override
  String get obligationPaid => 'Payment recorded';

  @override
  String obligationSuggestion(String description, String amount, String date) {
    return 'Is this the payment? $description · $amount · $date';
  }

  @override
  String get obligationConfirmSuggestion => 'Yes, that\'s it';

  @override
  String get obligationsTitle => 'Fixed payments';

  @override
  String get obligationsSubtitle =>
      'Rent, utilities, instalments and taxes with their next due date.';

  @override
  String get obligationsEmpty => 'You don\'t have fixed payments yet.';

  @override
  String get obligationAdd => 'Add fixed payment';

  @override
  String get obligationNewTitle => 'New fixed payment';

  @override
  String get obligationEditTitle => 'Edit fixed payment';

  @override
  String get obligationTemplates => 'Templates';

  @override
  String get obligationNameLabel => 'Name';

  @override
  String get obligationAmountLabel => 'Amount';

  @override
  String get obligationFrequencyLabel => 'Repeats';

  @override
  String get obligationDueLabel => 'Due';

  @override
  String get obligationAccountLabel => 'Paid from';

  @override
  String get obligationAnyAccount => 'Any account';

  @override
  String get obligationMatchHelp =>
      'When a similar transaction arrives near the due date, NEXO will ask whether it\'s the payment. Nothing is marked as paid without your confirmation.';

  @override
  String get obligationSave => 'Save';

  @override
  String get obligationSaved => 'Fixed payment saved';

  @override
  String get obligationArchive => 'Stop tracking';

  @override
  String obligationArchiveTitle(String name) {
    return 'Stop tracking $name?';
  }

  @override
  String get obligationArchiveMessage =>
      'It stops appearing in Upcoming payments. Payments already recorded are kept.';

  @override
  String get obligationArchived => 'Fixed payment archived';

  @override
  String get goalAdd => 'New goal';

  @override
  String get goalKindEmergency => 'Emergency fund';

  @override
  String get goalKindTravel => 'Trip';

  @override
  String get goalKindHousing => 'Home';

  @override
  String get goalKindVehicle => 'Vehicle';

  @override
  String get goalKindPurchase => 'Big purchase';

  @override
  String get goalKindCustom => 'Other';

  @override
  String get goalErrorNotFound => 'That goal no longer exists.';

  @override
  String get goalErrorInsufficient =>
      'You can\'t withdraw more than you\'ve saved.';

  @override
  String get goalErrorName => 'Enter a name of up to 60 characters.';

  @override
  String get goalContribute => 'Add money';

  @override
  String get goalWithdraw => 'Withdraw';

  @override
  String goalContributeTitle(String name) {
    return 'Add to $name';
  }

  @override
  String goalWithdrawTitle(String name) {
    return 'Withdraw from $name';
  }

  @override
  String get goalContributeMessage =>
      'How much are you setting aside for this goal? It\'s a set-aside in NEXO: the money stays in your account.';

  @override
  String get goalWithdrawMessage =>
      'How much are you taking from this goal to use elsewhere?';

  @override
  String get goalAmountLabel => 'Amount';

  @override
  String get goalContributed => 'Contribution recorded';

  @override
  String get goalWithdrawn => 'Withdrawal recorded';

  @override
  String get goalAchieved => 'Goal reached!';

  @override
  String goalMissing(String amount) {
    return '$amount to go';
  }

  @override
  String goalBy(String date) {
    return 'by $date';
  }

  @override
  String goalMonthly(String amount) {
    return 'Add $amount a month to get there on time';
  }

  @override
  String goalProgress(int percent) {
    return '$percent% of the goal';
  }

  @override
  String get goalNewTitle => 'New goal';

  @override
  String get goalEditTitle => 'Edit goal';

  @override
  String get goalNameLabel => 'Name';

  @override
  String get goalTargetLabel => 'How much do you need?';

  @override
  String goalEmergencySuggestion(String amount) {
    return 'Suggested: 6 months of spending, about $amount.';
  }

  @override
  String get goalUseSuggestion => 'Use the suggestion';

  @override
  String get goalDateLabel => 'By when?';

  @override
  String get goalNoDate => 'No date';

  @override
  String get goalClearDate => 'Clear the date';

  @override
  String get goalVirtualHelp =>
      'With a date, NEXO works out how much to add each month. Contributions are set-asides in NEXO: the money doesn\'t leave your accounts.';

  @override
  String get goalSave => 'Save';

  @override
  String get goalSaved => 'Goal saved';

  @override
  String get goalArchive => 'Stop tracking';

  @override
  String goalArchiveTitle(String name) {
    return 'Stop tracking $name?';
  }

  @override
  String get goalArchiveMessage =>
      'It stops appearing in Goals. What you contributed stays recorded.';

  @override
  String get goalArchived => 'Goal archived';

  @override
  String get gmfMarkExempt => 'Mark as exempt from the 4x1000 tax';

  @override
  String get gmfUnmarkExempt => 'Remove the 4x1000 exemption';

  @override
  String get gmfMarked => 'Account marked as exempt from the 4x1000 tax';

  @override
  String get gmfUnmarked =>
      'The account is no longer exempt from the 4x1000 tax';

  @override
  String get gmfExemptShort => '4x1000 exempt';

  @override
  String get availableTitle => 'You can spend';

  @override
  String availableUntil(String date, String income) {
    return 'until $date ($income)';
  }

  @override
  String get availableNext30 => 'over the next 30 days';

  @override
  String get availableShort => 'Not enough for fixed payments and set-asides';

  @override
  String get availableBalance => 'In your accounts';

  @override
  String get availableCommitted => 'Fixed payments (with 4x1000)';

  @override
  String get availableReserved => 'Set aside for goals';

  @override
  String availableCommittedTitle(String date) {
    return 'Payments counted until $date';
  }

  @override
  String get availableNoCommitted =>
      'No fixed payment is due before the next income.';

  @override
  String availableItemGmf(String date, String gmf) {
    return '$date · includes $gmf of 4x1000';
  }

  @override
  String get availableHelp =>
      'Available is what\'s in your monthly budget accounts (all of them if none is marked; excluding cards), minus their fixed payments due before the next expected income, minus what\'s set aside for goals that the other accounts don\'t cover. Card debt counts through its fixed payment.';

  @override
  String get incomesTitle => 'Expected income';

  @override
  String get incomesEmpty =>
      'Add your income (salary, bonuses) to know how long the money has to last. Without income, 30 days are counted.';

  @override
  String get incomeAdd => 'Add expected income';

  @override
  String get incomeNewTitle => 'New expected income';

  @override
  String get incomeEditTitle => 'Edit expected income';

  @override
  String get incomeDateLabel => 'Arrives';

  @override
  String get incomeAccountLabel => 'Arrives in';

  @override
  String get incomeHelp =>
      'When a similar transaction arrives near the date, NEXO will ask whether it\'s this income.';

  @override
  String get incomeSaved => 'Expected income saved';

  @override
  String get incomeArchived => 'Expected income archived';

  @override
  String incomeNext(String date) {
    return 'Next: $date';
  }

  @override
  String incomeSuggestion(String description, String amount, String date) {
    return 'Is this it? $description · $amount · $date';
  }

  @override
  String get incomeConfirmSuggestion => 'Yes, that\'s it';

  @override
  String get incomeMarkReceived => 'Mark as received';

  @override
  String get incomeReceived => 'Income recorded';

  @override
  String get incomeErrorNotFound => 'That income no longer exists.';

  @override
  String get incomeErrorNotReceivable =>
      'That transaction can\'t be the income: no money comes in or it\'s already assigned.';

  @override
  String get incomeTemplateSalary => 'Salary';

  @override
  String get incomeTemplateBiweekly => 'Biweekly pay';

  @override
  String get incomeTemplateJuneBonus => 'June bonus';

  @override
  String get incomeTemplateDecemberBonus => 'December bonus';

  @override
  String get incomeTemplateSeverance => 'Severance fund (if withdrawn)';

  @override
  String get distributionTitle => 'Income split';

  @override
  String distributionSubtitle(String description, String date) {
    return '$description · $date';
  }

  @override
  String get distributionObligations => 'Fixed payments';

  @override
  String get distributionVariable => 'This month\'s spending';

  @override
  String get distributionGoal => 'Goal';

  @override
  String distributionPersonal(String name) {
    return '$name\'s free money';
  }

  @override
  String get distributionMember => 'a member';

  @override
  String get distributionFlexible => 'Flexible';

  @override
  String distributionWhyObligations(String amount, String date) {
    return 'Fixed payments until $date: $amount with 4x1000';
  }

  @override
  String distributionWhyVariable(String amount) {
    return 'What\'s left of this month\'s budgets: $amount';
  }

  @override
  String distributionWhyGoalMonthly(String amount) {
    return 'Its monthly contribution to get there on time is $amount';
  }

  @override
  String get distributionWhyGoalEmergency =>
      '10% of the income for the emergency fund';

  @override
  String get distributionWhyPersonal => '5% of the income to spend freely';

  @override
  String get distributionWhyFlexible =>
      'What\'s left, for surprises or extra savings';

  @override
  String get distributionInformative => 'already counted in available';

  @override
  String get distributionEditMessage =>
      'Change this item\'s amount. The total can\'t exceed the income.';

  @override
  String distributionAssigned(String assigned, String income) {
    return 'Assigned: $assigned of $income';
  }

  @override
  String distributionOver(String amount) {
    return 'Over the income by $amount';
  }

  @override
  String get distributionHelp =>
      'On approval, goal contributions are recorded and free amounts are set aside: they come off what\'s available. No money leaves your accounts. One of you approving is enough.';

  @override
  String distributionWasApproved(String name) {
    return 'Approved by $name.';
  }

  @override
  String get distributionWasRejected => 'Rejected.';

  @override
  String get distributionApprove => 'Approve split';

  @override
  String get distributionReject => 'Reject';

  @override
  String get distributionApproved => 'Split approved';

  @override
  String get distributionRejected => 'Split rejected';

  @override
  String get distributionPrepare => 'Split this income';

  @override
  String get distributionHomeTitle => 'NEXO prepared a split';

  @override
  String distributionHomeMessage(String description, String amount) {
    return 'For $description ($amount). Review and approve it.';
  }

  @override
  String get distributionErrorNotDistributable =>
      'Only an active income can be split.';

  @override
  String get distributionErrorNotPending =>
      'That split was already approved or rejected.';

  @override
  String get distributionErrorOverIncome =>
      'The items add up to more than the income.';

  @override
  String get distributionErrorOverAvailable =>
      'What\'s set aside exceeds the money available. Lower the goals or free amounts.';

  @override
  String get reservationErrorNotFound => 'That amount was already used.';

  @override
  String get reservationsTitle => 'Free amounts set aside';

  @override
  String get reservationRelease => 'Used it';

  @override
  String get availableReservedAll => 'Set aside (goals and free amounts)';

  @override
  String get forecastUnavailable =>
      'Projections and the simulator need a connection to the server.';

  @override
  String get projectionTitle => 'Projection';

  @override
  String get projectionEntry =>
      'How your money would look over the coming days and months.';

  @override
  String horizonDays(int days) {
    return '$days days';
  }

  @override
  String get horizon12Months => '12 months';

  @override
  String projectionEnd(String date) {
    return 'Projected balance on $date';
  }

  @override
  String projectionChartLabel(String amount, String date) {
    return 'Projected balance chart; the lowest point is $amount on $date';
  }

  @override
  String projectionLowest(String amount, String date) {
    return 'Lowest point: $amount on $date';
  }

  @override
  String get riskOk => 'It doesn\'t touch what\'s set aside.';

  @override
  String get riskTight =>
      'Tight: it would touch what\'s set aside for goals and free money.';

  @override
  String get riskShort => 'Not enough: the balance would go negative.';

  @override
  String projectionVariableHistory(String amount) {
    return 'Estimated variable spending: $amount per day (recent average).';
  }

  @override
  String projectionVariableBudgets(String amount) {
    return 'Estimated variable spending: $amount per day (from your budgets; there\'s little history yet).';
  }

  @override
  String get projectionVariableNone =>
      'There\'s no spending yet to estimate variable spending.';

  @override
  String projectionCapacity(String amount) {
    return 'Savings capacity: $amount per month';
  }

  @override
  String projectionMonthDetail(
    String incomes,
    String obligations,
    String variable,
  ) {
    return 'In $incomes · fixed $obligations · estimated variable $variable';
  }

  @override
  String get projectionUpcoming => 'What\'s coming';

  @override
  String get projectionNoEvents =>
      'No fixed payments or expected income in this period.';

  @override
  String get projectionHelp =>
      'It starts from today\'s balance in your accounts (excluding cards), adds expected income, and subtracts fixed payments with their 4x1000 and an estimated daily variable spend. Scheduled and expected items are your data; variable spending is an estimate.';

  @override
  String get certaintyScheduled => 'Scheduled';

  @override
  String get certaintyExpected => 'Expected';

  @override
  String get certaintyEstimated => 'Estimated';

  @override
  String get certaintyPurchase => 'Purchase';

  @override
  String get simulatorTitle => 'Purchase simulator';

  @override
  String get simulatorSubtitle =>
      'NEXO looks at the whole year, not just today\'s balance.';

  @override
  String get simulatorNameLabel => 'What do you want to buy?';

  @override
  String get simulatorDefaultName => 'Purchase';

  @override
  String get simulatorAmountLabel => 'Price';

  @override
  String get simulatorFromAccount => 'From an account';

  @override
  String get simulatorWithCard => 'With a card';

  @override
  String get simulatorInstallments => 'Instalments';

  @override
  String get simulatorRate => 'Monthly interest %';

  @override
  String get simulatorExtraLabel =>
      'Associated costs (shipping, installation…)';

  @override
  String get simulatorDateLabel => 'When?';

  @override
  String get simulatorRun => 'Simulate';

  @override
  String get simulatorErrorInvalid =>
      'Check the price, instalments (1 to 48) and interest (0 to 10%).';

  @override
  String get simulatorErrorInstallments => 'Between 1 and 48';

  @override
  String get simulatorErrorRate => 'Between 0 and 10';

  @override
  String simulatorTotal(String amount) {
    return 'Total cost: $amount';
  }

  @override
  String simulatorMonthly(String amount) {
    return 'instalment of $amount';
  }

  @override
  String simulatorInterest(String amount) {
    return '$amount in interest';
  }

  @override
  String get simulatorNowTitle => 'Buy on the chosen date';

  @override
  String simulatorTouchesReserved(String amount) {
    return 'It would use $amount of what\'s set aside for goals and free money.';
  }

  @override
  String get simulatorLaterTitle => 'Buy later';

  @override
  String get simulatorLaterNotNeeded => 'No need to wait.';

  @override
  String simulatorLaterDate(String date) {
    return 'From $date it fits without touching what\'s set aside.';
  }

  @override
  String get simulatorLaterNone =>
      'There\'s no date in the next year when it fits without touching what\'s set aside.';

  @override
  String get simulatorAdjustTitle => 'Adjusting other spending';

  @override
  String get simulatorAdjustNotNeeded => 'No adjustment needed.';

  @override
  String simulatorAdjustCut(String amount, int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Spend $amount less per month for $months months:',
      one: 'Spend $amount less this month:',
    );
    return '$_temp0';
  }

  @override
  String simulatorAdjustCategory(String category, String amount) {
    return '$category: $amount less per month';
  }

  @override
  String get simulatorAdjustNotEnough =>
      'Even cutting flexible spending in half isn\'t enough.';

  @override
  String get simulatorHelp =>
      'It\'s a simulation with today\'s data; it doesn\'t buy or set anything aside.';

  @override
  String get accountCategoryMonthlyBudget => 'Monthly budget';

  @override
  String get accountCategorySavings => 'Savings';

  @override
  String get accountCategoryOther => 'Other';

  @override
  String get accountCategoryLabel => 'Category';

  @override
  String get accountCategoryHelp =>
      'Sorts your accounts: monthly budget first, then savings, then the rest.';

  @override
  String get accountCategoryNameLabel => 'Category name (optional)';

  @override
  String get accountCategoryNameHint => 'For example, Travel';

  @override
  String get financeErrorAccountCategory =>
      'Pick a valid category; the name can have up to 30 characters.';

  @override
  String get accountEdit => 'Edit account';

  @override
  String get accountEditTitle => 'Edit account';

  @override
  String get accountEditSubtitle => 'Change the name, bank or category.';

  @override
  String get accountEditHelp =>
      'The balance and transactions stay the same. To fix the balance use “Update balance”.';

  @override
  String get accountSave => 'Save changes';

  @override
  String get accountSaved => 'Account updated';

  @override
  String get homeAccountsTitle => 'Accounts';

  @override
  String get profileOpen => 'See your profile';

  @override
  String get profileNoName => 'Your profile';

  @override
  String appVersionLabel(String version) {
    return 'NEXO · version $version';
  }

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileSubtitle => 'How your household sees you.';

  @override
  String get profileLocal =>
      'You are using NEXO without an account, only on this phone.';

  @override
  String get profilePhotoAdd => 'Choose photo';

  @override
  String get profilePhotoChange => 'Change photo';

  @override
  String get profilePhotoRemove => 'Remove photo';

  @override
  String get profilePhotoSaved => 'Photo updated';

  @override
  String get profilePhotoRemoved => 'Photo removed';

  @override
  String get profilePhotoInvalid =>
      'That image could not be read. Try another photo.';

  @override
  String get profilePhotoError => 'The photo could not be saved. Try again.';

  @override
  String get profilePhotoLoadError => 'The photo could not be loaded.';

  @override
  String get loansTitle => 'Loans';

  @override
  String get loansSubtitle => 'Money you lent and what is left to recover.';

  @override
  String get loansAdd => 'Record loan';

  @override
  String get loansEmptyTitle => 'No loans';

  @override
  String get loansEmptyMessage =>
      'When you lend money, record it here: NEXO counts it as money owed to you, not as spending.';

  @override
  String get loansLent => 'Lent';

  @override
  String get loansPending => 'To recover';

  @override
  String get loansRecovered => 'Recovered';

  @override
  String loansOverdueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count overdue',
      one: '1 overdue',
      zero: 'None overdue',
    );
    return '$_temp0';
  }

  @override
  String get loansSectionOverdue => 'Overdue';

  @override
  String get loansSectionActive => 'Active';

  @override
  String get loansSectionFinished => 'Finished';

  @override
  String get loanStatusActive => 'Active';

  @override
  String get loanStatusPartial => 'Partly recovered';

  @override
  String get loanStatusOverdue => 'Overdue';

  @override
  String get loanStatusRepaid => 'Recovered';

  @override
  String get loanStatusCancelled => 'Cancelled';

  @override
  String get loanInitial => 'Initial amount';

  @override
  String loanLentOn(String date) {
    return 'Lent: $date';
  }

  @override
  String loanDueOn(String date) {
    return 'Due: $date';
  }

  @override
  String get loanNoDue => 'No due date';

  @override
  String get loanFormTitle => 'New loan';

  @override
  String get loanFormSubtitle =>
      'The money leaves the account you pick and is counted as money owed to you.';

  @override
  String get loanEditTitle => 'Edit loan';

  @override
  String get loanEditSubtitle =>
      'The amount and date don\'t change: to fix them, cancel the loan and record it again. If the money came from another account, change it in “From”.';

  @override
  String get loanBorrowerLabel => 'Person';

  @override
  String get loanBorrowerHint => 'Who did you lend to?';

  @override
  String get loanAmountLabel => 'Amount lent';

  @override
  String get loanSourceLabel => 'From';

  @override
  String get loanLentOnLabel => 'Lent on';

  @override
  String get loanDueLabel => 'Return';

  @override
  String get loanDueClear => 'Remove date';

  @override
  String get loanDescriptionLabel => 'Description';

  @override
  String get loanDescriptionHint => 'For example, car repair';

  @override
  String get loanNotesLabel => 'Notes';

  @override
  String get loanSave => 'Record loan';

  @override
  String get loanSaveChanges => 'Save changes';

  @override
  String get loanCreated => 'Loan recorded';

  @override
  String get loanUpdated => 'Loan updated';

  @override
  String loanFromTransaction(String description, String amount, String date) {
    return 'Using the transaction “$description” ($amount, $date): it stops counting as spending.';
  }

  @override
  String get loanRepay => 'Record payment';

  @override
  String loanRepayTitle(String name) {
    return 'Payment from $name';
  }

  @override
  String loanRepaySubtitle(String amount) {
    return '$amount left. The money goes back to the account the loan came from and doesn\'t count as income.';
  }

  @override
  String get loanRepayAmountLabel => 'Amount received';

  @override
  String get loanRepayAll => 'Paid it all';

  @override
  String get loanRepayAccountLabel => 'Goes back to';

  @override
  String get loanRepayDateLabel => 'Date';

  @override
  String get loanRepaySave => 'Save payment';

  @override
  String get loanRepaid => 'Payment recorded';

  @override
  String get loanEdit => 'Edit';

  @override
  String get loanCancel => 'Cancel loan';

  @override
  String get loanCancelConfirmTitle => 'Cancel this loan?';

  @override
  String loanCancelConfirmMessage(String account) {
    return 'Use it if you recorded it by mistake: the disbursement is reversed and the money returns to $account. It stays in the history.';
  }

  @override
  String get loanCancelled => 'Loan cancelled';

  @override
  String get loanHistory => 'History';

  @override
  String get loanEventCreated => 'Loan recorded';

  @override
  String get loanEventDisbursed => 'Disbursement';

  @override
  String get loanEventRepayment => 'Payment';

  @override
  String get loanEventRepaymentReversed => 'Payment reversed';

  @override
  String get loanEventUpdated => 'Details changed';

  @override
  String get loanEventCancelled => 'Loan cancelled';

  @override
  String get loanEventReversed => 'Reversed';

  @override
  String get loanReverseConfirmTitle => 'Reverse this payment?';

  @override
  String get loanReverseConfirmMessage =>
      'Its transaction is reversed and the pending amount goes back up. It stays in the history.';

  @override
  String get loanReverseAction => 'Reverse payment';

  @override
  String get loanReversed => 'Payment reversed';

  @override
  String get loanSourceAccount => 'Source account';

  @override
  String get loanNotes => 'Notes';

  @override
  String get loanErrorBorrower =>
      'Write the person\'s name (up to 60 characters).';

  @override
  String get loanErrorDueDate => 'The return date cannot be before the loan.';

  @override
  String get loanErrorOverPending =>
      'The payment cannot be more than what is left.';

  @override
  String get loanErrorNotActive =>
      'This loan is already recovered or cancelled.';

  @override
  String get loanErrorHasRepayments =>
      'It has payments: reverse them before cancelling.';

  @override
  String get loanErrorNotFound => 'The loan was not found.';

  @override
  String get loanErrorText => 'The description or notes are too long.';

  @override
  String get loanErrorNoAccounts => 'Add an account first.';

  @override
  String get transactionToLoan => 'It was a loan';

  @override
  String get transactionToRepayment => 'It\'s a loan repayment';

  @override
  String transactionLoanLink(String name) {
    return 'Loan to $name';
  }

  @override
  String get transactionKindLoanOut => 'Loan';

  @override
  String get transactionKindLoanIn => 'Loan payment';

  @override
  String get loansNoneOpen => 'No loans with money left to recover.';

  @override
  String projectionReceivables(
    String total,
    String probable,
    String unconfirmed,
  ) {
    return 'To recover: $total. $probable has a return date; $unconfirmed is overdue or has no date. It is not added to the balance.';
  }

  @override
  String get loanErrorPickAccount => 'Pick an account.';

  @override
  String homeSpendUntil(String date) {
    return 'You can spend until $date';
  }

  @override
  String get homeSpendNext30 => 'You can spend in the next 30 days';

  @override
  String homeSpendPerDay(String amount, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return 'About $amount a day for $_temp0';
  }

  @override
  String get homeTodayTitle => 'For today';

  @override
  String get homeTodayEmpty => 'All caught up: nothing pending today';

  @override
  String get homeTodayBankHint => 'Confirm or dismiss the transactions';

  @override
  String homeTodayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending',
      one: '1 pending',
    );
    return '$_temp0';
  }

  @override
  String get quickCategoryAuto => 'Automatic';

  @override
  String get quickErase => 'Delete';

  @override
  String activityMonthIn(String month) {
    return 'In for $month';
  }

  @override
  String activityMonthOut(String month) {
    return 'Out for $month';
  }

  @override
  String get filterCategory => 'Category';

  @override
  String get analysisProjectionTitle => 'Next 30 days';

  @override
  String get analysisAskTitle => 'Ask NEXO';

  @override
  String get analysisSoon => 'Soon';

  @override
  String get amountHidden => 'Amount hidden';

  @override
  String get homeHideAmounts => 'Hide amounts';

  @override
  String get homeShowAmounts => 'Show amounts';

  @override
  String get homeAvatarsLabel => 'Settings and profile';

  @override
  String get homePaceGood => 'On a good pace';

  @override
  String get homePaceAhead => 'Spending faster than the month';

  @override
  String get homePaceOver => 'Over budget';

  @override
  String homeBudgetSpent(String spent, String limit) {
    return 'Spent $spent of $limit';
  }

  @override
  String homeCardsLine(String available, String debt) {
    return 'Available $available · Card debt $debt';
  }

  @override
  String accountDigitsShort(String digits) {
    return '•• $digits';
  }

  @override
  String get quickCurrencyCop => 'Colombian pesos';

  @override
  String get quickChooseAccount => 'Choose account';

  @override
  String get quickOptional => 'Optional';

  @override
  String get quickAddNote => '+ Note';

  @override
  String get quickNoteTitle => 'Note';

  @override
  String get quickTransferNeedsAccount => 'Add another account';

  @override
  String get filterAccount => 'Account';

  @override
  String get filterAllCategories => 'All categories';

  @override
  String get filterAllAccounts => 'All accounts';

  @override
  String get activityChooseMonth => 'Choose month';

  @override
  String get bankReviewOpen => 'Review';

  @override
  String get detailDistributeHelp =>
      'Split the income across payments, goals and spending';

  @override
  String get detailTransferHelp => 'You moved money between your own accounts';

  @override
  String get detailLoanHelp => 'Recorded as money to get back';

  @override
  String get detailRepaymentHelp => 'One or more loans were paid back';

  @override
  String get detailAddNote => 'Add';

  @override
  String get planTabPayments => 'Payments';

  @override
  String planMonthLeft(String month, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days left',
      one: '1 day left',
      zero: 'last day',
    );
    return '$month · $_temp0';
  }

  @override
  String get planBudgetSpent => 'Spent of budget';

  @override
  String planOf(String amount) {
    return 'of $amount';
  }

  @override
  String planBudgetCanSpend(String amount) {
    return 'You can spend $amount more this month';
  }

  @override
  String get planPaymentsMonthly => 'Fixed payments per month';

  @override
  String planNextPayment(String name, String when) {
    return 'Next: $name · $when';
  }

  @override
  String get planGoalsSaved => 'Saved in goals';

  @override
  String get analysisLeft => 'Left';

  @override
  String analysisComparison(String amount, String month) {
    return 'You spent $amount than in $month.';
  }

  @override
  String analysisLess(int percent) {
    return '$percent% less';
  }

  @override
  String analysisMore(int percent) {
    return '$percent% more';
  }

  @override
  String analysisSame(String month) {
    return 'You spent the same as in $month.';
  }

  @override
  String get analysisWhereTitle => 'Where it went';

  @override
  String get analysisNoSpending => 'No spending recorded this month.';

  @override
  String analysisCategoryShare(String amount, int percent) {
    return '$amount · $percent%';
  }

  @override
  String analysisLowestOn(String date, String amount) {
    return 'On $date you would have $amount';
  }

  @override
  String get analysisSimulatorTitle => 'Can we afford it?';

  @override
  String get analysisSimulatorEntry => 'Simulate a purchase';

  @override
  String get analysisAskSoon => 'Coming later';

  @override
  String get settingsMoney => 'Money';

  @override
  String get settingsApp => 'App';

  @override
  String get profileCardHelp => 'Name, photo and email';

  @override
  String get settingsPinActive => 'On';

  @override
  String get bankEmailRow => 'Bank email';

  @override
  String get accountMoreDetails => 'More details (credit limit)';

  @override
  String get formMoreDetails => 'More details';

  @override
  String get loanMoreDetails => 'More details (description and notes)';

  @override
  String get formTemplates => 'Templates';

  @override
  String get transactionSourceAccountLabel => 'Source account';

  @override
  String get transactionIncomeAccountLabel => 'Went to';

  @override
  String get transactionEdit => 'Edit transaction';

  @override
  String get transactionEditTitle => 'Edit transaction';

  @override
  String get transactionEditSave => 'Save changes';

  @override
  String get transactionEdited => 'Transaction updated';

  @override
  String get transactionBankLocked =>
      'From the bank: the amount and date stay, only the account can change.';

  @override
  String get financeErrorNotEditable =>
      'Only active income and expenses can be edited.';

  @override
  String get financeErrorImportedLocked =>
      'This came from the bank: only its account can change.';

  @override
  String get financeErrorLinkedMovement =>
      'This is linked to a fixed payment, an expected income or a split: its amount can\'t change.';

  @override
  String get availableBalanceBudget => 'In the monthly budget';

  @override
  String get availableScopeNote =>
      'Only monthly budget accounts count. Money saved in goals is covered first by the other accounts.';

  @override
  String get analysisByAccountTitle => 'Where it came from';

  @override
  String analysisAccountShare(String category, int percent) {
    return '$category · $percent %';
  }

  @override
  String get balanceAsOfLabel => 'Balance as of';

  @override
  String transactionBeforeConfirmed(String account, String date) {
    return 'This date is before the confirmed balance of $account ($date): NEXO treats it as included and won\'t change that balance. If it was the starting balance, change its date in “Update balance”.';
  }

  @override
  String transactionInConfirmedBalance(String account, String date) {
    return 'It\'s before the confirmed balance of $account ($date), so it\'s already included in that balance and doesn\'t change it. If it was the starting balance, change its date in “Update balance”.';
  }

  @override
  String get loanErrorNotSourceAccount =>
      'The repayment has to go back to the account the loan came from.';

  @override
  String get loanErrorAmountMismatch =>
      'The split has to add up to the income.';

  @override
  String get loanIncomeTitle => 'Loan repayment';

  @override
  String get loanIncomeSave => 'Save repayment';

  @override
  String loanIncomeSubtitle(String description, String amount, String date) {
    return 'Split “$description” ($amount, $date) among the loans it paid. It stops counting as income and each part goes back to the account its loan came from.';
  }

  @override
  String loanIncomeLoanInfo(String pending, String account) {
    return '$pending left · goes back to $account';
  }

  @override
  String loanIncomeShareMessage(String pending) {
    return 'How much of this income is for this loan. $pending left; 0 removes it.';
  }

  @override
  String loanIncomeLeft(String amount) {
    return '$amount left to split.';
  }

  @override
  String loanIncomeOver(String amount) {
    return '$amount over: take some off a loan.';
  }

  @override
  String get loanIncomeComplete => 'The whole income is split.';

  @override
  String loanIncomeDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repayments saved',
      one: 'Repayment saved',
    );
    return '$_temp0';
  }

  @override
  String get financeErrorLoanMovement =>
      'It\'s a loan movement: fix it from the loan (reverse the repayment or cancel the loan).';

  @override
  String get financeErrorHasDistribution =>
      'This income has an approved split plan: it can\'t be deleted.';

  @override
  String get financeErrorHasLaterPayment =>
      'This movement paid a fixed payment that already has later payments: it can\'t be deleted.';

  @override
  String get financeErrorNotSplittable =>
      'Only active income or expenses that didn\'t pay a fixed payment or have a split plan can be divided.';

  @override
  String get financeErrorSplitMismatch =>
      'The parts must add up exactly to the movement\'s amount.';

  @override
  String get financeErrorInvalidParts =>
      'Check the accounts: up to 10, no repeats (at least 2 when dividing).';

  @override
  String get financeErrorSplitLocked =>
      'It\'s part of a divided movement: change the division instead.';

  @override
  String get transactionDelete => 'Delete movement';

  @override
  String get transactionDeleteConfirmTitle => 'Delete this movement?';

  @override
  String transactionDeleteConfirmMessage(String description, String amount) {
    return '“$description” for $amount stops counting in balances, budget and statistics, and leaves Activity.';
  }

  @override
  String get transactionDeleteTransfer =>
      'All parts of the transfer are deleted.';

  @override
  String transactionDeleteSplit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count parts are deleted.',
      one: 'Its part is deleted.',
    );
    return '$_temp0';
  }

  @override
  String get transactionDeleteBank =>
      'It came from the bank: it won\'t come back when syncing.';

  @override
  String get transactionDeleteAction => 'Delete';

  @override
  String get transactionDeleteDone => 'Movement deleted';

  @override
  String get transactionLoanDeleteHelp =>
      'It belongs to a loan: to fix it, open the loan.';

  @override
  String get transactionDateTimeLabel => 'Date and time';

  @override
  String transactionDateTimeValue(String day, String time) {
    return '$day, $time';
  }

  @override
  String get transactionArrivedLabel => 'Arrived in NEXO';

  @override
  String get splitAction => 'Divide between accounts';

  @override
  String get splitChange => 'Change division';

  @override
  String get splitHelp => 'Have several accounts pay part of this amount.';

  @override
  String splitMessage(String total) {
    return 'Tap each account that pays: it takes what\'s left, then you can change the amount (0 removes it). Total: $total.';
  }

  @override
  String splitShareTitle(String account) {
    return 'What $account pays';
  }

  @override
  String get splitShareLabel => 'Amount';

  @override
  String splitLeft(String amount) {
    return '$amount left to assign.';
  }

  @override
  String splitOver(String amount) {
    return '$amount over: take some off an account.';
  }

  @override
  String get splitComplete => 'The whole amount is assigned.';

  @override
  String splitMinimum(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pick at least $count accounts.',
      one: 'Pick at least one account.',
    );
    return '$_temp0';
  }

  @override
  String get splitDone => 'Done';

  @override
  String get splitSaved => 'Division saved';

  @override
  String splitPartsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Divided between $count accounts',
      one: 'From one account',
    );
    return '$_temp0';
  }

  @override
  String splitAccounts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count accounts',
      one: '1 account',
    );
    return '$_temp0';
  }

  @override
  String get quickSplit => 'Divide';

  @override
  String get quickSplitMismatch =>
      'The parts don\'t add up to the amount: divide again.';

  @override
  String transferFromManyLabel(String account) {
    return 'From $account';
  }
}
