//
//  ProfileSettingVC.swift
//  surfable
//
//  Created by Silstone Group on 03/04/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import Alamofire
import Photos
import PMAlertController

class ProfileSettingVC: UIViewController {
    
    var call = HttpClientApi()
    private let imageService = ImagePickerService()
    let imagePicker = UIImagePickerController()
    @IBOutlet weak var paswrdInfoView: UIView!
    @IBOutlet weak var emailViewHeight: NSLayoutConstraint!
    @IBOutlet weak var profileImg: UIImageView!
    @IBOutlet weak var name_textfield: UITextField!
    @IBOutlet weak var email_textfield: UITextField!
    @IBOutlet weak var password_textfield: UITextField!
    @IBOutlet weak var confirmpassword_textfield: UITextField!
    var updatingwithimage = false
    override func viewDidLoad() {
        super.viewDidLoad()
        paswrdInfoView.alpha = 0
        setupProgressHud(view:view)
        addTapGestToObj()
        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        //        imagePicker.delegate = self
        //        imagePicker.allowsEditing = true
        setupProgressHud(view: view)
        setUpProfile()
        
    }
    //MARK : TAP ON SCREEN TO DISMISS KEYBOARD
    func addTapGestToObj(){
        let tap :UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(DismissKeyboard))
        view.addGestureRecognizer(tap)
    }
    @objc func DismissKeyboard() {
        view.endEditing(true)
    }
    func checkPermission() {
        let photoAuthorizationStatus = PHPhotoLibrary.authorizationStatus()
        switch photoAuthorizationStatus {
        case .authorized:
            print("Access is granted by user")
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization({
                (newStatus) in
                print("status is \(newStatus)")
                if newStatus ==  PHAuthorizationStatus.authorized {
                    /* do stuff here */
                    print("success")
                }
            })
            print("It is not determined until now")
        case .restricted:
            // same same
            print("User do not have access to photo album.")
        case .denied:
            // same same
            print("User has denied the permission.")
        default : break
        }
    }
    
    @IBAction func updateProfilePictureBtn(_ sender: Any) {
        checkPermission()
        self.updatingwithimage = true
        imageService.pickImage(from: self) {[weak self] image in
            self?.profileImg.image = image
        }
    }
    //MARK:- placeholder Attributes
    func setUpProfile() {
        if let url = UserDefaults.standard.value(forKey: "ImgUrl") as? String {
            let Imgurl = URL.init(string: url)
            profileImg.sd_setImage(with:Imgurl , placeholderImage: UIImage(named: "user"))
        }
        if let name = UserDefaults.standard.value(forKey: "name") {
            name_textfield.attributedPlaceholder = NSAttributedString(string: name as! String, attributes: [
                .foregroundColor: hexStringToUIColor(hex: "#374785"),
                .font: UIFont(name:"SFProDisplay-Regular", size: 18) as Any
            ])
        }
        if let email = UserDefaults.standard.value(forKey: "email") {
            //            if email as! String == ""{
            //                emailViewHeight.constant = 0
            //            }else{
            //                emailViewHeight.constant = 46
            //            }
            email_textfield.attributedPlaceholder = NSAttributedString(string: email as! String, attributes: [
                .foregroundColor: hexStringToUIColor(hex: "#374785"),
                .font: UIFont(name:"SFProDisplay-Regular", size: 18) as Any
            ])
        }
        password_textfield.attributedPlaceholder = NSAttributedString(string: "New Password", attributes: [
            .foregroundColor: hexStringToUIColor(hex: "#374785"),
            .font: UIFont(name:"SFProDisplay-Regular", size: 18) as Any
        ])
        confirmpassword_textfield.attributedPlaceholder = NSAttributedString(string: "Confirm Password", attributes: [
            .foregroundColor: hexStringToUIColor(hex: "#374785"),
            .font: UIFont(name:"SFProDisplay-Regular", size: 18) as Any
        ])
    }
    //MARK: DELETE ACCOUNT
    func deleteAccount() {
        view.showProgress()
        call.callGetApi(apiFor: "DeleteAccount", parameters: "user_id=\(USER_ID)") { (response) in
            if response.result.value != nil{
                let value = response.result.value as! [String:AnyObject]
                let status = value["status"] as! String
                let Message = value["Message"] as! String
                self.PresentAlert(message: Message, title: "SURFER Forecast")
                if status == "success"{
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
                self.view.dismissProgress()
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }
    // MARK: - Actions
    @IBAction func DeleteBtnAction(_ sender: Any) {
        //        let alert = UIAlertController(title: "SURFER Forecast", message:"Sure you want to delete your SURFER Forecast account ?", preferredStyle: UIAlertController.Style.alert)
        //        alert.setValue(NSAttributedString(string: "SURFER Forecast", attributes: [NSAttributedString.Key.font : UIFont(name:"Krub-Bold", size: 20) as Any, NSAttributedString.Key.foregroundColor :hexStringToUIColor(hex: "#374785")]), forKey: "attributedTitle")
        //        // add an action (button)
        //        alert.addAction(UIAlertAction(title: "Delete", style: UIAlertAction.Style.destructive, handler: { action in
        //            self.deleteAccount()
        //        }))
        //        alert.addAction(UIAlertAction(title: "No", style: UIAlertAction.Style.default, handler: { action in
        //        }))
        //        // show the alert
        //        self.present(alert, animated: true, completion: nil)
        
        self.disableTabbar()
        let alertVC = PMAlertController(title: "SURFER Forecast", description: "Sure you want to delete your SURFER Forecast account ?", image: UIImage(named: ""), style: .alert)
        alertVC.alertView.backgroundColor = hexStringToUIColor(hex: "#BBDEFB")
        alertVC.alertTitle.textColor = hexStringToUIColor(hex: "#374785")
        alertVC.alertTitle.textAlignment = NSTextAlignment.left
        alertVC.alertTitle.font = UIFont(name:"Krub-Bold", size: 20)
        alertVC.alertDescription.textColor = UIColor.gray
        alertVC.alertDescription.textAlignment = NSTextAlignment.left
        alertVC.alertDescription.font = UIFont(name:"SegoeUI-Regular", size: 16)
        alertVC.addAction(PMAlertAction(title: "Delete", style: .default, action: { () in
            self.deleteAccount()
            self.enableTabbar()
        }))
        alertVC.addAction(PMAlertAction(title: "No", style: .cancel, action: { () in
            self.enableTabbar()
        }))
        self.present(alertVC, animated: true, completion: nil)
        
    }
    @IBAction func passwordEyeBtn(_ sender: Any) { password_textfield.isSecureTextEntry.toggle()
    }
    @IBAction func confirmpasswordEyeBtn(_ sender: Any) {
        confirmpassword_textfield.isSecureTextEntry.toggle()
    }
    @IBAction func BackBtn(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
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
    @IBAction func saveBtnTapped(_ sender: Any) {
        let password = password_textfield.text
        UserDefaults.standard.removeObject(forKey: "ImgUrl")
        UserDefaults.standard.synchronize()
        guard let confirmpassword = confirmpassword_textfield.text else{return}
        if password == confirmpassword{
            if password?.count == 0{
                self.view.showProgress()
                sendImgInMultipart()
            }else{
                let isValid = isValidPassword(password:confirmpassword)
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
                    self.view.showProgress()
                    sendImgInMultipart()
                }
            }
        }else{
            self.PresentAlert(message: "Please enter confirm password again.", title: "SURFER Forecast")
        }
        
    }
    //SEND IMAGE IN MULTIPART
    func sendImgInMultipart()  {
        guard let name = UserDefaults.standard.value(forKey:"name") else{return}
        guard let email = UserDefaults.standard.value(forKey:"email") else{return}
        guard let confirmpassword = confirmpassword_textfield.text else{return}
        guard let imageData = self.profileImg.image!.jpegData(compressionQuality: 0.2) else { return  }
        var parameters = [String:String]()
        parameters = ["user_id" :"\(USER_ID)","name": name,"email":email,"password":confirmpassword] as! [String : String]
        let headers: HTTPHeaders = [
            "Content-Type": "multipart/form-data",
            "Accept":"application/json"
        ]
        let randomInt = String(Int.random(in: 0..<100))
        Alamofire.upload(multipartFormData: { (multipartFormData) in
            multipartFormData.append(imageData, withName: "Profile_image", fileName: "profile\(randomInt).jpeg", mimeType: "image/jpeg")
            for (key, value) in parameters {
                multipartFormData.append(Data(value.utf8), withName: key)
            }
        }, to: "\(baseUrl)/api/UpdateProfile",method: .post, headers: headers, encodingCompletion: { (encodingResult) in
            switch encodingResult {
            case .success(let upload, _, _):
                upload.uploadProgress(closure: { (Progress) in
                    print("Upload Progress: \(Progress.fractionCompleted)")
                })
                upload.validate()
                upload.responseJSON { response in
                    if let JSON = response.result.value as? [String:Any] {
                        print("JSON: \(JSON)")
                        
                        let status = JSON["status"] as? String
                        let Message = JSON["Message"] as! String
                        if status == "success"{
                            self.PresentAlert(message: Message, title: "SURFER Forecast")
                            self.getUnitsUserSaved()
                            self.password_textfield.text = ""
                            self.confirmpassword_textfield.text = ""
                            self.navigationController?.popViewController(animated: true)
                            self.view.dismissProgress()
                        }else{
                            self.view.dismissProgress()
                        }
                    }else{
                        self.view.dismissProgress()
                    }
                }
            case .failure(let encodingError):
                print(encodingError)
            }
        })
    }
    //MARK: GET PROFILE
    func getUnitsUserSaved() {
        if UserDefaults.standard.value(forKey: "userID") != nil{
            let userID = UserDefaults.standard.value(forKey: "userID") as! NSNumber
            print("userID : ",userID)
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
                        UserDefaults.standard.synchronize()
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
}
extension ProfileSettingVC:UITextFieldDelegate{
    //MARK:TEXTFIELD DELEGATE
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if password_textfield.isEditing == true{
            password_textfield.becomeFirstResponder()
        }else if confirmpassword_textfield.isEditing == true{
            confirmpassword_textfield.resignFirstResponder()
        }
        return true
    }
}
