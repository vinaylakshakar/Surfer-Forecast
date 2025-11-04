//
//  ProfileVC.swift
//  surfable
//
//  Created by Silstone Group on 25/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import Alamofire
import SDWebImage
import FBSDKLoginKit
import MoEngage
import Purchases
class ProfileVC: UIViewController {
    
    var call = HttpClientApi()
    var TrackEvent = Events()
    var TCHtmlString = ""
    var FaqHtmlString = ""
    @IBOutlet weak var useremail: UILabel!
    @IBOutlet weak var username: UILabel!
    @IBOutlet weak var profileImg: UIImageView!
    @IBOutlet weak var notificationsView: UIView!
    @IBOutlet weak var unitsView: UIView!
    @IBOutlet weak var manageSubscriptionView: UIView!
    @IBOutlet weak var inviteView: UIView!
    @IBOutlet weak var feedbackView: UIView!
    @IBOutlet weak var faqView: UIView!
    @IBOutlet weak var termsView: UIView!
    @IBOutlet weak var UnitStackView: UIStackView!
    @IBOutlet weak var notificationSwitchBtn: UISwitch!
    @IBOutlet weak var metricUnitBtn:UIButton!
    @IBOutlet weak var USUnitBtn:UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()
        // navigationController?.addCustomTransitioning()
        self.navigationController?.navigationBar.isHidden = true
        setupUI()
    }
    func setupUI() {
        USUnitBtn.clipsToBounds = true
        USUnitBtn.layer.cornerRadius = 17
        USUnitBtn.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMaxXMinYCorner]
        metricUnitBtn.clipsToBounds = true
        metricUnitBtn.layer.cornerRadius = 17
        metricUnitBtn.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMinXMinYCorner]
        metricUnitBtn.BorderWith(Width: 1, color: hexStringToUIColor(hex: "#9FCFFF"))
        notificationsView.dropShadowSurfable()
        unitsView.dropShadowSurfable()
        manageSubscriptionView.dropShadowSurfable()
        inviteView.dropShadowSurfable()
        feedbackView.dropShadowSurfable()
        faqView.dropShadowSurfable()
        termsView.dropShadowSurfable()
    }
    override func viewWillAppear(_ animated: Bool) {
        
        setupProgressHud(view:view)
        getUnitsUserSaved()
        getFAQandTC()
    }
    //MARK: GET PROFILE
    func getUnitsUserSaved() {
        if UserDefaults.standard.value(forKey: "userID") != nil{
            let userID = UserDefaults.standard.value(forKey: "userID") as! NSNumber
            USER_ID = Int(truncating: userID)
            call.callGetApi(apiFor: "GetProfile", parameters: "user_id=\(userID)") { (response) in
                if response.result.value != nil{
                    let value = response.result.value as! [String:AnyObject]
                    if  let data = value["Data"] as? [String:AnyObject]{
                        let units = data["Units"] as! String
                        let Img = data["profile_image"] as! String
                        let notification = data["is_enable"] as! String
                        UserDefaults.standard.set(Img, forKey:UserDefaultKeys._ImgUrl.rawValue)
                        UserDefaults.standard.set(notification,forKey:UserDefaultKeys._notificationStatus.rawValue)
                        let Imgurl = URL(string: Img )
                        self.profileImg.sd_setImage(with:Imgurl , placeholderImage: UIImage(named: "user"))
                        self.notificationSwitchBtn.isOn = Bool(notification) ?? false
                        if units != ""{
                            UNITS = units
                        }
                        self.setUpProfile()
                    }else{
                        self.view.dismissProgress()
                    }
                }else{
                    self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
            }
        }
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        self.tabBarItem.imageInsets.bottom = -5
        self.tabBarItem.imageInsets.top = 5
        self.tabBarItem.image = UIImage(named:"tabbar_profile_unselected")?.withRenderingMode(.alwaysOriginal)
        self.tabBarItem.selectedImage = UIImage(named:"tabbar_profile_selected")?.withRenderingMode(.alwaysOriginal)
    }
    func getFAQandTC() {
        call.callPostApi(apiFor:"PrivacyTermsFAQ", parameters: [:]) { (response) in
            if response.result.value != nil{
                let value = response.result.value as! [String:AnyObject]
                let status = value["status"] as! String
                if status == "success"{
                    let faq = value["FAQ"] as! [NSDictionary]
                    self.FaqHtmlString = faq[0]["FAQ"] as! String
                    let privacy = value["PrivacyPolicy"] as! [NSDictionary]
                    self.TCHtmlString = privacy[0]["PrivacyPolicy"] as! String
                }else{
                    self.PresentAlert(message: "Could't access.", title: "SURFER Forecast")
                }
                self.view.dismissProgress()
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }
    func setUpProfile() {
        if UserDefaults.standard.value(forKey: "name") != nil{
//            if let url = UserDefaults.standard.value(forKey: "ImgUrl")  {
//                let Imgurl = URL(string: url as! String)
//                profileImg.sd_setImage(with:Imgurl , placeholderImage: UIImage(named: "user"))
//            }
            let name = UserDefaults.standard.value(forKey: "name") as! String
            let email = UserDefaults.standard.value(forKey: "email") as! String
            username.text = name
            useremail.text = email
        }else{
            
        }
        if UserDefaults.standard.value(forKey: "notificationStatus") != nil{
            let status = UserDefaults.standard.value(forKey: "notificationStatus") as! String
            notificationSwitchBtn.isOn = Bool(status)!
        }
        
        if UNITS == "Metric"{
            self.USUnitBtn.clipsToBounds = true
            self.USUnitBtn.layer.cornerRadius = 17
            self.USUnitBtn.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMaxXMinYCorner]
            self.USUnitBtn.BorderWith(Width: 1, color:hexStringToUIColor(hex: "#9FCFFF"))
            self.USUnitBtn.setTitleColor(hexStringToUIColor(hex: "#9FCFFF"), for: .normal)
            self.USUnitBtn.backgroundColor = hexStringToUIColor(hex: "#FFFFFF")
            self.metricUnitBtn.clipsToBounds = true
            self.metricUnitBtn.layer.cornerRadius = 17
            self.metricUnitBtn.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMinXMinYCorner]
            self.metricUnitBtn.backgroundColor = hexStringToUIColor(hex: "#374785")
            self.metricUnitBtn.BorderWith(Width: 1, color: hexStringToUIColor(hex: "#374785"))
            self.metricUnitBtn.setTitleColor(hexStringToUIColor(hex: "#FFFFFF"), for: .normal)
        }else{
            self.USUnitBtn.clipsToBounds = true
            self.USUnitBtn.layer.cornerRadius = 17
            self.USUnitBtn.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMaxXMinYCorner]
            self.USUnitBtn.BorderWith(Width: 1, color:hexStringToUIColor(hex: "#374785"))
            self.USUnitBtn.setTitleColor(hexStringToUIColor(hex: "#FFFFFF"), for: .normal)
            self.USUnitBtn.backgroundColor = hexStringToUIColor(hex: "#374785")
            self.metricUnitBtn.clipsToBounds = true
            self.metricUnitBtn.layer.cornerRadius = 17
            self.metricUnitBtn.backgroundColor = hexStringToUIColor(hex: "#FFFFFF")
            self.metricUnitBtn.BorderWith(Width: 1, color: hexStringToUIColor(hex: "#9FCFFF"))
            self.metricUnitBtn.setTitleColor(hexStringToUIColor(hex: "#9FCFFF"), for: .normal)
        }
    }
    // MARK: - ACTIONS
    @IBAction func settingBtnTapped(_ sender: Any) {
        PushTo(FromVC: self, ToStoryboardID: "ProfileSettingVC")
    }
    
    @IBAction func notificationSwitchBtn(_ sender: Any) {
        view.showProgress()
        if let deviceToken = UserDefaults.standard.value(forKey: "device_token") as? String{
            let params = ["user_id":"\(USER_ID)","is_enabled":"\(notificationSwitchBtn.isOn)","deviceID":deviceToken,"device_type":"ios"]
            call.callPostApi(apiFor:"Updatenotiifcation", parameters: params) { (response) in
                if response.result.value != nil{
                    let value = response.result.value as! [String:AnyObject]
                    let status = value["status"] as! String
                    let Message = value["Message"] as! String
                    if status == "success"{
                        self.TrackEvent.NOTIFICATION(NOTIFICATION_PREFERENCE: self.notificationSwitchBtn.isOn)
                        self.getUnitsUserSaved()
                    }else{
                        self.PresentAlert(message: Message, title: "SURFER Forecast")
                        self.getUnitsUserSaved()
                    }
                    self.view.dismissProgress()
                }else{
                    self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
            }
        }else{
            self.PresentAlert(message: "Could't get device ID.", title: "SURFER Forecast")
            self.view.dismissProgress()
        }
    }
    
    @IBAction func USUnitBtnAction(_ sender: Any) {
        if UserDefaults.standard.value(forKey: "userID") != nil{
            let userID = UserDefaults.standard.value(forKey: "userID") as! NSNumber
            call.callPostApi(apiFor: "UpdateUnit", parameters: ["Units" : "US","user_id":userID]) { (response) in
                if response.result.value != nil{
                    let value = response.result.value as! [String:AnyObject]
                    let status = value["status"] as! String
                    if status == "success"{
                        UNITS = "US"
                        self.PresentAlert(message: "Units changed to US/imperial.", title: "SURFER Forecast")
                    }else{
                        self.PresentAlert(message: "Units could't be changed.", title: "SURFER Forecast")
                    }
                }else{
                    self.PresentAlert(message: "Units could't be changed.", title: "SURFER Forecast")
                }
            }
        }else{
            self.PresentAlert(message: "Units will remain US for Guests. You should register yourself to avail this feature.", title: "SURFER Forecast")
        }
        
        USUnitBtn.clipsToBounds = true
        USUnitBtn.layer.cornerRadius = 17
        USUnitBtn.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMaxXMinYCorner]
        USUnitBtn.BorderWith(Width: 1, color:hexStringToUIColor(hex: "#374785"))
        USUnitBtn.setTitleColor(hexStringToUIColor(hex: "#FFFFFF"), for: .normal)
        USUnitBtn.backgroundColor = hexStringToUIColor(hex: "#374785")
        metricUnitBtn.clipsToBounds = true
        metricUnitBtn.layer.cornerRadius = 17
        metricUnitBtn.backgroundColor = hexStringToUIColor(hex: "#FFFFFF")
        metricUnitBtn.BorderWith(Width: 1, color: hexStringToUIColor(hex: "#9FCFFF"))
        metricUnitBtn.setTitleColor(hexStringToUIColor(hex: "#9FCFFF"), for: .normal)
    }
    @IBAction func MetricUnitBtnAction(_ sender: Any) {
        if UserDefaults.standard.value(forKey: "userID") != nil{
            let userID = UserDefaults.standard.value(forKey: "userID") as! NSNumber
            call.callPostApi(apiFor: "UpdateUnit", parameters: ["Units" : "Metric","user_id":userID]) { (response) in
                if response.result.value != nil{
                    let value = response.result.value as! [String:AnyObject]
                    let status = value["status"] as! String
                    if status == "success"{
                        UNITS = "Metric"
                        self.PresentAlert(message: "Units changed to Metric.", title: "SURFER Forecast")
                    }else{
                        self.PresentAlert(message: "Units could't be changed.", title: "SURFER Forecast")
                    }
                }else{
                    self.PresentAlert(message: "Units could't be changed.", title: "SURFER Forecast")
                }
            }
        }else{
            self.PresentAlert(message: "Units will remain US for Guests. You should register yourself to avail this feature.", title: "SURFER Forecast")
        }
        USUnitBtn.clipsToBounds = true
        USUnitBtn.layer.cornerRadius = 17
        USUnitBtn.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMaxXMinYCorner]
        USUnitBtn.BorderWith(Width: 1, color:hexStringToUIColor(hex: "#9FCFFF"))
        USUnitBtn.setTitleColor(hexStringToUIColor(hex: "#9FCFFF"), for: .normal)
        USUnitBtn.backgroundColor = hexStringToUIColor(hex: "#FFFFFF")
        metricUnitBtn.clipsToBounds = true
        metricUnitBtn.layer.cornerRadius = 17
        metricUnitBtn.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMinXMinYCorner]
        metricUnitBtn.backgroundColor = hexStringToUIColor(hex: "#374785")
        metricUnitBtn.BorderWith(Width: 1, color: hexStringToUIColor(hex: "#374785"))
        metricUnitBtn.setTitleColor(hexStringToUIColor(hex: "#FFFFFF"), for: .normal)
    }
    @IBAction func SubscriptionBtnAction(_ sender: Any) {
//        Purchases.shared.offerings { (offerings, error) in
//            if let offerings = offerings {
//                print(offerings)
//               let controller = SwiftPaywall(
//                   termsOfServiceUrlString: "https://www.revenuecat.com/terms",
//                   privacyPolicyUrlString: "https://www.revenuecat.com/terms")
//
//               controller.titleLabel.text = "Upsell Screen"
//               controller.subtitleLabel.text = "New cats, unlimited cats, personal cat insights and more!"
//               controller.modalPresentationStyle = .fullScreen
//               self.present(controller, animated: true, completion: nil)
//          }
//        }
    }
    @IBAction func InvitefrndBtnAction(_ sender: Any) {
        let firstActivityItem = "Surfer forecast"//NSURL(string: "https://images.alphacoders.com/179/179663.jpg")!
        //https://itunes.apple.com/us/app/surfer-forecast/id1492663373?ls=1
        let secondActivityItem : NSURL = NSURL(string: "https://itunes.apple.com/us/app/surfer-forecast/id1492663373?ls=1")!
        // If you want to put an image
        let image : UIImage = UIImage(named: "icon")!
        let activityViewController : UIActivityViewController = UIActivityViewController(
            activityItems: [image,firstActivityItem,secondActivityItem], applicationActivities: nil)
        // This lines is for the popover you need to show in iPad
        activityViewController.popoverPresentationController?.sourceView = (sender as! UIButton)
        // This line remove the arrow of the popover to show in iPad
        activityViewController.popoverPresentationController?.permittedArrowDirections = UIPopoverArrowDirection.up
        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: 150, y: 150, width: 0, height: 0)
        // Anything you want to exclude
        activityViewController.excludedActivityTypes = [
            UIActivity.ActivityType.assignToContact,
        ]
        self.present(activityViewController, animated: true, completion: nil)
    }
    @IBAction func contactBtnAction(_ sender: Any) {
        PushTo(FromVC: self, ToStoryboardID: "ContactVC")
    }
    @IBAction func helpBtnAction(_ sender: Any) {
        if FaqHtmlString == ""{
            getFAQandTC()
        }else{
        let vc = storyboard?.instantiateViewController(withIdentifier: "FaqHelpVC") as! FaqHelpVC
        vc.htmlString = FaqHtmlString
        self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    @IBAction func privacyBtnAction(_ sender: Any) {
        if TCHtmlString == ""{
            getFAQandTC()
        }else{
        let vc = storyboard?.instantiateViewController(withIdentifier: "termsAndConditionVC") as! termsAndConditionVC
        vc.htmlString = TCHtmlString
        self.present(vc, animated: true, completion: nil)
        }
    }
    @IBAction func logOutBtnAction(_ sender: Any) {
        view.showProgress()
        //MARK: INSTAGRAM LOGOUT
        let cookieJar : HTTPCookieStorage = HTTPCookieStorage.shared
        for cookie in cookieJar.cookies! as [HTTPCookie]{
            NSLog("cookie.domain = %@", cookie.domain)
            
            if cookie.domain == ".instagram.com" {
                
                cookieJar.deleteCookie(cookie)
            }
        }
        //MARK: FACEBOOK LOGOUT
        if AccessToken.current != nil{
            AccessToken.current = nil
            LoginManager().logOut()
            Profile.current = nil
        }
        if let userID = UserDefaults.standard.value(forKey: "userID") {
            let param = "user_id=\(userID)"
            
            call.callGetApi(apiFor: "Logout", parameters: param) { (response) in
                
                if  response.result.value != nil{
                    let value = response.result.value as! [String:Any]
                    let mess = value["Message"] as! String
                    let status = value["status"] as! String
                    self.PresentAlert(message: mess, title: "SURFER Forecast")
                    if status == "fail"{
                        self.view.dismissProgress()
                    }else{
                        self.view.dismissProgress()
                        if let name = UserDefaults.standard.value(forKey: "name") as? String {
                            if let email = UserDefaults.standard.value(forKey: "email") as? String {
                                self.TrackEvent.setUserProfileAttributes(Event_Name: "LOGOUT", name: name, email: email, userID: USER_ID )
                            }
                        }
                        MoEngage.sharedInstance().resetUser()
                        USER_ID = 0
                        userFavArr.removeAll()
                        let ref = UserDefaults.standard
                        ref.removeObject(forKey: "BadgeCount")
                        ref.removeObject(forKey: "ImgUrl")
                        ref.removeObject(forKey: "notificationStatus")
                        ref.removeObject(forKey: "name")
                        ref.removeObject(forKey: "email")
                        ref.removeObject(forKey: "userID")
                        UserDefaults.standard.synchronize()
                        AppLaunch.presentLogin()
                    }
                    
                }else{
                    self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
            }
        }else{
            self.view.dismissProgress()
             let ref = UserDefaults.standard
                                   ref.removeObject(forKey: "BadgeCount")
                                   ref.removeObject(forKey: "ImgUrl")
                                   ref.removeObject(forKey: "notificationStatus")
                                   ref.removeObject(forKey: "name")
                                   ref.removeObject(forKey: "email")
                                   ref.removeObject(forKey: "userID")
                                   UserDefaults.standard.synchronize()
           AppLaunch.presentLogin()
        }
        
        
    }
    func loginButtonDidLogOut(_ loginButton: FBLoginButton!) {
        AccessToken.current = nil
        LoginManager().logOut()
        Profile.current = nil
    }
    func loginButton(_ loginButton: FBLoginButton!, didCompleteWith result: LoginManagerLoginResult!, error: Error!) {
        print(result as Any)
    }
}



