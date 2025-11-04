//
//  AppSetUp.swift

import Foundation

class AppSetup {
    
    //MARK: Initialize App on Start
    class func initializeApp() {
        self.setLoginState()
    }
    
    //MARK: Set user login state (isUserLoggedIn?)
    class func setLoginState() -> Void {
        if UserDefaults.standard.object(forKey:UserDefaultKeys._isUserLoggedIn.rawValue) == nil {
            UserDefaults.standard.set(false, forKey:UserDefaultKeys._isUserLoggedIn.rawValue)
            UserDefaults.standard.synchronize()
        }else {
            if _APP_MANAGER.isUserLoggedIn {
                //Nothing now
            }
        }
    }
}
