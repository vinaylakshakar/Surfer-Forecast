//
//  AppConstants.swift

//

import UIKit

typealias blockCompletedWithStatus = (Bool) -> Void
typealias blockCompletedWith = (Bool, String) -> Void
typealias completionHandlerWithResponseData = (Bool, Any?, String) -> Void

let _APP_DELEGATE   =   UIApplication.shared.delegate as! AppDelegate
let _APP_MANAGER    =   AppManager.shared
let _MAIN_STORYBOARD =  UIStoryboard(name: "Main", bundle: nil)

let _PLATFORM       =   "iOS"
var _APP_VERSION:String { return Bundle.main.infoDictionary?["CFBundleShortVersionString"] as! String }
var _iOS_VERSION:String { return UIDevice.current.systemVersion }
var _DEVICE_ID:String   { return _APP_MANAGER.deviceUniqueKey }
//var _FCM_TOKEN:String   { return UserDefaults.standard.value(forKey: _fcmToken) as! String }

enum LoginType: String {
    case GOOGLE = "INSTAGRAM"
    case EMAIL_BASED = "EMAIL_BASED"
    case FACEBOOK = "FACEBOOK"
    case APPLE = "APPLE"
}

enum UserDefaultKeys : String {
    case _isUserLoggedIn       =   "isUserLoggedIn"
    case _loginType            =   "loginType"
    case _fcmToken             =   "fcmToken"
    case _isNewUser            =   "isNewUser"
    case _BadgeCount           =   "BadgeCount"
    case _ImgUrl               =   "ImgUrl"
    case _name                 =   "name"
    case _notificationStatus   =   "notificationStatus"
    case _email                =   "email"
    case _userID               =   "userID"
    case _tutorialSeen         =   "tutorialSeen"
    case _device_token         =    "device_token"
}

enum NotificationsKeys : String {
    
    case _favouriteAdded           =   "favouriteAdded"
    case _triggeredalert           =   "triggeredalert"
    case _managealert              =   "managealert"
    case _notificationBadgeCount   =   "notificationBadgeCount"
    case  _updateView              =   "updateView"
    case _refreshListLocation      =   "refreshListLocation"
    case _GetAllCountriesAndLocation = "GetAllCountriesAndLocation"
}

enum MessageType {
    case error
    case success
    case none
}

enum AlertScreenType {
    case WithNormalNaigation
    case WithLargeTitleTextNavigation
    case WithoutNavigation
    case None
}

enum AlertType {
    case nomal
    case progress
    case None
}

enum WebViewType : String {
    case Terms_Privacy = "terms_privacy"
    case Security = "security"
    case Help = "help"
    case About = "about"
}

func delay(_ delay:Double, closure:@escaping ()->()) {
    DispatchQueue.main.asyncAfter(
        deadline: DispatchTime.now() + Double(Int64(delay * Double(NSEC_PER_SEC))) / Double(NSEC_PER_SEC), execute: closure)
}

