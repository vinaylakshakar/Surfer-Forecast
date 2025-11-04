//
//  AlertsVC.swift
//  surfable
//
//  Created by Silstone Group on 25/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import PMAlertController

class AlertsVC: UIViewController {
    
    let call = HttpClientApi()
    var triggerdData = [NSDictionary]()
    var images = ["1","2","3","4","5","6","7","8","9","10","11","12","13","14","15","16","17","18","19","20","21","22","23","24","25","26","27","28","29","30","31","32","33","34","35"]
    @IBOutlet weak var addBtnIcon: UIButton!
    @IBOutlet weak var clearAllBtnIcon: UIButton!
    @IBOutlet weak var triggerAlertTableView: UITableView!
    @IBOutlet weak var triggerAlertView: UIView!
    @IBOutlet weak var triggerBtn: UIButton!
    @IBOutlet weak var manageBtn: UIButton!
    @IBOutlet weak var BlueThickLine1: UIView!
    @IBOutlet weak var BlueThickLine2: UIView!
    @IBOutlet weak var triggerLbl: UILabel!
    @IBOutlet weak var manageLbl: UILabel!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        //navigationController?.addCustomTransitioning()
        self.navigationController?.navigationBar.isHidden = true
        getUnitsUserSaved()
        NotificationCenter.default.addObserver(self, selector: #selector(alertDeleted(notification:)), name:NSNotification.Name(rawValue: NotificationsKeys._triggeredalert.rawValue), object: nil)
        setupProgressHud(view: view)
        getAlert()
        BlueThickLine2.isHidden = true
        addBtnIcon.isHidden = true
        clearAllBtnIcon.isHidden = true
        triggerBtn.isUserInteractionEnabled = false
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        UserDefaults.standard.set(0, forKey:UserDefaultKeys._BadgeCount.rawValue)
        UIApplication.shared.applicationIconBadgeNumber = 0
        if let tabItems = tabBarController?.tabBar.items {
            // In this case we want to modify the badge number of the third tab:
            let tabItem = tabItems[3]
            tabItem.badgeValue = nil
        }
        
    }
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
                        UserDefaults.standard.set(Img, forKey:UserDefaultKeys._ImgUrl.rawValue)
                        if units != ""{
                            UNITS = units
                        }
//                        SEGAnalytics.shared()?.identify("f4ca124298", traits: [
//                            "name": name,
//                            "email": email
//                            ] ?? )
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
                }else{
                    self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
            }
        }
    }
    override func viewDidAppear(_ animated: Bool) {
        
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        self.tabBarItem.imageInsets.bottom = -5
        self.tabBarItem.imageInsets.top = 5
        self.tabBarItem.image = UIImage(named: "tabbar_alert_unselected")?.withRenderingMode(.alwaysOriginal)
        self.tabBarItem.selectedImage = UIImage(named: "tabbar_alert_selected")?.withRenderingMode(.alwaysOriginal)
        
    }
    @objc func alertDeleted(notification: NSNotification) {
        getAlert()
    }
    
    // MARK: - GET Alert
    func getAlert(){
        self.view.showProgress()
        call.callPostApi(apiFor: "Getallalerts", parameters: ["user_id":"\(USER_ID)"]) { (response) in
            self.triggerdData.removeAll()
            if response.result.value != nil{
                let value = response.result.value as! [String:AnyObject]
                let status = value["status"] as! String
                if status == "success"{
                    let data = value["Trigger_data"] as! [NSDictionary]
                    for i in data{
                        self.triggerdData.append(i)
                    }
                    
                    if self.addBtnIcon.isHidden == false{
                        self.clearAllBtnIcon.isHidden = true
                    }else{
                        self.clearAllBtnIcon.isHidden = false
                    }
                    self.view.dismissProgress()
                }else{
                    self.view.dismissProgress()
                    // self.triggerAlertTableView.reloadData()
                 //   let Message = value["Message"] as! String
                    self.PresentAlert(message: "No data found.", title: "SURFER Forecast")
                    if self.addBtnIcon.isHidden == false{
                        self.clearAllBtnIcon.isHidden = true
                    }else{
                        self.clearAllBtnIcon.isHidden = false
                    }
                }
                self.triggerAlertTableView.reloadData()
            }else{
                self.triggerAlertTableView.reloadData()
                self.PresentAlert(message: "No data found.", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }
    // MARK: - ClearAlert
    func DeleteAlert(alertID:Int,locationID:Int){
        self.view.showProgress()
        call.callGetApi(apiFor: "DeleteSubalert", parameters: "user_id=\(USER_ID)&alert_id=\(alertID)&locationid=\(locationID)") { (response) in
            if response.result.value != nil{
                let value = response.result.value as! [String:AnyObject]
                let Message = value["Message"] as! String
                self.PresentAlert(message: Message, title: "SURFER Forecast")
                self.getAlert()
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationsKeys._managealert.rawValue), object: nil)
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }
    
    // MARK: - CLEAR ALL ALERT
    func clearAllAlert() {
        call.callGetApi(apiFor: "ClearAllAlerts", parameters: "user_id=\(USER_ID)") { (response) in
            if response.result.value != nil{
                let value = response.result.value as! [String:AnyObject]
                let status = value["status"] as! String
                if status == "success"{
                    self.triggerdData.removeAll()
                    let Message = value["Message"] as! String
                    self.PresentAlert(message: Message, title: "SURFER Forecast")
                    self.triggerAlertTableView.reloadData()
                    self.view.dismissProgress()
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue:NotificationsKeys._managealert.rawValue), object: nil)
                }else{
                    self.view.dismissProgress()
                    self.triggerAlertTableView.reloadData()
                    let Message = value["Message"] as! String
                    self.PresentAlert(message: Message, title: "SURFER Forecast")
                }
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }
    
    
    // MARK: - ACTION
    
    @IBAction func clearAllAlertsAction(_ sender: Any) {
        // create the alert
        if triggerdData.count != 0{
//            let alert = UIAlertController(title: "SURFER Forecast", message:"Sure you want to clear all alert ?", preferredStyle: UIAlertController.Style.alert)
//            alert.setValue(NSAttributedString(string: "SURFER Forecast", attributes: [NSAttributedString.Key.font : UIFont(name:"Krub-Bold", size: 20) as Any, NSAttributedString.Key.foregroundColor :hexStringToUIColor(hex: "#374785")]), forKey: "attributedTitle")
//            // add an action (button)
//            alert.addAction(UIAlertAction(title: "Clear", style: UIAlertAction.Style.destructive, handler: { action in
//
//                self.clearAllAlert()
//
//            }))
//            alert.addAction(UIAlertAction(title: "No", style: UIAlertAction.Style.default, handler: { action in
//
//
//            }))
//            // show the alert
//            self.present(alert, animated: true, completion: nil)
            
            self.disableTabbar()
            let alertVC = PMAlertController(title: "SURFER Forecast", description: "Sure you want to clear all alert ?", image: UIImage(named: ""), style: .alert)
            alertVC.alertView.backgroundColor = hexStringToUIColor(hex: "#BBDEFB")
            alertVC.alertTitle.textColor = hexStringToUIColor(hex: "#374785")
            alertVC.alertTitle.textAlignment = NSTextAlignment.left
            alertVC.alertTitle.font = UIFont(name:"Krub-Bold", size: 20)
            alertVC.alertDescription.textColor = UIColor.gray
            alertVC.alertDescription.textAlignment = NSTextAlignment.left
            alertVC.alertDescription.font = UIFont(name:"SegoeUI-Regular", size: 16)
            alertVC.addAction(PMAlertAction(title: "Clear", style: .default, action: { () in
                self.clearAllAlert()
                self.enableTabbar()
            }))
            alertVC.addAction(PMAlertAction(title: "No  ", style: .cancel, action: { () in
                self.enableTabbar()
            }))
            self.present(alertVC, animated: true, completion: nil)
            
            
        }else{
            self.PresentAlert(message: "You don't have any saved alert.", title: "SURFER Forecast")
        }
        
        
    }
    @IBAction func addBtnAction(_ sender: Any) {
        let vc  = storyboard?.instantiateViewController(withIdentifier: "SetAlertVC") as! SetAlertVC
        selectedLocationForAlert = ""
        alertID = ""
        locationIDforAlert = ""
        vc.modalPresentationStyle = .fullScreen
        self.present(vc, animated: true, completion: nil)
    }
    @IBAction func triggeredBtnAction(_ sender: Any) {
        addBtnIcon.isHidden = true
        if triggerdData.count != 0{
            clearAllBtnIcon.isHidden = false
        }else{
            clearAllBtnIcon.isHidden = true
        }
        triggerAlertView.isHidden = false
        triggerBtn.isUserInteractionEnabled = false
        manageBtn.isUserInteractionEnabled = true
        triggerLbl.textColor = hexStringToUIColor(hex: "#374785")
        triggerLbl.font = UIFont(name:"OpenSans-Bold", size: 13)
        manageLbl.textColor = hexStringToUIColor(hex: "#9FCFFF")
        manageLbl.font = UIFont(name:"OpenSans-Bold", size: 12)
        BlueThickLine2.isHidden = true
        BlueThickLine1.isHidden = false
    }
    @IBAction func manageBtnAction(_ sender: Any) {
        clearAllBtnIcon.isHidden = true
        addBtnIcon.isHidden = false
        triggerAlertView.isHidden = true
        manageBtn.isUserInteractionEnabled = false
        triggerBtn.isUserInteractionEnabled = true
        manageLbl.textColor = hexStringToUIColor(hex: "#374785")
        manageLbl.font = UIFont(name:"OpenSans-Bold", size: 13)
        triggerLbl.textColor = hexStringToUIColor(hex: "#9FCFFF")
        triggerLbl.font = UIFont(name:"OpenSans-Bold", size: 12)
        BlueThickLine1.isHidden = true
        BlueThickLine2.isHidden = false
        
    }
    
    
}
extension AlertsVC:UITableViewDelegate,UITableViewDataSource{
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return triggerdData.count
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TriggeredAlertTVCell", for: indexPath) as! TriggeredAlertTVCell
        cell.BackgroundImg.image = UIImage(named:"surfable_background")
        let Data = triggerdData[indexPath.section]
        cell.dateLbl.text = Data["AlertDate"] as? String
        cell.locationNameLbl.text = Data["locationname"] as? String
        cell.regionLbl.text = Data["Region"] as? String
        let percent = Data["Percentage"] as? Int ?? 0
        cell.alertMatchPercentage.text = "\(percent)%"
        if percent <= 50{
            cell.alertMatchColorView.backgroundColor = hexStringToUIColor(hex: "#F76C6C")
        }else if percent >= 51 && percent <= 70{
            cell.alertMatchColorView.backgroundColor = hexStringToUIColor(hex: "#F76C6C")
        }else if percent >= 71 && percent <= 90{
            cell.alertMatchColorView.backgroundColor = hexStringToUIColor(hex: "#F76C6C")
        }else if percent >= 91 && percent <= 100{
            cell.alertMatchColorView.backgroundColor = hexStringToUIColor(hex: "#F76C6C")
        }else if percent == 0{
            cell.alertMatchColorView.backgroundColor = hexStringToUIColor(hex: "#F76C6C")
        }
        cell.isalertMatch.text = Data["is_alert_match"] as? Bool == true ? "Match" : "Not Match"
        cell.priSwllHtImg.isAlertActiveImg(value:Data["is_primaryswell_height"] as! Bool)
        cell.priSwllDirImg.isAlertActiveImg(value:Data["is_primaryswell_direction"] as! Bool)
        cell.priSwllPeriodImg.isAlertActiveImg(value:Data["is_primaryswell_period"] as! Bool)
        cell.SecSwllDirImg.isAlertActiveImg(value:Data["is_secondaryswell_direction"] as! Bool)
        cell.SecSwllHtImg.isAlertActiveImg(value:Data["is_secondaryswell_height"] as! Bool)
        cell.SecSwllPeriodImg.isAlertActiveImg(value:Data["is_secondaryswell_period"] as! Bool)
        cell.ConditionImg.isAlertActiveImg(value:Data["is_WeatherMatch"] as! Bool)
        cell.TideHtImg.isAlertActiveImg(value:Data["is_tide_height"] as! Bool)
        cell.WaterTempImg.isAlertActiveImg(value:Data["is_water_temp"] as! Bool)
        cell.WindDirImg.isAlertActiveImg(value:Data["is_winddirection"] as! Bool)
        cell.WindSpeedImg.isAlertActiveImg(value:Data["is_windspeed"] as! Bool)
        cell.airTempImg.isAlertActiveImg(value:Data["is_air_temp"] as! Bool)
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let data = triggerdData[indexPath.section]
        let vc = storyboard?.instantiateViewController(withIdentifier: "ForcastDetailByLocationVC") as! ForcastDetailByLocationVC
        vc.loc_data = data
        vc.hitApiForAlert = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 233
    }
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let DeleteAction = UIContextualAction(style: .normal, title: "Clear") { (action, sourceView, completionHandler) in
            let Data = self.triggerdData[indexPath.section]
            let alertid = Data["id"] as! Int
            let locationid = Data["locationid"] as! Int
            self.DeleteAlert(alertID:alertid, locationID: locationid)
            
            completionHandler(true)
        }
        DeleteAction.backgroundColor = hexStringToUIColor(hex: "#F76C6C")
        
        
        let preventSwipeFullAction = UISwipeActionsConfiguration(actions: [DeleteAction])
        preventSwipeFullAction .performsFirstActionWithFullSwipe = false // set false to disable full swipe action
        return preventSwipeFullAction
    }
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 10
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView()
        view.backgroundColor = UIColor.white
        return headerView
    }
    
}

