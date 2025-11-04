//
//  AppDelegate.swift
//  surfable
//
//  Created by Silstone Group on 19/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import iProgressHUD
import FBSDKCoreKit
import FBSDKLoginKit
import UserNotifications
import Firebase
import Fabric
import Mixpanel
import Segment_MoEngage
import Segment_Mixpanel
import Segment_Branch
import MoEngage
import Branch
import Purchases
//import Analytics

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate ,UNUserNotificationCenterDelegate {
    
    var window: UIWindow?
    
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        FirebaseApp.configure()
        Fabric.sharedSDK().debug = true
        if #available(iOS 13.0, *) {
            UIWindow.appearance().overrideUserInterfaceStyle = .light
        }
        UITabBar.appearance().backgroundColor = UIColor.clear
        
        
        
    //MARK: REMOVE FOR PRODUCTION
        // if you are using the TEST key
        Branch.setUseTestBranchKey(true)
       // Branch.getInstance().validateSDKIntegration()
        // listener for Branch Deep Link data
        Branch.getInstance().initSession(launchOptions: launchOptions) { (params, error) in
             // do stuff with deep link data (nav to page, display content, etc)
            print(params as? [String: AnyObject] ?? {})
        }
        
        MoEngage.setAppGroupID("group.com.silstone.surferforecast.MoEngage")
         
        // Segment integration
        let config = SEGAnalyticsConfiguration(writeKey:"TZk6T30d0foYhS8dpbcmV5O2ZKexdfos")
        config.trackApplicationLifecycleEvents = true
        config.recordScreenViews = true
        config.trackDeepLinks = true
        config.use(SEGMoEngageIntegrationFactory.instance())
        config.use(SEGMixpanelIntegrationFactory.instance())
        config.use(BNCBranchIntegrationFactory.instance())
        
        SEGAnalytics.setup(with: config)
        //SEGAnalytics.debug(false)
       
        //MO-ENGAGE integration
        if #available(iOS 10.0, *) {
            MoEngage.sharedInstance().registerForRemoteNotification(withCategories: nil, withUserNotificationCenterDelegate: self)
        } else {
            MoEngage.sharedInstance().registerForRemoteNotificationForBelowiOS10(withCategories: nil)
        }
        
        // Revenue Cat
        Purchases.debugLogsEnabled = true
        Purchases.configure(withAPIKey: "dxRkZxlfzPMcQJcpnAMcIrsOInVtiWTB", appUserID: "186")
//        Purchases.debugLogsEnabled = true
//        Purchases.configure(withAPIKey: "dxRkZxlfzPMcQJcpnAMcIrsOInVtiWTB")//DXIDpBidnCRnQMsocwjmqNbZIvIQnaAQ")
        
       // SetUp UNUserNotification
       setUpUN(application: application)
        AppLaunch.setupAppLaunch()
        return true
    }
    
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        return Branch.getInstance().application(app, open: url, options: options)
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
      // handler for Universal Links
        return Branch.getInstance().continue(userActivity)
    }

    
    //    func application(_ application: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
    //
    //        let handled: Bool = ApplicationDelegate.shared.application(application, open: url, sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String, annotation: options[UIApplication.OpenURLOptionsKey.annotation])
    //        // Add any custom logic here.
    //        return handled
    //    }
    
    //    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
    func application(_ application: UIApplication,  didReceiveRemoteNotification userInfo: [AnyHashable : Any],  fetchCompletionHandler completionHandler: (UIBackgroundFetchResult) -> Void) {
        
        //Call only if MoEngageAppDelegateProxyEnabled is NO
        Branch.getInstance().handlePushNotification(userInfo)
        MoEngage.sharedInstance().didReceieveNotificationinApplication(application, withInfo: userInfo, openDeeplinkUrlAutomatically: true)
        print(userInfo)
        let Info = userInfo["aps"] as! NSDictionary
        BadgeCount = Info["badge"] as? Int ?? 0
        
        if let currentBadgeValue = UserDefaults.standard.value(forKey: "BadgeCount"){
            BadgeCount = currentBadgeValue as! Int + BadgeCount
        }else{
            BadgeCount = 1 + BadgeCount
        }
        UserDefaults.standard.set(BadgeCount, forKey: UserDefaultKeys._BadgeCount.rawValue)
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationsKeys._notificationBadgeCount.rawValue), object: nil)
        application.applicationIconBadgeNumber = BadgeCount
        
        if application.applicationState == .active {
            print("active")
            //app is currently active, can update badges count here
        } else if application.applicationState == .background {
            print("background")
            //app is in background, if content-available key of your notification is set to 1, poll to your backend to retrieve data and update your interface here
        } else if application.applicationState == .inactive {
            print("inactive")
            //app is transitioning from background to foreground (user taps notification), do what you need when user taps here
        }
        completionHandler(.newData)
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        
        
        //        print(response.notification.request.content.userInfo)
        //        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        //        let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
        //        let ViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarController") as! UITabBarController
        //        ViewController.selectedIndex = 3
        //        appDelegate.window?.rootViewController = ViewController
        
        //Call only if MoEngageAppDelegateProxyEnabled is NO
        MoEngage.sharedInstance().userNotificationCenter(center, didReceive: response)
        
        //Custom Handling of notification if Any
        let pushDictionary = response.notification.request.content.userInfo
        print(pushDictionary)
        completionHandler()
        
    }
    @available(iOS 10.0, *)
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        
        //This is to only to display Alert and enable notification sound
        completionHandler([.sound,.alert])
        
    }
    //    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void)
    //    {
    //        // print("Handle push from foreground")
    //        // custom code to handle push while app is in the foreground
    //
    ////        print("\(notification.request.content.userInfo)")
    ////        BadgeCount = notification.request.content.badge as! Int
    ////        if let currentBadgeValue = UserDefaults.standard.value(forKey: "BadgeCount"){
    ////            BadgeCount = currentBadgeValue as! Int + BadgeCount
    ////        }
    ////         UserDefaults.standard.set(BadgeCount, forKey: "BadgeCount")
    ////      NotificationCenter.default.post(name: NSNotification.Name(rawValue: "notificationBadgeCount"), object: nil)
    //
    //        completionHandler([.alert, .badge, .sound])
    //    }
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        
        let deviceTokenString = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        print("deviceToken: \(deviceTokenString)" )
        MoEngage.sharedInstance().setPushToken(deviceToken)
        UserDefaults.standard.set(deviceTokenString, forKey:UserDefaultKeys._device_token.rawValue)
        UserDefaults.standard.synchronize()
    }
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        MoEngage.sharedInstance().didFailToRegisterForPush()
    }
    func application(_ application: UIApplication, didRegister notificationSettings: UIUserNotificationSettings) {
      //Call only if MoEngageAppDelegateProxyEnabled is NO
        MoEngage.sharedInstance().didRegister(for: notificationSettings)
    }
    func applicationWillResignActive(_ application: UIApplication) {
        // Sent when the application is about to move from active to inactive state. This can occur for certain types of temporary interruptions (such as an incoming phone call or SMS message) or when the user quits the application and it begins the transition to the background state.
        // Use this method to pause ongoing tasks, disable timers, and invalidate graphics rendering callbacks. Games should use this method to pause the game.
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
        // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        // Called as part of the transition from the background to the active state; here you can undo many of the changes made on entering the background.
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
        Events().APP_EXIT(LAST_EXIT_TIME: Date())
    }
    func setUpUN(application: UIApplication) {
         if #available(iOS 10.0, *) {
                   // For iOS 10 display notification (sent via APNS)
                   UNUserNotificationCenter.current().delegate = self
                   let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
                   UNUserNotificationCenter.current().requestAuthorization(
                       options: authOptions,
                       completionHandler: {granted, error in
                           if granted{
                               print("notification Request authorization succeeded!")
                               UserDefaults.standard.set("true", forKey:UserDefaultKeys._notificationStatus.rawValue)
                               UserDefaults.standard.synchronize()
                           }else{
                               print("Request authorization failed!")
                               UserDefaults.standard.set("false", forKey:UserDefaultKeys._notificationStatus.rawValue)
                               UserDefaults.standard.synchronize()
                           }
                   })
               }else{
                   let settings: UIUserNotificationSettings =
                       UIUserNotificationSettings(types: [.alert, .badge, .sound], categories: nil)
                   application.registerUserNotificationSettings(settings)
               }
               application.registerForRemoteNotifications()
    }
}

