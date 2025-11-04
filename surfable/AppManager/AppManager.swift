//
//  AppManager.swift
//  HelpingHand
//
//  Created by Mohit Goyal on 20/09/19.
//  Copyright © 2019 Mohit Goyal. All rights reserved.
//

import UIKit
import FBSDKLoginKit
import FBSDKShareKit


class AppManager {
    static let shared = AppManager()
    
    let userDefaults = UserDefaults.standard
    
    // MARK: App level variables
    var deviceUniqueKey: String!
    
    var isUserLoggedIn: Bool { return UserDefaults.standard.bool(forKey:UserDefaultKeys._isUserLoggedIn.rawValue) }
    var isUserTutorialViewed: Bool { return UserDefaults.standard.bool(forKey:UserDefaultKeys._tutorialSeen.rawValue) }
    var currentUserLoginType: String { return UserDefaults.standard.string(forKey:UserDefaultKeys._loginType.rawValue) ?? "" }
//    var TERMS_OF_USE_URL: String { return AppInfoViewModel.termsAndConditionsUrl ?? "" }
//    var PRIMVACY_POLICY_URL: String { return AppInfoViewModel.privacyPolicyUrl ?? "" }
    
    // Unhashed nonce.
    var currentNonce: String?
    
    // MARK: Login
    func loginUser() {
//        guard !UserInfoViewModel.isBlocked else {
//            ErrorHandler.alertWithError(message: "ID_USER_BLOCKED_MSG".localized)
//            return
//        }
//
//        setUserLogin(state: true)
//        AppLaunch.presentTabBarView()
    }
    
    func setUserLogin(state: Bool) {
        UserDefaults.standard.set(state, forKey:UserDefaultKeys._isUserLoggedIn.rawValue)
        UserDefaults.standard.synchronize()
    }
    
    func setLoginType(_ type: String) {
        UserDefaults.standard.set(type, forKey:UserDefaultKeys._loginType.rawValue)
        UserDefaults.standard.synchronize()
    }
}

// MARK:
// MARK: Logout
extension AppManager {
    func logoutUser() {
        logoutFromSocialMedia()
        logoutFromFB()
        clearSavedData()
    }
    
    func logoutFromFB() {
       
    }
    
    func logoutFromSocialMedia() {
       
    }
    
    func clearSavedData() {
        setUserLogin(state: false)
        AppLaunch.presentWalkThrough()
    }
}

//Social Login Handling
extension AppManager {
    
    
    
//    // MARK: Social Login | Facebook
//    func facebookLoginBtnPressedOn(vc: UIViewController) {
//        let fbLoginManager : LoginManager = LoginManager()
//        fbLoginManager.logIn(permissions: ["email"], from: vc) { (result, error) -> Void in
//            if (error == nil) {
////                let fbloginresult : LoginManagerLoginResult = result!
//                // if user cancel the login
//                if (result?.isCancelled)! {
//                    return
//                }
//
//                guard let accessToken = AccessToken.current else {
//                    print("Failed to get access token")
//                    _APP_ALERT.popAlert(message: "INVALID_FB_TOKEN".localized, messageType: .error, alertScreenType: .None)
//                    return
//                }
//                let credential = FacebookAuthProvider.credential(withAccessToken: accessToken.tokenString)
//                self.getFBUserData(creds: credential)
//            }
//        }
//    }
//
//    func getFBUserData(creds: AuthCredential){
//        GraphRequest(graphPath: "me", parameters: ["fields": "id, name, first_name, last_name, picture.type(large), email"]).start(completionHandler: { (connection, result, error) -> Void in
//            if (error == nil){
//                guard let userInfo = result as? [String: Any] else {
//                    return
//                }
//
//                let email = userInfo["email"] as? String
//                let firstName = userInfo["first_name"] as? String
//                let lastName = userInfo["last_name"] as? String
//                var profilePicUrl: String? = nil
//                if let fbUserId = userInfo["id"] as? String {
//                    profilePicUrl = "http://graph.facebook.com/\(fbUserId)/picture?type=large"
//                }
//
//                var registerVM = RegisterViewModel()
//                registerVM.name = "\(firstName ?? "") \(lastName ?? "")"
//                registerVM.email = email ?? ""
//                registerVM.loginType = LoginType.FACEBOOK.rawValue
//                if profilePicUrl != nil {
//                    registerVM.profilePicUrl = [profilePicUrl!]
//                }
//                registerVM.authCredential = creds
//
//                guard let userId = userInfo["id"] as? String else {
//                    _APP_ALERT.popAlert(message: "ID_SERVER_ERROR_MSG".localized, messageType: .error, alertScreenType: .None)
//                    return
//                }
//                registerVM.userId = userId
//
//                guard let emailString  = email, !emailString.isEmpty else {
//                    self.fbLoginWithOutEmail(regVM: registerVM)
//                    return
//                }
//
//                registerVM.isEmailVerified = true
//                self.registerFBUser(registerVM: registerVM)
//            }
//        })
//    }
//
//    func fbLoginWithOutEmail(regVM: RegisterViewModel) {
//        var registerVM = regVM
//
//        Utils.showLoader()
//        registerVM.loginWithFacebook { (isSuccess, messageStr) in
//            DispatchQueue.main.async {
//                guard isSuccess else {
//                    Utils.hideLoader()
//                    _APP_ALERT.popAlert(message: "ID_SERVER_ERROR_MSG".localized, messageType: .error, alertScreenType: .None)
//                    return
//                }
//
//                registerVM.getUserData(userId: registerVM.userId!) { (isSuccess, data, message) in
//                    DispatchQueue.main.async {
//                        Utils.hideLoader()
//                        guard let userInfo = data as? UserProfileInfoModel else {
//                            registerVM.isEmailVerified = false
//                            self.pushGetEmailVC(registerVM: registerVM)
//                            return
//                        }
//
//                        if let userEmail = userInfo.email, userEmail.count > 0 {
//                            let json = JSON(userInfo.createDic()!)
//                            _USER_INFO.setProfileData(json: json, isSaveInPref: true)
//                            AppLaunch.presentPostLogin()
//                        } else {
//                            _APP_ALERT.popAlert(message: "ID_SERVER_ERROR_MSG".localized, messageType: .error, alertScreenType: .None)
//                        }
//                    }
//                }
//            }
//        }
//    }
//
//    func registerFBUser(registerVM: RegisterViewModel) {
//        Utils.showLoader()
//        registerVM.loginWithFacebook { (isSuccess, messageStr) in
//            DispatchQueue.main.async {
//                Utils.hideLoader()
//                guard isSuccess else {
//                    _APP_ALERT.popAlert(message: messageStr, messageType: .error, alertScreenType: .None)
//                    return
//                }
//
//                AppLaunch.presentPostLogin()
//            }
//        }
//    }
//
//    func pushGetEmailVC(registerVM: RegisterViewModel) {
//        LoginManager().logOut()
//
//        let socialVC = UIStoryboard(name: AppStoryboard.PreLogIn.rawValue, bundle: Bundle.main).instantiateViewController(withIdentifier: "RegisterWithSocialVC") as! RegisterWithSocialVC
//        socialVC.registerVM = registerVM
//        UIApplication.topViewController()?.navigationController?.pushViewController(socialVC, animated: true)
//    }
}

// MARK:
// MARK: T&C and Privacy Policy
extension AppManager {
    func openTermsOfUseOn(vc: UIViewController) {
        //        let urlStr = _APP_MANAGER.TERMS_OF_USE_URL
        //        guard urlStr.count > 0 else {
        //            return
        //        }
        //
        //        guard URL(string: urlStr) != nil else {
        //            return
        //        }
        //
        //        let onlineFeatureVC = _APP_MANAGER.mainStoryboard.instantiateViewController(withIdentifier: ONLINE_FEATURE_VIEW_CONTROLLER) as! OnlineFeatureViewController
        //        onlineFeatureVC.strTitle = "ID_TERMS_OF_USE_LABEL".localized
        //        onlineFeatureVC.strLoadUrl = urlStr
        //        vc.present(onlineFeatureVC, animated: true, completion: nil)
    }
    
    func openPrivacyPolicyOn(vc: UIViewController) {
        //        let urlStr = _APP_MANAGER.PRIMVACY_POLICY_URL
        //        guard urlStr.count > 0 else {
        //            return
        //        }
        //
        //        guard URL(string: urlStr) != nil else {
        //            return
        //        }
        //
        //        let onlineFeatureVC = _APP_MANAGER.mainStoryboard.instantiateViewController(withIdentifier: ONLINE_FEATURE_VIEW_CONTROLLER) as! OnlineFeatureViewController
        //        onlineFeatureVC.strTitle = "ID_PRIVACY_POLICY_LABEL".localized
        //        onlineFeatureVC.strLoadUrl = urlStr
        //        vc.present(onlineFeatureVC, animated: true, completion: nil)
    }
}
