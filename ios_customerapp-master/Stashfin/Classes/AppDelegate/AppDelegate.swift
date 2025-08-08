//
//  AppDelegate.swift
//  Stashfin
//
//  Created by Mac on 17/12/20.
//  Copyright © 2019 Mac. All rights reserved.
//

import UIKit
import GooglePlaces
import GoogleMaps
import CoreData
import UserNotifications
import Firebase //use_frameworks! mandatory to use in Podfile to use Firebase
import FBSDKCoreKit
import FacebookCore
import GoogleSignIn
import Flutter

#if STASHFIN
import AppTrackingTransparency
#endif

class AppDelegate: UIResponder, UIApplicationDelegate {
    
    lazy var flutterEngine = FlutterEngine(name: "my flutter engine")

    private let gcmMessageIDKey = "gcm.message_id"
    
    internal var window: UIWindow?
    
    private var imageView = UIImageView()
    private var appInBackgroundDateTime: Date?
    var floatingButtonControl: FloatingButtonController?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        
        FirebaseApp.configure()
        FirebaseRemoteConfigManager.sharedInstance.fetchCloudValues()

        self.registerFirebaseRemoteNotifications(application: application)

        UserDefaults.standard.setSecret("sk.encryptedUserDefaults")
        
        intializeKeyboardManager()
        
        //invalidate session in offline mode functionality
        NotificationCenter.default.addObserver(self, selector: #selector(applicationDidTimeout(notif:)), name: NSNotification.Name(TIMERUIApplication.kApplicationDidTimeoutNotification), object: nil)
        
        UIApplication.shared.ignoreSnapshotOnNextApplicationLaunch()
        self.floatingButtonControl = FloatingButtonController()
        self.floatingButtonControl?.button.addTarget(self, action: #selector(AppDelegate.floatingButtonWasTapped), for: .touchUpInside)

        CommonHandler.shared().loginNavController = AppDelegate.instance.window?.rootViewController as? UINavigationController
        CommonHandler.shared().currentNavController = CommonHandler.shared().loginNavController
        
        if let launchOptions = launchOptions, let userInfo = launchOptions[UIApplication.LaunchOptionsKey.remoteNotification] {
            //opened from a push notification when the app is closed
            self.perform(#selector(pushNotificationActionsOnTap), with: userInfo, afterDelay: 0.1)
        }
        
        if let path = Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist"), let nsDictionary = NSDictionary(contentsOfFile: path) {
            
            if let clientID = nsDictionary["CLIENT_ID"] as? String {
                // Initialize Google sign-in
                GIDSignIn.sharedInstance().clientID = clientID
                GIDSignIn.sharedInstance().delegate = self
            }
            if let apiKey = nsDictionary["API_KEY"] as? String {
                // For Google Maps
                GMSPlacesClient.provideAPIKey(apiKey)
                GMSServices.provideAPIKey(apiKey)
            }
        }
        
#if STASHFIN
        //For Facebook - App Events Logging/Tracking
        ApplicationDelegate.shared.application(application, didFinishLaunchingWithOptions: launchOptions)
#endif

        return true
    }

    func prepareMethodChannel(flutterVC: FlutterViewController) {
        let deviceChannel = FlutterMethodChannel(name: "com.stashfin.android", binaryMessenger: flutterVC.binaryMessenger)

        deviceChannel.setMethodCallHandler({(call: FlutterMethodCall, result: @escaping FlutterResult) -> Void in
            
            print("Flutter method::::::::::",call.method)
            
            switch call.method {
            case "auth_token":
                result(CommonUtils.shared().getValidatedString(string: CommonUtils.shared().getDataFromSecretUserDefault(key: UserDefaultKey.AUTH_TOKEN)))
            
            case "device_id":
                result(CommonUtils.shared().getDeviceID())

            case "device_version":
                result(ServiceUrl.API_VERSION)

            case "version":
                result("v2")

            case "isLoanPending":
                result(!(StoredData.shared().loginDataModel?.all_loan_paid ?? false))

            case "isNotificationMuted":
                result(StoredData.shared().loginDataModel?.mute_notification ?? false)

            case "setNotificationMuted":
                if let isMute = call.arguments as? Bool {
                    StoredData.shared().setMuteNotification(val: !isMute)
                }
                result(true)

            case "localizationCode":
                result("en")

            case "platformType":
                result(CommonUtils.shared().getSourceOS())

            case "environment":
                result(ServiceUrl.TESTING_MODE ? "dev" : "prod")

            case "toast":
                if let message = call.arguments as? String {
                    CommonAlert.shared().showAlert(message: message)
                }
                result(true)

            case "analytics":
                if let arguments = call.arguments as? [String : String], let event = arguments["event_name"] {
                    CommonHandler.shared().logFBAndAnalyticsEvent(eventName: event)
                }
                result(true)

            case "crashlytics":
                //Firebase crashlytics logging
                if let message = call.arguments as? String {
                    Crashlytics.crashlytics().setCustomValue("Flutter Exception StackTrace: \(message)", forKey: "crashlytics")
                }
                
            default:
                result(FlutterMethodNotImplemented)
            }
        })
    }
    
    @objc func floatingButtonWasTapped() {
        CommonHandler.shared().chatCallBackAction()
    }
    
    //  MARK: - APP Life cycle methods
    
    func applicationWillResignActive(_ application: UIApplication) {
        
        self.appInBackgroundDateTime = Date()
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        
        self.appInBackgroundDateTime = Date()
        self.imageView = UIImageView(frame: AppDelegate.instance.window!.bounds)
        
#if SENTINEL
        self.imageView.image = UIImage(named: "Splash")
#else
        self.imageView.image = UIImage(named: "splash_new") // assuming whiteImage is your splash image's name
#endif
        UIApplication.shared.keyWindow?.subviews.last?.addSubview(self.imageView)
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {        
        self.imageView.removeFromSuperview()
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        
        let interval = Date().timeIntervalSince(self.appInBackgroundDateTime ?? Date())/60
        let timeoutvalue = TIMERUIApplication.kApplicationTimeoutInMinutes
        
        if interval >= timeoutvalue {
            CommonAlert.shared().showOfflineAlert()
        }
        
#if STASHFIN
        //For Facebook - App Events Logging/Tracking
        // Delay execution of block
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.requestTracking()
        }
#endif
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        NotificationCenter.default.removeObserver(self, name: NSNotification.Name.reachabilityChanged, object: nil)
    }
   
#if STASHFIN
    
    //MARK: - For Facebook - App Events Logging/Tracking
    //https://developers.facebook.com/docs/app-events/getting-started-app-events-ios

    private func requestTracking() {
        if #available(iOS 14, *) {
            ATTrackingManager.requestTrackingAuthorization { status in
                switch status {
                case .authorized:
                    self.setConfigurationForFacebookAppEvents(enabled: true)

                case .denied:
                    self.setConfigurationForFacebookAppEvents(enabled: false)

                default:
                    self.setConfigurationForFacebookAppEvents(enabled: false)
                }
            }
        }
        else {
            setConfigurationForFacebookAppEvents(enabled: true)
        }
    }
    
    private func setConfigurationForFacebookAppEvents(enabled: Bool) {
        Settings.shared.isAutoLogAppEventsEnabled = enabled
        Settings.shared.isAdvertiserIDCollectionEnabled = enabled
        Settings.shared.isAdvertiserTrackingEnabled = enabled
        
        Settings.shared.enableLoggingBehavior(.appEvents)
        Settings.shared.enableLoggingBehavior(.networkRequests)
        Settings.shared.enableLoggingBehavior(.accessTokens)
        
        if enabled {
            ApplicationDelegate.initialize()
        }
    }
    
    /*
     https://github.com/facebook/facebook-ios-sdk/issues/1667
     
     Note - Run facebook app in background along with your app. Tracking should be enabled on both apps (facebook app and your app on which you're testing events). You can enable it manually from app's settings > Allow Tracking > On
     
     
     https://github.com/facebook/facebook-ios-sdk/issues/2068

     FBSDKLog: FBSDKAppEvents: Recording event @ 1674115303.000000: {
         "_eventName" = UserLoggenIn;
         "_logTime" = 1674115303;
         "_ui" = UINavigationController;
     }

     FBSDKLog: FBSDKAppEvents: Flushed @ 1674115317.000000, 1 events due to 'Timer' - {
         "advertiser_id" = "4412BBF2-84AC-4BE1-BACC-C65931B7CADA";
         "advertiser_id_collection_enabled" = 1;
         "advertiser_tracking_enabled" = 1;
         "anon_id" = "XZD3A4184E-7D5D-40CD-94A9-5491E48362F7";
         "application_tracking_enabled" = 1;
         "custom_events" = "[{\"_logTime\":1674115303,\"_ui\":\"UINavigationController\",\"_eventName\":\"UserLoggenIn\"}]";
         event = "CUSTOM_APP_EVENTS";
         extinfo = "[\"i2\",\"com.Stashfin.iOS\",\"1\",\"5.4.7\",\"16.1.1\",\"iPhone11,8\",\"en_IN\",\"IST\",\"Jio\",414,896,\"2.00\",6,60,4,\"Asia\\/Kolkata\"]";
         ud = "{}";
         "url_schemes" = "[\"fb584140671944608\",\"com.googleusercontent.apps.442977242723-6sffse2e726i98d5thhh1s3656gm8ng3\"]";
     }
     Events: [
       {
         "event" : {
           "_logTime" : 1674115303,
           "_ui" : "UINavigationController",
           "_eventName" : "UserLoggenIn"
         },
         "isImplicit" : false
       }
     ]
     Flush Result : Success

     */
    
#endif
    
    //MARK: -
    
    @objc public class var instance: AppDelegate {
        return UIApplication.shared.delegate as! AppDelegate
    }
    
    func getTopPadding() -> CGFloat {
        if #available(iOS 11.0, *) {
            if let window = UIApplication.shared.keyWindow {
                return window.safeAreaInsets.top
            }
        }
        return 20 //status bar height
    }
    
    func getBottomPadding() -> CGFloat {
        if #available(iOS 11.0, *) {
            if let window = UIApplication.shared.keyWindow {
                return window.safeAreaInsets.bottom
            }
        }
        return 0
    }
    
    //MARK: - For FB or Google Login
    
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        
        if url.scheme?.hasPrefix("fb") == true {
            ApplicationDelegate.shared.application(app, open: url, sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String, annotation: options[UIApplication.OpenURLOptionsKey.annotation])
        }
        else if url.scheme?.contains("google") == true {
            return GIDSignIn.sharedInstance().handle(url)
        }
        
        return true
    }
    
    //MARK: - Firebase Dynamic Links For Deep Linking - when an external URL is hit
    
    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        guard let incommingURL = userActivity.webpageURL else { return false }
        shareLinkHandling(incommingURL)
        return true
    }
    
    //NOTE - Dynamic/ Deep link works only in device so in order to test the link in simulator Use terminal command -
    //xcrun simctl openurl booted https://stash.page.link/idd126
    //If Stashfin and Sentinel both apps are installed then link will open same app which was opened first with that link. So use any one app at a time to test.
    //In order the universal/ depp link to work, apple-app-site-association file must be present at server (https://medium.com/@sachinkhard/universal-link-or-deep-linking-in-ios-2c898e12df38)
    
    fileprivate func shareLinkHandling(_ dynamicLink: URL) {
        
        //Short Dynamic Link - https://stash.page.link/idd126
        DynamicLinks.dynamicLinks().handleUniversalLink(dynamicLink) { (deepLink, error) in
            // Handle the deep link here.
            //Deep Link - https://www.stashfin.com/campaign?utm_source=idd126
            //Long Dynamic Link - https://stash.page.link/?link=https://www.stashfin.com/campaign?utm_source%3Didd126&apn=com.stashfin.sentinel&isi=1577702221&ibi=com.Stashfin.iOS.Sentinal&utm_campaign=idd126&utm_medium=idd126&utm_source=idd126&efr=1
            
            var pathUrl = ""
            
            if let path = deepLink?.url?.absoluteString.removingPercentEncoding {
                pathUrl = path
            }
            else if let path = dynamicLink.absoluteString.removingPercentEncoding {
               //Error: Deep Link does not contain valid required params. Means this is normal url i.e. https://www.stashfin.com/campaign?redirect_page=ongoing_emi&tab=3
                pathUrl = path
            }
            
            if let code = AppDelegate.instance.getQueryStringParameter(url: pathUrl, param: "utm_source") {
                //Note - REFERRAL_CODE key is used to autofill either referral code in stashfin app or sales code in sentinel app
                CommonUtils.shared().saveData(value: code, key: UserDefaultKey.REFERRAL_CODE)
            }
            if let redirectPage = AppDelegate.instance.getQueryStringParameter(url: pathUrl, param: "redirect_page"), let tab = AppDelegate.instance.getQueryStringParameter(url: pathUrl, param: "tab") {
             
                self.deepLinkNavigationActions(redirectPage:redirectPage, tab: tab)
            }
        }
    }
    
    func getQueryStringParameter(url: String, param: String) -> String? {
        guard let url = URLComponents(string: url) else { return nil }
        return url.queryItems?.first(where: { $0.name == param })?.value
    }
    
    //  MARK: - DeepLink Navigation Actions

    private func deepLinkNavigationActions(redirectPage: String, tab: String) {
        
        //Deep Link - https://www.stashfin.com/campaign?redirect_page=ongoing_emi&tab=3
        
        if StoredData.shared().isLoggedIn {
            CommonHandler.shared().deepLinkPushNotificationNavigation(redirectionPage: redirectPage, tab: tab)
        }
        else {
            //Save and after MPIN login redirect
            StoredData.shared().setDeepLinkInfo(deepLinkInfo: StoredData.DeepLinkInfo(redirectPage: redirectPage, tab: tab))
        }
    }
    
    //MARK: - Firebase Push Notification
    
    private func registerFirebaseRemoteNotifications(application: UIApplication) {
        // [START set_messaging_delegate]
        Messaging.messaging().delegate = self
        // [END set_messaging_delegate]
        
        // Register for remote notifications. This shows a permission dialog on first run, to
        // show the dialog at a more appropriate time move this registration accordingly.
        // [START register_for_notifications]
        if #available(iOS 10.0, *) {
            // For iOS 10 display notification (sent via APNS)
            UNUserNotificationCenter.current().delegate = self
            
            let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
            
            UNUserNotificationCenter.current().requestAuthorization(options: authOptions, completionHandler: {_, _ in })
        }
        else {
            let settings: UIUserNotificationSettings = UIUserNotificationSettings(types: [.alert, .badge, .sound], categories: nil)
            application.registerUserNotificationSettings(settings)
        }
        
        application.registerForRemoteNotifications()
        // [END register_for_notifications]
    }
    
    // [START receive_message]
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any]) {
        // If you are receiving a notification message while your app is in the background,
        // this callback will not be fired till the user taps on the notification launching the application.
        // TODO: Handle data of notification
        // With swizzling disabled you must let Messaging know about the message, for Analytics
        // Messaging.messaging().appDidReceiveMessage(userInfo)
        // Print message ID.
        if let messageID = userInfo[gcmMessageIDKey] {
            print("didReceiveRemoteNotification Message ID: \(messageID)")
        }
        
        // Print full message.
        print(userInfo)
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any],
                     fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        // If you are receiving a notification message while your app is in the background,
        // this callback will not be fired till the user taps on the notification launching the application.
        // TODO: Handle data of notification
        // With swizzling disabled you must let Messaging know about the message, for Analytics
        // Messaging.messaging().appDidReceiveMessage(userInfo)
        // Print message ID.
        if let messageID = userInfo[gcmMessageIDKey] {
            print("didReceiveRemoteNotification userInfo Message ID: \(messageID)")
        }
        
        // Print full message.
        print(userInfo)
        
        completionHandler(UIBackgroundFetchResult.newData)
    }
    // [END receive_message]
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        print("Unable to register for remote notifications: \(error.localizedDescription)")
    }
    
    // This function is added here only for debugging purposes, and can be removed if swizzling is enabled.
    // If swizzling is disabled then this function must be implemented so that the APNs token can be paired to
    // the FCM registration token.
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        print("APNs token retrieved: \(deviceToken)")
        
        // With swizzling disabled you must set the APNs token here.
        // Messaging.messaging().apnsToken = deviceToken
        Webservices.shared().updateFirebaseTokenForNonRegisteredUser()
    }
    
    //  MARK: - Push Notification Actions On Tap

    @objc private func pushNotificationActionsOnTap(userInfo: [AnyHashable: Any])
    {
        if StoredData.shared().isLoggedIn {
            CommonHandler.shared().handlePushNotificationRedirection(redirectionPage: userInfo["gcm.notification.redirection_page"],
                                                                     notifiationID: userInfo["gcm.notification.id"],
                                                                     type: "1",
                                                                     videoURL: userInfo["gcm.notification.video"])
        }
        else {
            StoredData.shared().setAPNSNotificationInfo(notificationInfo: StoredData.APNSNotificationInfo(notificationID: userInfo["gcm.notification.id"], redirectionPage: userInfo["gcm.notification.redirection_page"], videoURL: userInfo["gcm.notification.video"], type: "1"))
        }
    }
    
    //  MARK: - IQKeyboardManager
    
    private func intializeKeyboardManager() {
        //Enabling keyboard manager
        IQKeyboardManager.shared()?.isEnabled = true
        
        IQKeyboardManager.shared()?.keyboardDistanceFromTextField = 25
        //Enabling autoToolbar behaviour. If It is set to NO. You have to manually create UIToolbar for keyboard.
        IQKeyboardManager.shared()?.isEnableAutoToolbar = true
        
        //Setting toolbar behavious to IQAutoToolbarBySubviews. Set it to IQAutoToolbarByTag to manage previous/next according to UITextField's tag property in increasing order.
        IQKeyboardManager.shared()?.toolbarManageBehaviour = IQAutoToolbarBySubviews
        
        //Resign textField if touched outside of UITextField/UITextView.
        IQKeyboardManager.shared()?.shouldResignOnTouchOutside = true
        
        //Giving permission to modify TextView's frame
        IQKeyboardManager.shared()?.canAdjustTextView = true
    }
    
    // MARK: - SESSION INVALIDATE IN OFFLINE MODE
    
    @objc func applicationDidTimeout(notif: NSNotification)
    {
        CommonAlert.shared().showAlertForInvalidSession()
    }
    
    // MARK: - Core Data stack
    
    lazy var persistentContainer: NSPersistentContainer = {
        /*
         The persistent container for the application. This implementation
         creates and returns a container, having loaded the store for the
         application to it. This property is optional since there are legitimate
         error conditions that could cause the creation of the store to fail.
         */
        
        let container = NSPersistentContainer(name: "StashFin")
        
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                
                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()
    
    // MARK: - Core Data Saving support
    
    func getContext() -> NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    func saveContext () {
        let context = persistentContainer.viewContext
        if context.hasChanges {
            do {
                try context.save()
            }
            catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
}

// MARK:- Google Signin

extension AppDelegate: GIDSignInDelegate {
    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!, withError error: Error!) {
        if let error = error {
            if (error as NSError).code == GIDSignInErrorCode.hasNoAuthInKeychain.rawValue {
                print("The user has not signed in before or they have since signed out.")
            }
            else {
                print("\(error.localizedDescription)")
            }
            return
        }
        
        // Perform any operations on signed in user here.
        StoredData.shared().setSocialLoginData(model: StoredData.SocialLoginModel(email: user.profile.email, name: user.profile.name, profilePic: user.profile.imageURL(withDimension: 200).absoluteString, social_source: "google", social_id: user.authentication.idToken))
        
        // Post notification after user successfully sign in
        NotificationCenter.default.post(name: .GoogleSignInCompleted, object: nil)
    }
}

// MARK:- Notification names
extension Notification.Name {
    
    // Notification when user successfully sign in using Google
    static var GoogleSignInCompleted: Notification.Name {
        return .init(rawValue: #function)
    }
}

// [START ios_10_message_handling]
@available(iOS 10, *)
extension AppDelegate : UNUserNotificationCenterDelegate {
    
    //Called when application is in foreground and notification received
    // Receive displayed notifications for iOS 10 devices.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfo = notification.request.content.userInfo
        
        // With swizzling disabled you must let Messaging know about the message, for Analytics
        // Messaging.messaging().appDidReceiveMessage(userInfo)
        // Print message ID.
        if let messageID = userInfo[gcmMessageIDKey] {
            print("willPresent notification Message ID: \(messageID)")
        }
        
        // Print full message.
        print(userInfo)
        
        completionHandler([[.alert, .sound]])
    }
    
    //Called on click of notification
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        // Print message ID.
        if let messageID = userInfo[gcmMessageIDKey] {
            print("didReceive response Message ID: \(messageID)")
        }
        
        // With swizzling disabled you must let Messaging know about the message, for Analytics
        // Messaging.messaging().appDidReceiveMessage(userInfo)
        // Print full message.
        print(userInfo)
        
        completionHandler()
        
        self.pushNotificationActionsOnTap(userInfo: userInfo)
    }
}
// [END ios_10_message_handling]

extension AppDelegate : MessagingDelegate {
    // [START refresh_token]
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        print("Firebase registration token: \(String(describing: fcmToken))")
        
        let dataDict:[String: String] = ["token": fcmToken ?? ""]
        NotificationCenter.default.post(name: Notification.Name("FCMToken"), object: nil, userInfo: dataDict)
        // TODO: If necessary send token to application server.
        // Note: This callback is fired at each app startup and whenever a new token is generated.
        
        Webservices.shared().updateFirebaseTokenForNonRegisteredUser()
    }
    // [END refresh_token]
}


/*Notification received from https://console.firebase.google.com/u/0/project/stashfin-92895/notification/compose
 
 [AnyHashable("gcm.message_id"): 1608201495684390, AnyHashable("fcm_options"): {
 image = "https://res.cloudinary.com/demo/image/upload/w_200/lady.jpg";
 }, AnyHashable("google.c.a.c_id"): 6763378857815972837, AnyHashable("google.c.a.ts"): 1608201495, AnyHashable("google.c.a.udt"): 0, AnyHashable("aps"): {
 alert =     {
 body = "Notification text";
 title = Test;
 };
 "mutable-content" = 1;
 }, AnyHashable("google.c.sender.id"): 1092105336957, AnyHashable("gcm.n.e"): 1, AnyHashable("google.c.a.e"): 1]
 
 
 Notification received from Postman
 
 [AnyHashable("gcm.notification.priority"): high, AnyHashable("fcm_options"): {
 image = "https://res.cloudinary.com/demo/image/upload/w_200/lady.jpg";
 }, AnyHashable("gcm.notification.type"): 1, AnyHashable("google.c.a.e"): 1, AnyHashable("gcm.notification.redirection_page"): Pay Now, AnyHashable("gcm.message_id"): 1608203147102921, AnyHashable("gcm.notification.video"): , AnyHashable("aps"): {
 alert =     {
 body = "This is My FCM notification that displays Emoji, Text and Image \Ud83d\Ude0a";
 title = "FCM Notification";
 };
 "mutable-content" = 1;
 sound = default;
 }, AnyHashable("google.c.sender.id"): 1092105336957]
 
 
 
 
 
 Notification body sent from Postman
 
 {
 "registration_ids": [
 "cY-5xZftq07gmZppx2n7WA:APA91bEaZUWFkcwYpu7PGTdScHevXRVZT4dIoyrq_f5e_X5ODRjrBWPrP82U7infOjpfpvQBo9y-UZhhSBDWKqlrn4USl09rnMWJTGHybCHRpQ4lfndfqcMu4YJDR_UEepyqMJ3sehTx"
 ],
 "notification": {
 "priority": "high",
 "body": "This is SK FCM notification that displays Emoji, Text and Image",
 "type": 1,
 "image": "https://res.cloudinary.com/demo/image/upload/w_200/lady.jpg",
 "sound": "default",
 "title": "FCM Notification",
 "title_emoji": "e1",
 "body_emoji": "e1,e20,e41",
 "video": "",
 "redirection_page": "Pay Now",
 "id": "414",
 "mutable_content": 1
 }
 }
 
 Notification received from Postman - on tap of notification
 
 [AnyHashable("gcm.notification.priority"): high,
 AnyHashable("gcm.notification.redirection_page"): Pay Now,
 AnyHashable("google.c.a.e"): 1,
 AnyHashable("gcm.notification.video"): ,
 AnyHashable("google.c.sender.id"): 1092105336957,
 AnyHashable("gcm.notification.type"): 1,
 AnyHashable("fcm_options"): {
 image = "https://res.cloudinary.com/demo/image/upload/w_200/lady.jpg";
 },
 AnyHashable("gcm.notification.body_emoji"): e1,e20,e41,
 AnyHashable("aps"): {
 alert =     {
 body = "This is SK FCM notification that displays Emoji, Text and Image";
 title = "FCM Notification";
 };
 "mutable-content" = 1;
 sound = default;
 },
 AnyHashable("gcm.message_id"): 1608221101617475,
 AnyHashable("gcm.notification.id"): 414,
 AnyHashable("gcm.notification.title_emoji"): e1]
 */
