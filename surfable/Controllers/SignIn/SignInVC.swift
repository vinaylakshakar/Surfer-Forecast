//
//  SignInVC.swift
//  surfable
//
//  Created by Silstone Group on 19/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import Alamofire
import iProgressHUD
import FBSDKCoreKit
import FBSDKLoginKit
import CoreLocation
import Firebase
import AudioToolbox
import MoEngage
struct API {

    private let INSTAGRAM_AUTHURL = "https://api.instagram.com/oauth/authorize/"
     private let INSTAGRAM_APIURl  = "https://api.instagram.com/v1/users/"
    private let INSTAGRAM_CLIENT_ID = "72471424f5f44943855cbd28265130aa"
    private let INSTAGRAM_CLIENTSERCRET = "aa37fccd1f8546d6aad843cb252ee6f6"
    private let INSTAGRAM_REDIRECT_URI = "http://localhost"
    private let INSTAGRAM_ACCESS_TOKEN = "access_token"
    private let INSTAGRAM_SCOPE = "follower_list + public_content" // add whatever scope you need https://www.instagram.com/developer/authorization/
    
}
var PrivacyPolicyHtmlString = ""
class SignInVC: UIViewController {
   var agreeTC = Bool()
    var callApi = HttpClientApi()
    var TrackEvent = Events()
    let locationManager = CLLocationManager()
    var FaqHtmlString = ""
    var agreeTermsAndConditionFor = ""
    @IBOutlet weak var tcWebView: WKWebView!
    @IBOutlet weak var termsAndConditionView: UIView!
    @IBOutlet weak var cancelBtnviewTop: NSLayoutConstraint!
    @IBOutlet weak var signInTop: NSLayoutConstraint!
    @IBOutlet weak var web_view: UIWebView!
    @IBOutlet weak var signInBtn: UIButton!
    @IBOutlet weak var logInWithFBBtnHeight: NSLayoutConstraint!
    @IBOutlet weak var logInWithIGBtnHeight: NSLayoutConstraint!
    @IBOutlet weak var createAccountBtn: UIButton!
    @IBOutlet weak var email_textfield: UITextField!
    @IBOutlet weak var password_textfield: UITextField!
    var email = ""
     // let animationView = AnimationView(name: "data")
    
    override func viewDidLoad() {
        super.viewDidLoad()
        updatingMap()
        termsAndConditionView.isHidden = true
        logInWithFBBtnHeight.constant = 0
       logInWithIGBtnHeight.constant = 0
        navigationController?.addCustomTransitioning()
        let device = GetDeviceType()
        if device == "iPhone 5/5S/5C/SE"{
            signInTop.constant = 50
        }else{
            signInTop.constant = 108
        }
        
        addTapGestToObj()
        web_view.delegate = self
        cancelBtnviewTop.constant = self.view.frame.height
    //web_view.navigationDelegate = self
       //NVActivityIndicatorView(frame: rect, type:.ballScaleMultiple, color: hexStringToUIColor(hex: "#374785"), padding: 5)

        // Do any additional setup after loading the view.
    }
    //MARK:get FAQ and TC
    func getFAQandTC() {
        self.view.showProgress()
        call.callPostApi(apiFor:"PrivacyTermsFAQ", parameters: [:]) { (response) in
            if response.result.value != nil{
                let value = response.result.value as! [String:AnyObject]
                let status = value["status"] as! String
                if status == "success"{
                    let faq = value["FAQ"] as! [NSDictionary]
                    self.FaqHtmlString = faq[0]["FAQ"] as! String
                    let privacy = value["PrivacyPolicy"] as! [NSDictionary]
                    PrivacyPolicyHtmlString = privacy[0]["PrivacyPolicy"] as! String
                    self.tcWebView.loadHTMLString(PrivacyPolicyHtmlString, baseURL: nil)
                    self.view.dismissProgress()
                }else{
                    self.PresentAlert(message: "Could't access Terms and Condition.", title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }
    func logFirebaseEvent() {
        Analytics.logEvent(AnalyticsEventLogin, parameters: [
            AnalyticsParameterMethod: method
        ])
    }

    override func viewWillAppear(_ animated: Bool) {
        termsAndConditionView.isHidden = true
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
        txtfieldPlaceholder()
        setupProgressHud(view: view)
        getFAQandTC()
    }
  
    func updatingMap()  {
           
        locationManager.delegate = self as? CLLocationManagerDelegate
           locationManager.requestWhenInUseAuthorization()
           locationManager.startUpdatingLocation()
                  if( CLLocationManager.authorizationStatus() == .authorizedWhenInUse ||
                      CLLocationManager.authorizationStatus() ==  .authorizedAlways){
                      current_Location = locationManager.location
                  }
       }
    //MARK:- placeholder Attributes
    func txtfieldPlaceholder() {
        email_textfield.attributedPlaceholder = NSAttributedString(string: "Email", attributes: [
            .foregroundColor: hexStringToUIColor(hex: "#374785"),
            .font: UIFont(name:"SFProDisplay-Regular", size: 18) as Any
            ])
        password_textfield.attributedPlaceholder = NSAttributedString(string: "Password", attributes: [
            .foregroundColor: hexStringToUIColor(hex: "#374785"),
            .font: UIFont(name:"SFProDisplay-Regular", size: 18) as Any
            ])
    
    }
    
    // MARK: - ACTIONS

    @IBAction func cancelForInstagramLoginAction(_ sender: Any) {
        UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
            self.cancelBtnviewTop.constant = self.view.frame.height
            self.view.layoutIfNeeded()
        }, completion: nil)
    }
    
    @IBAction func passwordEyeBtn(_ sender: Any) { password_textfield.isSecureTextEntry.toggle()
    }
    @IBAction func BrowseAsGuestBtnAction(_ sender: Any) {
        AppLaunch.presentPostLogin()
    }
    @IBAction func SignInBtnAction(_ sender: Any) {
 
        guard let password = password_textfield.text  else {
            return
        }
        guard let emailTxt = email_textfield.text?.lowercased()  else {
            return
        }
 if (password == "") || (emailTxt == ""){
    AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate))
            PresentAlert(message: "Please fill all fields.", title: "SURFER Forecast")
        }else{
            view.showProgress()
            if isValidEmail(testStr: emailTxt) == true{
                
                let parameterDictionary = ["email":emailTxt,"password":password]
  
                callApi.callPostApi(apiFor: "Login", parameters: parameterDictionary) { (response) in
                    if  response.result.value != nil{
                        let value = response.result.value as! [String:Any]
                        print("Login:",response.request?.url as Any)
                        let mess = value["Message"] as! String
                        let status = value["status"] as! String
                        if status == "fail"{
                            self.PresentAlert(message: mess, title: "SURFER Forecast")
                            self.view.dismissProgress()
                        }else{
                            self.logFirebaseEvent()
                            self.view.dismissProgress()
                            let value = response.result.value as! [String:Any]
                            let Detail = value["Data"] as! [String:Any]
                            let userID = Detail["UserId"] as! Int
                            let email = Detail["Email"] as! String
                            let name = Detail["Name"] as! String
                            self.TrackEvent.setUserProfileAttributes(Event_Name: "LOGIN", name: name, email: email, userID: userID)
                            MoEngage.sharedInstance().setUserUniqueID(userID)
                            UserDefaults.standard.setValue(name, forKey:UserDefaultKeys._name.rawValue)
                            UserDefaults.standard.setValue(email, forKey:UserDefaultKeys._email.rawValue)
                            UserDefaults.standard.setValue(userID, forKey:UserDefaultKeys._userID.rawValue)
                            UserDefaults.standard.synchronize()
                            AppLaunch.presentPostLogin()
                        }
                    }else{
                        self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                        self.view.dismissProgress()
                    }
                }
            }else{
                AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate))
                PresentAlert(message: "Please fill Valid Email Address.", title: "SURFER Forecast")
            }
        }
    }
    @IBAction func forgotPasswordBtnAction(_ sender: Any) {
        PushTo(FromVC: self, ToStoryboardID: "ForgotPasswordVC")
    }
    @IBAction func loginFacebookBtnAction(_ sender: Any) {
        if PrivacyPolicyHtmlString == ""{
            getFAQandTC()
        }else{
        termsAndConditionView.isHidden = false
        agreeTermsAndConditionFor = "facebook"
        }
    }
  
  
    func getFBUserData(){
        view.showProgress()
        if((AccessToken.current) != nil){
            GraphRequest(graphPath: "me", parameters: ["fields": "id,name, first_name, last_name, picture.type(large),email"]).start(completionHandler: { (connection, result, error) -> Void in
                if (error == nil){
                    //everything works print the user data
                    if let result = result{
                       
                        let userdetail = result as! [String:Any]
                         print(userdetail)
                        let name = userdetail["name"] as! String
                        if userdetail["email"] != nil{
                            self.email = userdetail["email"] as! String
                        }else{
                            self.email = ""
                        }
                        let ID = userdetail["id"] as! String
                        let pic = userdetail["picture"] as! [String:Any]
                        let data = pic["data"] as! [String:Any]
                        let url = data["url"] as! String
                        UserDefaults.standard.set(url, forKey:UserDefaultKeys._ImgUrl.rawValue)
                        UserDefaults.standard.synchronize()
                        let parameterDictionary = ["email":self.email,"name":name,"Facebookid":ID,"loginType":1,"password":"","InstagramId":""] as [String : Any]
                        
                        self.callApi.callPostApi(apiFor: "Register", parameters: parameterDictionary) { (response) in
                            if  response.result.value != nil{
                                let value = response.result.value as! [String:Any]
                                print(value)
                                let mess = value["Message"] as! String
                                let status = value["status"] as! String
                                if status == "fail"{
                                    self.view.dismissProgress()
                                    self.PresentAlert(message: mess, title: "SURFER Forecast")
                                    
                                }else{
                                    self.view.dismissProgress()
                                    let value = response.result.value as! [String:Any]
                                    let Detail = value["RegistrationDetail"] as! [String:Any]
                                    let userID = Detail["UserId"]
                                    let email = Detail["Email"] as! String
                                    let name = Detail["Name"] as! String
                                   UserDefaults.standard.setValue(name, forKey:UserDefaultKeys._name.rawValue)
                                UserDefaults.standard.setValue(email, forKey:UserDefaultKeys._email.rawValue)
                                 UserDefaults.standard.setValue(userID, forKey:UserDefaultKeys._userID.rawValue)
                                    UserDefaults.standard.synchronize()
                                    AppLaunch.presentPostLogin()
                                }
                            }else{
                                 self.view.dismissProgress()
                                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                            }
                        }
                    }
                }else{
                    if let error = error{
                        self.PresentAlert(message: error.localizedDescription, title: "SURFER Forecast")
                        self.view.dismissProgress()
                    }
                }
            })
        }
    }
    @IBAction func loginInstagramBtnAction(_ sender: Any) {
        if PrivacyPolicyHtmlString == ""{
            getFAQandTC()
        }else{
     termsAndConditionView.isHidden = false
        agreeTermsAndConditionFor = "instagram"
        }
    }
    @IBAction func CreatenewAccntBtnAction(_ sender: Any) {
        if PrivacyPolicyHtmlString == ""{
                    getFAQandTC()
                }else{
            termsAndConditionView.isHidden = false
                  agreeTermsAndConditionFor = "newuser"
        }
    }
    
    @IBAction func agreeTCBtnAction(_ sender: Any) {
        termsAndConditionView.isHidden = true
        if agreeTermsAndConditionFor == "facebook"{
            let fbLoginManager : LoginManager = LoginManager()
                   fbLoginManager.logOut()
                   fbLoginManager.loginBehavior = LoginBehavior.browser
                   
                   fbLoginManager.logIn(permissions: ["email","public_profile"], from: self) { (result, error) -> Void in
                       if (error == nil){
                           let fbloginresult : LoginManagerLoginResult = result!
                           // if user cancel the login
                           
                           if (result?.isCancelled)!{
                               return
                           }
                           if(fbloginresult.grantedPermissions.contains("public_profile"))
                           {
                               self.getFBUserData()
                           }
                       }
                   }
        }else if agreeTermsAndConditionFor == "instagram"{
            let authURL = URL(string: "https://www.instagram.com/oauth/authorize/?client_id=72471424f5f44943855cbd28265130aa&redirect_uri=http://localhost&response_type=code")
            let urlRequest = URLRequest.init(url:authURL!)
            self.web_view.loadRequest(urlRequest)
            UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
                self.cancelBtnviewTop.constant = 0
                self.view.layoutIfNeeded()
            }, completion: nil)
        }else if agreeTermsAndConditionFor == "newuser"{
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "SignUpVC") as! SignUpVC
            self.navigationController?.pushViewController(vc, animated: true)
        }
        
    }
    @IBAction func cancelTCBtnAction(_ sender: Any) {
        termsAndConditionView.isHidden = true
    }
    func addTapGestToObj(){
        let tap :UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(DismissKeyboard))
        view.addGestureRecognizer(tap)
        
    }
   
    @objc func DismissKeyboard() {
        view.endEditing(true)
    }
}
extension SignInVC: UIWebViewDelegate{
    
    func webView(_ webView: UIWebView, shouldStartLoadWith request: URLRequest, navigationType: UIWebView.NavigationType) -> Bool {
        return checkRequestForCallbackURL(request: request)
    }
    func webViewDidStartLoad(_ webView: UIWebView) {
       view.showProgress()
    }
    
    func webViewDidFinishLoad(_ webView: UIWebView) {
        view.dismissProgress()
    }
    func checkRequestForCallbackURL(request: URLRequest) -> Bool {
        let requestURLString = (request.url?.absoluteString)! as String
        if requestURLString.hasPrefix("http://localhost") {
            let range: Range<String.Index> = requestURLString.range(of: "code=")!
            handleAuth(code: requestURLString.substring(from: range.upperBound))
            return false
        }
        return true
    }
    func handleAuth(code: String) {
         view.showProgress()
        print("Instagram authentication code ==", code)
        let headers: HTTPHeaders = [
            "Authorization":"XXXX",
            "Accept": "application/json",
            "Content-Type": "application/x-www-form-urlencoded",
            ]
        let parameters = ["code":"\(code)",
            "client_id":"72471424f5f44943855cbd28265130aa",
            "client_secret":"aa37fccd1f8546d6aad843cb252ee6f6",
            "grant_type":"authorization_code",
            "redirect_uri":"http://localhost"]
        guard let serviceUrl = URL(string: "https://api.instagram.com/oauth/access_token") else { return }
        
        Alamofire.request(serviceUrl,method: .post,parameters: parameters,encoding: URLEncoding.httpBody,headers: headers).responseJSON { (response)  in
            if  response.result.value != nil{
                
                let value = response.result.value as! [String:Any]
                print(value)
                let user = value["user"] as! [String:Any]
                let username = user["username"] as! String
                let name = user["full_name"] as! String == "" ? username : user["full_name"] as! String
                
                if user["email"] != nil{
                    self.email = user["email"] as! String
                }else{
                    self.email = ""
                }
                let ID = user["id"] as! String
                print("Instagram user Id :",ID)
                let profile_picture = user["profile_picture"] as! String
                UserDefaults.standard.set(profile_picture, forKey: "ImgUrl")
                UserDefaults.standard.synchronize()
                let param = ["name":name,"email":self.email,"password":"","loginType":2,"Facebookid":"","InstagramId":ID] as [String : Any]
                self.callApi.callPostApi(apiFor: "Register", parameters: param) { (response) in
                    if  response.result.value != nil{
                        let value = response.result.value as! [String:Any]
                        print(value)
                        let mess = value["Message"] as! String
                        let status = value["status"] as! String
                        if status == "fail"{
                            self.view.dismissProgress()
                            self.PresentAlert(message: mess, title: "SURFER Forecast")
                        }else{
                            let value = response.result.value as! [String:Any]
                            let Detail = value["RegistrationDetail"] as! [String:Any]
                            let userID = Detail["UserId"]
                            let email = Detail["Email"] as! String
                            let name = Detail["Name"] as! String
                             UserDefaults.standard.setValue(name, forKey:UserDefaultKeys._name.rawValue)
                                                      UserDefaults.standard.setValue(email, forKey:UserDefaultKeys._email.rawValue)
                                                      UserDefaults.standard.setValue(userID, forKey:UserDefaultKeys._userID.rawValue)
                            UserDefaults.standard.synchronize()
                            AppLaunch.presentPostLogin()
                             self.view.dismissProgress()
                            UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
                                self.cancelBtnviewTop.constant = self.view.frame.height
                                self.view.layoutIfNeeded()
                            }, completion: nil)      }
                        
                    }else{
                        self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                        self.view.dismissProgress()
                    }
             
            }
            }else{
                self.view.dismissProgress()
                UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
                    self.cancelBtnviewTop.constant = self.view.frame.height
                    self.view.layoutIfNeeded()
                }, completion: nil)            }
        }
    }
}
extension SignInVC:UITextFieldDelegate{
    //MARK:TEXTFIELD DELEGATE
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if email_textfield.isEditing == true{
            password_textfield.becomeFirstResponder()
        }else if password_textfield.isEditing == true{
            password_textfield.resignFirstResponder()
        }
        return true
    }
}
