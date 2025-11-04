//
//  ContactVC.swift
//  surfable
//
//  Created by Silstone Group on 03/04/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import PMAlertController

class ContactVC: UIViewController {

    var call = HttpClientApi()
    @IBOutlet weak var email_textfield: UITextField!
    
    @IBOutlet weak var textview: UITextView!
    override func viewDidLoad() {
        super.viewDidLoad()
        if let email = UserDefaults.standard.value(forKey: "email") {
            email_textfield.attributedPlaceholder = NSAttributedString(string: email as! String, attributes: [
                .foregroundColor: hexStringToUIColor(hex: "#374785"),
                .font: UIFont(name:"SFProDisplay-Regular", size: 12) as Any
                ])
        }
        addTapGestToObj()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
    }
    //MARK: VIEW END EDITING
    func addTapGestToObj(){
        let tap :UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(DismissKeyboard))
        view.addGestureRecognizer(tap)
        
    }
    
    @objc func DismissKeyboard() {
        
        view.endEditing(true)
    }
    
    // MARK: - ACTIONS

    @IBAction func BackBtnTapped(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func sendBtnTapped(_ sender: Any) {
        //userid,FeedbackMessage
        let Feedback = textview.text as String
        let params = ["userid":"\(USER_ID)","FeedbackMessage":Feedback]
        call.callPostApi(apiFor: "feedbacksend", parameters: params) { (response) in
            if response.result.value != nil{
                let value = response.result.value as! [String:AnyObject]
                let Message = value["Message"] as! String
                if Message == "feedback submitted successfully!" {
//                    let alert = UIAlertController(title: "Surfable", message:Message, preferredStyle: UIAlertController.Style.alert)
//                    alert.setValue(NSAttributedString(string: "Surfable", attributes: [NSAttributedString.Key.font : UIFont(name:"Krub-Bold", size: 20) as Any, NSAttributedString.Key.foregroundColor :hexStringToUIColor(hex: "#374785")]), forKey: "attributedTitle")
//                    alert.addAction(UIAlertAction(title: "Ok", style: UIAlertAction.Style.default, handler: { action in
//                    self.navigationController?.popToRootViewController(animated: true)
//                    }))
//                    // show the alert
//                    self.present(alert, animated: true, completion: nil)
                    
                    self.disableTabbar()
                    let alertVC = PMAlertController(title: "SURFER Forecast", description: Message, image: UIImage(named: ""), style: .alert)
                    alertVC.alertView.backgroundColor = hexStringToUIColor(hex: "#BBDEFB")
                    alertVC.alertTitle.textColor = hexStringToUIColor(hex: "#374785")
                    alertVC.alertTitle.textAlignment = NSTextAlignment.left
                    alertVC.alertTitle.font = UIFont(name:"Krub-Bold", size: 20)
                    alertVC.alertDescription.textColor = UIColor.gray
                    alertVC.alertDescription.textAlignment = NSTextAlignment.left
                    alertVC.alertDescription.font = UIFont(name:"SegoeUI-Regular", size: 16)
                    alertVC.addAction(PMAlertAction(title: "Ok", style: .cancel, action: { () in
                        self.navigationController?.popToRootViewController(animated: true)
                        self.enableTabbar()
                    }))
                    self.present(alertVC, animated: true, completion: nil)
                }else{
                    self.PresentAlert(message: Message, title: "SURFER Forecast")
                }
                self.view.dismissProgress()
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }

}
