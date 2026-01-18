import 'package:houzi_package/files/hive_storage_files/hive_storage_manager.dart';
import 'package:houzi_package/models/user/user_login_info.dart';

const String oneSignalNotificationData = "one_signal_notification_data";

const String notificationSavedSearches = "matching_submissions";
const String notificationListingExpired = "listing_expired";
const String notificationListingDisapproved = "listing_disapproved";
const String notificationListingApproved = "listing_approved";

const String notificationNewReview = "review";
const String notificationNewListingSubmission = "admin_free_submission_listing";
const String notificationUpdatedListingSubmission = "admin_update_listing";
const String notificationReviewReport= "review_report";
const String notificationScheduleTour = "property_schedule_tour";
const String notificationAgentContact = "property_agent_contact";
const String notificationNewInquiry = "inquiry";
const String notificationContactRealtor = "contact_realtor";
const String notificationMessages = "messages";

const String notificationFreeSubmissionListing = "free_submission_listing";
const String notificationPurchaseActivePack = "purchase_activated_pack";


class OneSignalConfig {
  static void initPlatformState() {
    // OneSignal removed
  }

  static void loginOneSignal({required String externalUserId}) {
    // OneSignal removed
  }

  static void oneSignalLoginFunc(UserLoginInfo info) {
    // OneSignal removed
  }

  static void logoutOneSignal() {
    // OneSignal removed
  }

  static void clearGroupedNotificationForGroupId(String groupId) {
    // OneSignal removed
  }

  static void clearNotificationData() {
    HiveStorageManager.deleteData(key: oneSignalNotificationData);
  }
}
