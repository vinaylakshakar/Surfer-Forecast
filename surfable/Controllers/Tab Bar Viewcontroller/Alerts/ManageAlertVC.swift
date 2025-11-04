//
//  ManageAlertVC.swift
//  surfable
//
//  Created by Silstone Group on 03/04/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
var locationIDtoDelete = Int()
class ManageAlertVC: UIViewController {
    
    let call = HttpClientApi()
    //var TriggerData = [NSDictionary]()
    var manageAlertData = [NSDictionary]()
    @IBOutlet weak var manageAlertTableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupProgressHud(view: view)
        getAlert()
        NotificationCenter.default.addObserver(self, selector: #selector(alertDeleted(notification:)), name:NSNotification.Name(rawValue:NotificationsKeys._managealert.rawValue), object: nil)
        
    }
    override func viewWillAppear(_ animated: Bool) {
        
    }
    @objc func alertDeleted(notification: NSNotification) {
        getAlert()
    }
    func getAlert(){
        // self.view.showProgress()
        
        call.callPostApi(apiFor: "Getallalerts", parameters: ["user_id" : USER_ID]) { (response) in
            self.manageAlertData.removeAll()
            if response.result.value != nil{
                let value = response.result.value as! [String:AnyObject]
                let status = value["status"] as! String
                if status == "success"{
                    let data = value["Manage_data"] as! [NSDictionary]
                    for i in data{
                        self.manageAlertData.append(i)
                    }
//                    let tridata = value["Trigger_data"] as! [NSDictionary]
//                    for n in tridata{
//                        self.TriggerData.append(n)
//                    }
                    print(self.manageAlertData)
                    self.manageAlertTableView.reloadData()
                    self.view.dismissProgress()
                }else{
                    self.view.dismissProgress()
                    self.manageAlertTableView.reloadData()
                    let Message = value["Message"] as! String
                    self.PresentAlert(message: Message, title: "SURFER Forecast")
                }
            }else{
                self.manageAlertTableView.reloadData()
                self.PresentAlert(message: "No data found.", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }
    
    // MARK: - ClearAlert
    func DeleteAlert(alertID:Int){
        self.view.showProgress()
        call.callGetApi(apiFor: "ClearAlert", parameters: "user_id=\(USER_ID)&alert_id=\(alertID)") { (response) in
            if response.result.value != nil{
                let value = response.result.value as! [String:AnyObject]
                let Message = value["Message"] as! String
                self.PresentAlert(message: Message, title: "SURFER Forecast")
                self.getAlert()
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationsKeys._triggeredalert.rawValue), object: nil)
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }
    func changeAlertState(alertID:Int,bool:Bool){
        self.view.showProgress()
        let params =  ["user_id" : "\(USER_ID)","alert_id":"\(alertID)","is_active":"\(bool)"]
        
        call.callPostApi(apiFor: "AlertState", parameters:params) { (response) in
            if response.result.value != nil{
                print(response.request?.url as Any)
                let value = response.result.value as! [String:AnyObject]
                let status = value["status"] as! String
                if status == "success"{
                    self.getAlert()
                    if bool == true{
                        self.PresentAlert(message: "Alert enabled successfully.", title: "SURFER Forecast")
                    }else{
                        self.PresentAlert(message: "Alert disabled successfully.", title: "SURFER Forecast")
                    }
                    self.view.dismissProgress()
                }else{
                    self.view.dismissProgress()
                    let Message = value["Message"] as! String
                    self.PresentAlert(message: Message, title: "SURFER Forecast")
                }
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }
    
    //    func getAlertDetail(alertID:Int){
    //         self.view.showProgress()
    //
    //        call.callPostApi(apiFor: "Getalertdetail", parameters: ["user_id" : USER_ID,"alert_id":alertID]) { (response) in
    //            if response.result.value != nil{
    //                let value = response.result.value as! [String:AnyObject]
    //                let status = value["status"] as! String
    //                if status == "success"{
    //                    let data = value["Data"] as! [NSDictionary]
    //                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "SetAlertVC") as! SetAlertVC
    //                    vc.alertToEditValue = data[0]
    //                    self.navigationController?.pushViewController(vc, animated: true)
    //                    self.view.dismissProgress()
    //                }else{
    //                    self.view.dismissProgress()
    //
    //                    let Message = value["Message"] as! String
    //                    self.PresentAlert(message: Message, title: "SURFER Forecast")
    //                }
    //            }else{
    //                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
    //                self.view.dismissProgress()
    //            }
    //        }
    //
    //    }
    @objc func toggleSwitch(_ sender:UISwitch) {
        changeAlertState(alertID: sender.tag, bool: sender.isOn)
    }
    
}
extension ManageAlertVC:UITableViewDelegate,UITableViewDataSource{
    func numberOfSections(in tableView: UITableView) -> Int {
        return manageAlertData.count
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ManageAlertTVCell", for: indexPath) as! ManageAlertTVCell
       cell.BackgroundImg.image = UIImage(named:"surfable_background")
        let Data = manageAlertData[indexPath.section]
        let swellhtmin = Data["secondaryswell_height_mini"] as? Double ?? 0
        let swellhtmax = Data["secondaryswell_height_max"] as? Double ?? 0
        let swellpermin = Data["secondaryswell_period_mini"] as? Int
        let swellpermax = Data["secondaryswell_period_max"] as? Int
        let swellDirmin = Get_Direction(Direction_in_Degree: Data["secondaryswell_direction_mini"] as? Double ?? 0)
        let swellDirmax = Get_Direction(Direction_in_Degree: Data["secondaryswell_direction_max"] as? Double ?? 0)
        let wavehtmin = Data["primaryswell_height_mini"] as? Double ?? 0
        let wavehtmax = Data["primaryswell_height_max"] as? Double ?? 0
        let wavepermin = Data["primaryswell_period_mini"] as? Int
        let wavepermax = Data["primaryswell_period_max"] as? Int
        let waveDirmin = Get_Direction(Direction_in_Degree: Data["primaryswell_direction_mini"] as? Double ?? 0)
        let waveDirmax = Get_Direction(Direction_in_Degree: Data["primaryswell_direction_max"] as? Double ?? 0)
        let windspeedmin = Data["windspeed_mini"] as? Double ?? 0
        let windspeedmax = Data["windspeed_max"] as? Double ?? 0
        let windDirmin = Get_Direction(Direction_in_Degree:Data["winddirection_mini"] as? Double ?? 0)
        let windDirmax = Get_Direction(Direction_in_Degree:Data["winddirection_max"] as? Double ?? 0)
        let airtempmini = Data["airtemp_mini"] as? Double ?? 0
        let airtempmax = Data["airtemp_max"] as? Double ?? 0
        let alertmatchmini = Data["alert_match_mini"] as? Int
        let alertmatchmax = Data["alert_match_max"] as? Int
        let setalertrangemin = Data["setalertrangemin"] as? Int
        let setalertrangemax = Data["setalertrangemax"] as? Int
        let tideheightMini = Data["tideheight_Mini"] as? Double ?? 0
        let tideheightmax = Data["tideheight_max"] as? Double ?? 0
        let watertempmini = Data["watertemp_mini"] as? Double ?? 0
        let watertempmax = Data["watertemp_max"] as? Double ?? 0
        let Weather = Data["Weather"] as? String ?? ""
        if Weather == "Select Weather"{
            cell.weatherCondition.text = ""
        }else{
            cell.weatherCondition.text = Weather
        }
        let Weatherimage = Data["WeatherImage"] as? String ?? ""
        cell.weatherImg.sd_setImage(with: URL(string:Weatherimage), placeholderImage: UIImage(named: "weather"), options: .continueInBackground, completed: nil)
        let alertIDtag = Data["id"] as? Int
        cell.switchBtn.tag = alertIDtag ?? 0
        cell.switchBtn.addTarget(self, action: #selector(toggleSwitch(_ :)), for:.valueChanged)
        cell.locationNameLbl.text = Data["locationname"] as? String
        cell.regionLbl.text = Data["Region"] as? String
        cell.switchBtn.isOn = Data["is_active"] as! Bool
        cell.alertDaysRangeLbl.text = "\(setalertrangemin ?? 0) - \(setalertrangemax ?? 0) Days"
        cell.alertMatchRangeLbl.text = "\(alertmatchmini ?? 0) - \(alertmatchmax ?? 0) %"
        if UNITS == "US"{
            cell.swellHtLbl.text = "\((swellhtmin.roundedHeightMeterToFeet(roundPlaces: 1)).cleanValue) - \((swellhtmax.roundedHeightMeterToFeet(roundPlaces: 1)).cleanValue)Ft"
            cell.swellDirLbl.text = "\(swellDirmin) - \(swellDirmax)"
            cell.swellperiodLbl.text = "\(swellpermin ?? 0) - \(swellpermax ?? 0)s"
            cell.waveHtLbl.text = "\(wavehtmin.roundedHeightMeterToFeet(roundPlaces: 1).cleanValue) - \(wavehtmax.roundedHeightMeterToFeet(roundPlaces: 1).cleanValue)Ft"
            cell.waveDirLbl.text = "\(waveDirmin) - \(waveDirmax)"
            cell.waveperiodLbl.text = "\(wavepermin ?? 0) - \(wavepermax ?? 0)s"
            cell.windSpeedLbl.text = "\(windspeedmin.roundedSpeedMpsToMph(roundPlaces: 1).cleanValue) - \(windspeedmax.roundedSpeedMpsToMph(roundPlaces: 1).cleanValue)mi/h"
            cell.windDirLbl.text = "\(windDirmin) - \(windDirmax)"
            cell.tideHtRangeLbl.text = "\(tideheightMini.roundedHeightMeterToFeet(roundPlaces: 1).cleanValue) - \(tideheightmax.roundedHeightMeterToFeet(roundPlaces: 1).cleanValue)Ft"
            cell.airTempRangeLbl.text = "\(airtempmini.roundedDecimalToFahrenheit(roundPlaces: 1).cleanValue) - \(airtempmax.roundedDecimalToFahrenheit(roundPlaces: 1).cleanValue)°F"
            cell.waterTempRangeLbl.text = "\(watertempmini.roundedDecimalToFahrenheit(roundPlaces: 1).cleanValue) - \(watertempmax.roundedDecimalToFahrenheit(roundPlaces: 1).cleanValue)°F"
        }else{
            cell.swellHtLbl.text = "\((swellhtmin.rounded(toPlaces:1)).cleanValue) - \((swellhtmax.rounded(toPlaces:1)).cleanValue)Mt"
            cell.swellDirLbl.text = "\(swellDirmin) - \(swellDirmax)"
            cell.swellperiodLbl.text = "\(swellpermin ?? 0) - \(swellpermax ?? 0)s"
            cell.waveHtLbl.text = "\((wavehtmin.rounded(toPlaces:1) ).cleanValue) - \((wavehtmax.rounded(toPlaces: 1)).cleanValue)Mt"
            cell.waveDirLbl.text = "\(waveDirmin) - \(waveDirmax)"
            cell.waveperiodLbl.text = "\(wavepermin ?? 0) - \(wavepermax ?? 0)s"
            cell.windSpeedLbl.text = "\((windspeedmin.rounded(toPlaces: 1) ).cleanValue) - \((windspeedmax.rounded(toPlaces: 1) ).cleanValue)mt/s"
            cell.windDirLbl.text = "\(windDirmin) - \(windDirmax)"
            cell.tideHtRangeLbl.text = "\((tideheightMini.rounded(toPlaces:1)).cleanValue) - \((tideheightmax.rounded(toPlaces:1) ).cleanValue)Mt"
            cell.airTempRangeLbl.text = "\((airtempmini.rounded(toPlaces:1)).cleanValue) - \((airtempmax.rounded(toPlaces: 1) ).cleanValue)°C"
            cell.waterTempRangeLbl.text = "\((watertempmini.rounded(toPlaces:1)).cleanValue) - \((watertempmax.rounded(toPlaces:1) ).cleanValue)°C"
        }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        let data = manageAlertData[indexPath.section]
//        let vc = storyboard?.instantiateViewController(withIdentifier: "ForcastDetailByLocationVC") as! ForcastDetailByLocationVC
//        vc.loc_data = data
//        self.navigationController?.pushViewController(vc, animated: true)
        let manageData = self.manageAlertData[indexPath.section]
        let locID = manageData["locationid"] as! Int
        selectedLocationForAlert = manageData["locationname"] as! String
        locationIDforAlert = "\(locID)"
        let alertid = manageData["id"] as! Int
        alertID = "\(alertid)"
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "SetAlertVC") as! SetAlertVC
        vc.modalPresentationStyle = .fullScreen
        vc.alertToEditValue = manageData
        vc.modalPresentationStyle = .fullScreen
        self.present(vc, animated: true, completion: nil)
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 213
    }
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let DeleteAction = UIContextualAction(style: .normal, title: "Delete") { (action, sourceView, completionHandler) in
            let Data = self.manageAlertData[indexPath.section]
            let alertid = Data["id"] as! Int
            locationIDtoDelete = Data["locationid"] as! Int
            self.DeleteAlert(alertID:alertid)
            
            completionHandler(true)
        }
        DeleteAction.backgroundColor = hexStringToUIColor(hex: "#F76C6C")
        let alertAction = UIContextualAction(style: .normal, title: "Edit") { (action, sourceView, completionHandler) in
            
            let manageData = self.manageAlertData[indexPath.section]
            let locID = manageData["locationid"] as! Int
            selectedLocationForAlert = manageData["locationname"] as! String
            locationIDforAlert = "\(locID)"
            let alertid = manageData["id"] as! Int
            alertID = "\(alertid)"
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "SetAlertVC") as! SetAlertVC
            vc.modalPresentationStyle = .fullScreen
            vc.alertToEditValue = manageData
            vc.modalPresentationStyle = .fullScreen
            self.present(vc, animated: true, completion: nil)
            
            completionHandler(true)
        }
        alertAction.backgroundColor = hexStringToUIColor(hex: "#9FCFFF")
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
        view.backgroundColor = UIColor.clear
        return headerView
    }
}
