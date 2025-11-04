//
//  FavouritesByLocationVC.swift
//  surfable
//
//  Created by Silstone Group on 22/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import SDWebImage
import CoreLocation
import MoEngage

class FavouritesByLocationVC: UIViewController {
    
    var apicalltimecount = 0
    var currentTime = ""
    var currentHour = ""
    var isLoadingLocations = false
    var call = HttpClientApi()
    var TrackEvent = Events()
    var loc_data = [NSDictionary]()
    var alertedLocId = [String]()
    var images = ["1","2","3","4","5","6","7","8","9","10","11","12","13","14","15","16","17","18","19","20","21","22","23","24","25","26","27","28","29","30","31","32","33","34","35"]
    @IBOutlet weak var table_view: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print(_APP_VERSION)
        getUnitsUserSaved()
        setupProgressHud(view: view)
        GetFavourite()
        NotificationCenter.default.addObserver(self, selector: #selector(FavouriteAdded(notification:)), name:NSNotification.Name(rawValue: NotificationsKeys._favouriteAdded.rawValue), object: nil)
        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
        
    }
    override func viewDidAppear(_ animated: Bool) {
        
        
    }
    @objc func FavouriteAdded(notification: NSNotification) {
        GetFavourite()
    }
    
    //MARK: API CALL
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
                            _ = data["email"] as! String
                            _ = data["name"] as! String
                            let Img = data["profile_image"] as! String
                            _ = data["is_enable"] as! String
                            UserDefaults.standard.set(Img, forKey:UserDefaultKeys._ImgUrl.rawValue)
                            if units != ""{
                                UNITS = units
                            }
                            self.GetUserFavourite()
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
    //MARK: GET ALL ALERT
    func getAlert(){
        call.callPostApi(apiFor: "Getallalerts", parameters: ["user_id" : USER_ID]) { (response) in
            self.alertedLocId.removeAll()
            if response.result.value != nil{
                let value = response.result.value as! [String:AnyObject]
                let status = value["status"] as! String
                if status == "success"{
                    let data = value["Trigger_data"] as! [NSDictionary]
                    for i in data{
                        let locID = i["locationid"] as! Int
                        self.alertedLocId.append(String(locID))
                    }
                    self.table_view.reloadData()
                }else{
                    self.table_view.reloadData()
                }
            }else{
                self.table_view.reloadData()
            }
        }
    }
    func UnfavouriteLocation(locID:String,locationName:String,regionName:String)  {
        call.callPostApi(apiFor: "UnFavorite", parameters: ["user_id" : USER_ID,"location_id":locID ,"image_id":"","Isimage":0]) { (response) in
            if response.result.value != nil{
                let value = response.result.value as! [String:Any]
                let status = value["status"] as! String
                if status == "success"{
                    self.PresentAlert(message: "Location is unfavorite now.", title: "SURFER Forecast")
                    self.TrackEvent.DELETE_FAVOURITES(CITY_NAME: locationName, COUNTRY_NAME: regionName)
                    self.GetFavourite()
                    self.GetUserFavourite()
                }else{
                    //UnFavorite
                    self.PresentAlert(message: "Could't remove Location from Favorites list for now.", title: "SURFER Forecast")
                    self.table_view.reloadData()
                }
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }
    // MARK: - GET USER FAVOURITES
    func GetFavourite() {
        self.loc_data.removeAll()
        self.view.showProgress()
        call.callGetApi(apiFor: "Userfavorite", parameters: "user_id=\(USER_ID)") { (response) in
            if response.result.value != nil{
                let value = response.result.value as! [String:AnyObject]
                let status = value["status"] as! String
                if status == "fail"{
                    self.table_view.reloadData()
                    self.view.dismissProgress()
                    self.PresentAlert(message: "No Record Found !", title: "SURFER Forecast")
                }else{
                    let data = value["Data"] as! [NSDictionary]
                    for i in data{
                        self.loc_data.append(i)
                    }
                    self.view.dismissProgress()
                    self.table_view.reloadData()
                    self.getAlert()
                }
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
                self.table_view.reloadData()
            }
        }
    }
}
extension FavouritesByLocationVC:UITableViewDataSource,UITableViewDelegate{
    
    //MARK: TABLEVIEW DATASOURCE
    func numberOfSections(in tableView: UITableView) -> Int {
        return loc_data.count
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "favouritesLocTVCell", for: indexPath) as! favouritesLocTVCell
        let i = loc_data[indexPath.section]
        let favLocId = i["locationid"] as! String
        if alertedLocId.contains(favLocId){
            cell.alertCreatedImg.isHidden = false
        }else{
            cell.alertCreatedImg.isHidden = true
        }
        cell.BackGroundImg.image = UIImage(named:"surfable_background")
//        cell.BackGroundImg.sd_setImage(with: URL(string:i["locationimage"] as! String ), placeholderImage: UIImage(named: "1"), options: .continueInBackground, completed: nil)
        cell.beachLocation.text = i["locationname"] as? String
        cell.beachStateLocation.text = i["region"] as? String
        let air:String = i["airTemperature"] as? String ?? "0"
        let aitTemp = Double(air) ?? 0.0
        if UNITS == "Metric"{
            cell.airTemperatureLbl.text = "\(aitTemp.rounded(toPlaces: 1))°C"
        }else{
            cell.airTemperatureLbl.text = "\(aitTemp.roundedDecimalToFahrenheit(roundPlaces: 1))°F"
        }
        let water = i["watertemprature"] as? String ?? "0"
        let waterTemp = Double(water) ?? 0.0
        if UNITS == "Metric"{
            cell.waterTemperatureLbl.text = "\(waterTemp.rounded(toPlaces: 1))°C"
        }else{
            cell.waterTemperatureLbl.text = "\(waterTemp.roundedDecimalToFahrenheit(roundPlaces: 1))°F"
        }
        let waveDirection = i["waveDirection"] as? String ?? "0"
        let waveDir = Double(waveDirection) ?? 0.0
        let waveD = Get_Direction(Direction_in_Degree: waveDir)
        let waveHeight:String = i["waveHeight"] as? String ?? "0"
        let waveHt  = Double(waveHeight) ?? 0
        let wavePeriod = i["wavePeriod"] as? String ?? "0"
        let waveper = Double(wavePeriod) ?? 0
        if UNITS == "Metric"{
            cell.waveDescriptionLbl.text = "\(waveHt.rounded(toPlaces: 1))Mt \(waveD) \(waveper.rounded(toPlaces: 1))s"
        }else{
            cell.waveDescriptionLbl.text = "\(waveHt.roundedHeightMeterToFeet(roundPlaces: 1))FT \(waveD) \(waveper)s"
        }
        let swellval = i["swelldirection"] as? String ?? "0"
        let swelldir = Double(swellval)
        let swlDir = Get_Direction(Direction_in_Degree: swelldir ?? 0)
        let swellHeight = i["swellheight"] as? String ?? "0"
        let swlHt = Double(swellHeight) ?? 0
        let swellPeriod = i["swellPeriod"] as? String ?? "0"
        let swlper = Double(swellPeriod) ?? 0
        if UNITS == "Metric"{
            cell.swellDescriptionLbl.text = "\(swlHt.rounded(toPlaces: 1))Mt \(swlDir) \(swlper)s"
        }else{
            cell.swellDescriptionLbl.text = "\(swlHt.roundedHeightMeterToFeet(roundPlaces: 1))FT \(swlDir) \(swlper.rounded(toPlaces: 1))s"
        }
        let windDirection = i["windDirection"] as? String ?? "0"
        let windDir = Double(windDirection)
        let windD = Get_Direction(Direction_in_Degree: windDir ?? 0)
        let windSpeed = i["windSpeed"] as? String ?? "0"
        let windSp = Double(windSpeed) ?? 0
        
        if UNITS == "Metric"{
            cell.windDescriptionLbl.text = "\(windSp.rounded(toPlaces: 1))mt/s \(windD)"
        }else{
            cell.windDescriptionLbl.text = "\(windSp.roundedSpeedMpsToMph(roundPlaces: 1))mi/h \(windD)"
        }
        let seaLevel = i["seaLevel"] as? String ?? "0"
        let seaLev = Double(seaLevel) ?? 0
        if seaLev < 0.0{
            if UNITS == "Metric"{
                cell.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Falling"
                cell.tideimg.transform = CGAffineTransform.identity
            }else{
                cell.sealevelMLLW.text = "\(seaLev.roundedHeightMeterToFeet(roundPlaces: 2))FT Falling"
                cell.tideimg.transform = CGAffineTransform.identity
            }
        }else{
            if UNITS == "Metric"{
                cell.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Rising"
                cell.tideimg.transform = CGAffineTransform(rotationAngle: .pi)
            }else{
                cell.sealevelMLLW.text = "\(seaLev.roundedHeightMeterToFeet(roundPlaces: 2))FT Rising"
                cell.tideimg.transform = CGAffineTransform(rotationAngle: .pi)
            }
        }
        
        let Weather = i["Weather"] as? String ?? ""
        cell.currentweatherLbl.text = Weather
        let Weatherimage = i["Weatherimage"] as? String ?? ""
        cell.currentWeatherImg.sd_setImage(with: URL(string:Weatherimage), placeholderImage: UIImage(named: "weather"), options: .continueInBackground, completed: nil)
        return cell
    }
    //MARK: TABLEVIEW DELEGATE
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "ForcastDetailByLocationVC") as! ForcastDetailByLocationVC
        vc.loc_data = loc_data[indexPath.section]
        self.navigationController?.pushViewController(vc, animated: true)
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 213
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let DeleteAction = UIContextualAction(style: .normal, title: "Delete") { (action, sourceView, completionHandler) in
            let locData = self.loc_data[indexPath.section]
            let locID = locData["locationid"] as! String
            let location = locData["locationname"] as? String ?? ""
            let region = locData["region"] as? String ?? ""
            self.UnfavouriteLocation(locID:locID, locationName: location,regionName: region)
            completionHandler(true)
        }
        DeleteAction.backgroundColor = hexStringToUIColor(hex: "#F76C6C")
        let alertAction = UIContextualAction(style: .normal, title: "Set\nAlert") { (action, sourceView, completionHandler) in
            let locData = self.loc_data[indexPath.section]
            let ID = locData["locationid"] as! String
            locationIDforAlert = ID
            selectedLocationForAlert = locData["locationname"] as! String
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "SetAlertVC") as! SetAlertVC
            vc.modalPresentationStyle = .fullScreen
            self.present(vc, animated: true, completion: nil)
            
            completionHandler(true)
        }
        alertAction.backgroundColor = hexStringToUIColor(hex: "#9FCFFF")
        let preventSwipeFullAction = UISwipeActionsConfiguration(actions: [alertAction,DeleteAction])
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
