//
//  SignUpVC.swift
//  surfable
//
//  Created by Silstone Group on 19/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import Alamofire
import AudioToolbox
import MoEngage
class SignUpVC: UIViewController {
    
    var callApi = HttpClientApi()
    var TrackEvent = Events()
    @IBOutlet weak var ScrollView: UIScrollView!
    @IBOutlet weak var name_textfield: UITextField!
    @IBOutlet weak var email_textfield: UITextField!
    @IBOutlet weak var password_textfield: UITextField!
    @IBOutlet weak var confirmpassword_textfield: UITextField!
    @IBOutlet weak var paswrdInfoView: UIView!
    override func viewDidLoad() {
        super.viewDidLoad()
        handleNotificationKeyboard()
        addTapGestToObj()
        paswrdInfoView.alpha = 0
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        paswrdInfoView.alpha = 0
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
        txtfieldPlaceholder()
        setupProgressHud(view: view)
    }
    //MARK:-Handle Keyboard
    func handleNotificationKeyboard(){
        NotificationCenter.default.addObserver(self, selector: #selector(SignUpVC.keyboardWillShow), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(SignUpVC.keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    
    @objc func keyboardWillShow(notification: NSNotification) {
        guard let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue else { return  }
        let keyboardduration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as! Double
        let keyboardViewEndFrame = view.convert(keyboardSize, from: view.window)
        ScrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardViewEndFrame.height + 100, right: 0)
        ScrollView.scrollIndicatorInsets = ScrollView.contentInset
        UIView.animate(withDuration: keyboardduration) {
            self.view.layoutIfNeeded()
        }
    }
    
    @objc func keyboardWillHide(notification: NSNotification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            let keyboardduration = notification.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as! Double
            let keyboardViewEndFrame = view.convert(keyboardSize, from: view.window)
            ScrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardViewEndFrame.height - 100, right: 0)
            ScrollView.contentOffset = CGPoint(x: 0, y: 0)
            UIView.animate(withDuration: keyboardduration) {
                self.view.layoutIfNeeded()
            }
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
        name_textfield.attributedPlaceholder = NSAttributedString(string: "Name", attributes: [
            .foregroundColor: hexStringToUIColor(hex: "#374785"),
            .font: UIFont(name:"SFProDisplay-Regular", size: 18) as Any
            ])
        confirmpassword_textfield.attributedPlaceholder = NSAttributedString(string: "Confirm Password", attributes: [
            .foregroundColor: hexStringToUIColor(hex: "#374785"),
            .font: UIFont(name:"SFProDisplay-Regular", size: 18) as Any
            ])
        
    }
    
    // MARK: - Actions
    @IBAction func passwordEyeBtn(_ sender: Any) { password_textfield.isSecureTextEntry.toggle()
    }
    @IBAction func confirmpasswordEyeBtn(_ sender: Any) { confirmpassword_textfield.isSecureTextEntry.toggle()
    }
    @IBAction func BrowseGuestBtnAction(_ sender: Any) {
        AppLaunch.presentPostLogin()
    }
    @IBAction func passwrdInfoBtn(_ sender: Any) {
        if self.paswrdInfoView.alpha == 1{
            UIView.animate(withDuration: 0.7, delay: 0, options: .transitionCrossDissolve, animations: {
                self.paswrdInfoView.alpha = 0
                self.view.layoutIfNeeded()
            }, completion: nil)
        }else{
            UIView.animate(withDuration: 0.7, delay: 0, options: .transitionCrossDissolve, animations: {
                self.paswrdInfoView.alpha = 1
                self.view.layoutIfNeeded()
            }, completion: nil)
        }
    }
    @IBAction func signUpBtnAction(_ sender: Any) {
        guard let username = name_textfield.text  else {
            return 
        }
        guard let password = password_textfield.text  else {
            return
        }
        guard let ConfirmPassword = confirmpassword_textfield.text  else {
            return
        }
        guard let emailTxt = email_textfield.text?.lowercased()  else {
            return
        }
        if checkCharacterMinimumLength(textField: name_textfield) == false{
            AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate))
            PresentAlert(message: "Username should be of atleast 3 character", title: "SURFER Forecast")
        }else if (username == "") || (password == "") || (ConfirmPassword == "") || (emailTxt == ""){
            AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate))
            PresentAlert(message: "Please fill all fields.", title: "SURFER Forecast")
        }else{
            if isValidEmail(testStr: emailTxt) == true{
                if password == ConfirmPassword{
                    let isValid = isValidPassword(password:password)
                    if !isValid{
                    AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate))
                        UIView.animate(withDuration: 0.7, delay: 0, options: .transitionCrossDissolve, animations: {
                            self.paswrdInfoView.alpha = 1
                            self.view.layoutIfNeeded()
                        }, completion: nil)
                    }else{
                        UIView.animate(withDuration: 0.3, delay: 0, options: .transitionCrossDissolve, animations: {
                            self.paswrdInfoView.alpha = 0
                            self.view.layoutIfNeeded()
                        }, completion: nil)
                    view.showProgress()
                    let param = ["name":username,"email":emailTxt,"password":password,"loginType":0,"Facebookid":"","InstagramId":""] as [String : Any]
                    callApi.callPostApi(apiFor: "Register", parameters: param) { (response) in
                        if  response.result.value != nil{
                            let value = response.result.value as! [String:Any]
                            print(value)
                            let mess = value["Message"] as! String
                            let status = value["status"] as! String
                            self.PresentAlert(message: mess, title: "SURFER Forecast")
                            if status == "fail"{
                                self.view.dismissProgress()
                            }else{
                                self.view.dismissProgress()
                                let value = response.result.value as! [String:Any]
                                let Detail = value["RegistrationDetail"] as! [String:Any]
                                let userID = Detail["UserId"] as! Int
                                let email = Detail["Email"] as! String
                                let name = Detail["Name"] as! String
                                self.TrackEvent.setUserProfileAttributes(Event_Name:"SIGN UP", name: name, email: email, userID: userID)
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
                }
                }else{
                    AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate))
                    PresentAlert(message: "Please confirm your Password again.", title: "SURFER Forecast")
                }
            }else{
                AudioServicesPlayAlertSound(SystemSoundID(kSystemSoundID_Vibrate))
                PresentAlert(message: "Please fill Valid Email Address.", title: "SURFER Forecast")
            }
        }
    }

    
    @IBAction func signInBtnAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    func addTapGestToObj(){
        let tap :UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(DismissKeyboard))
        view.addGestureRecognizer(tap)
    }
    @objc func DismissKeyboard() {
        
        view.endEditing(true)
    }
}
extension SignUpVC:UITextFieldDelegate{
    //MARK:TEXTFIELD DELEGATE
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if name_textfield.isEditing == true{
            email_textfield.becomeFirstResponder()
        }else if email_textfield.isEditing == true{
            password_textfield.becomeFirstResponder()
        }else if password_textfield.isEditing == true{
            confirmpassword_textfield.becomeFirstResponder()
        }else if confirmpassword_textfield.isEditing == true{
            confirmpassword_textfield.resignFirstResponder()
        }
        return true
    }
    //    func textFieldDidBeginEditing(_ textField: UITextField) {
    //        if txtFieldPassword.isEditing == true{
    //            SignInPasswordEye.isHidden = false
    //        }else if SignUptxtFieldPassword.isEditing == true{
    //            SignUpPasswordEye.isHidden = false
    //        }else if txtFieldConfirmPassword.isEditing == true{
    //            SignUpconfirmPasswordEye.isHidden = false
    //        }
    //
    //
    //    }
    //    func textFieldDidEndEditing(_ textField: UITextField) {
    //        SignInPasswordEye.isHidden = true
    //        SignUpPasswordEye.isHidden = true
    //        SignUpconfirmPasswordEye.isHidden = true
    //    }
    
    
}
