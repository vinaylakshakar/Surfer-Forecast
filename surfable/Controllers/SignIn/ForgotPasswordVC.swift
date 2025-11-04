//
//  ForgotPasswordVC.swift
//  surfable
//
//  Created by Silstone Group on 25/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import Alamofire

class ForgotPasswordVC: UIViewController {

    var callApi = HttpClientApi()
    @IBOutlet weak var email_textfield: UITextField!
    override func viewDidLoad() {
        super.viewDidLoad()
    HideKeyboard()
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        setupProgressHud(view: view)
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
        //MARK:- placeholder Attributes
       
            email_textfield.attributedPlaceholder = NSAttributedString(string: "Email", attributes: [
                .foregroundColor: hexStringToUIColor(hex: "#374785"),
                .font: UIFont(name:"SFProDisplay-Regular", size: 18) as Any
                ])
    }

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    @IBAction func SignInBtnAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func SendBtnAction(_ sender: Any) {
        guard let emailTxt = email_textfield.text?.lowercased()  else {
            return
        }
        let trimmedemailTxtString = emailTxt.trimmingCharacters(in: .whitespaces)
        if isValidEmail(testStr: trimmedemailTxtString) == true{
            view.showProgress()
            let parameterDictionary = ["email":trimmedemailTxtString]
            callApi.callPostApi(apiFor: "ForgotPassword", parameters: parameterDictionary) { (response) in
                if  response.result.value != nil{
                    let value = response.result.value as! [String:Any]
                    print(value)
                    let mess = value["Message"] as! String
                    let status = value["status"] as! String
                    self.PresentAlert(message: mess, title: "SURFER Forecast")
                    if status == "success"{
                        self.view.dismissProgress()
                        AppLaunch.presentLogin()
                    }else{
                        self.view.dismissProgress()
                    }
                }else{
                    self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
              self.view.dismissProgress()
            }
        }else{
            PresentAlert(message:"Please fill valid email address.", title: "SURFER Forecast")
        }
    }
    @IBAction func backBtnAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    func HideKeyboard() {
        let tap :UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(DismissKeyboard))
        view.addGestureRecognizer(tap)
    }
    @objc func DismissKeyboard() {
        
        view.endEditing(true)
    }
}
extension ForgotPasswordVC:UITextFieldDelegate{
    //MARK:TEXTFIELD DELEGATE
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if email_textfield.isEditing == true{
            email_textfield.resignFirstResponder()
        }
        return true
}
}
