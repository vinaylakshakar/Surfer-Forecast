//
//  termsAndConditionVC.swift
//  surfable
//
//  Created by Silstone Group on 03/04/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import WebKit
import PMAlertController

class termsAndConditionVC: UIViewController {

    var htmlString = ""
    var agreeStatus = Bool()
    @IBOutlet weak var myWebView: WKWebView!
    override func viewDidLoad() {
        super.viewDidLoad()
        self.myWebView.loadHTMLString(self.htmlString, baseURL: nil)
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        
    }

    
    // MARK: - ACTION

    @IBAction func backBtnAction(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
   
}
