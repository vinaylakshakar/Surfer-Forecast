
//  AppLaunch.swift


import UIKit

class AppLaunch {

    // MARK:
    // MARK: Setup App on Launch
    class func setupAppLaunch() -> Void {
        setupAppRootView()
    }

    // MARK:
    // MARK: Set Root View
    class func setupAppRootView() -> Void {
        VersionCheck.shared.isUpdateAvailable() { hasUpdates in
          print("is update available: \(hasUpdates)")
        }
         if  UserDefaults.standard.value(forKey:"userID") != nil{
                   USER_ID = UserDefaults.standard.value(forKey:"userID") as? Int ?? 0
                   if USER_ID != 0{
                      getUserProfile(userID: USER_ID)
                      presentPostLogin()
                   }else{
                     presentLogin()
                   }
               }else{
                   presentLogin()
               }
    }

    class func presentWalkThrough() -> Void {

    }

    class func presentPostLogin() -> Void {
        let ViewController = _MAIN_STORYBOARD.instantiateViewController(withIdentifier: "TabBarController") as! UITabBarController
        ViewController.selectedIndex = 1
        _APP_DELEGATE.window?.rootViewController = ViewController
    }

    class func presentLogin() -> Void {
        let loginView = _MAIN_STORYBOARD.instantiateViewController(withIdentifier: "NavigationController")
        UIApplication.shared.keyWindow?.rootViewController = loginView
    }
    
    //MARK: API CALL TO GET USER PROFILE
   class func getUserProfile(userID:Int) {
        if let name = UserDefaults.standard.value(forKey: "name") as? String {
            if let email = UserDefaults.standard.value(forKey: "email") as? String {
                Events().setUserProfileAttributes(Event_Name: "LOGIN", name: name, email: email, userID: userID)
            }
        }
    }
}
