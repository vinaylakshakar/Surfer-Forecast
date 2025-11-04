//
//  ListingLocationsVC.swift
//  surfable
//
//  Created by Silstone Group on 22/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import CoreLocation
import Alamofire

var needToRefreshLocationList = false
var isFav_Location = false
var isNearBy_Location = true
var dataOffset = 1
var Range = 0
var listing_loc_data = [NSDictionary]()
class ListingLocationsVC: UIViewController {
    var isSortAlphabetically = false
    var sorting = "ascending"
    var images = ["1","2","3","4","5","6","7","8","9","10","11","12","13","14","15","16","17","18","19","20","21","22","23","24","25","26","27","28","29","30","31","32","33","34","35"]
    @IBOutlet weak var sortingBtn: UIButton!
    @IBOutlet weak var searchBar: UISearchBar!
    var cellHeightsDictionary: [AnyHashable : Any] = [:]
    var shouldShowSearchResults = false
    var call = HttpClientApi()
    var TrackEvent = Events()
    var filteredData = [NSDictionary]()
    @IBOutlet weak var tableView: UITableView!
    var spinner = UIActivityIndicatorView()
    var count = 10
    override func viewDidLoad() {
        super.viewDidLoad()
        setupProgressHud(view: view)
        NotificationCenter.default.addObserver(self, selector: #selector(ref1(notification:)), name:NSNotification.Name(rawValue:NotificationsKeys._refreshListLocation.rawValue), object: nil)
        viewWillAppearFunc()
    }
    @objc func ref1(notification: NSNotification) {
        needToRefreshLocationList = true
        viewWillAppearFunc()
    }
    func viewWillAppearFunc() {
        setCustomSearchBar()
        if needToRefreshLocationList == true{
            dataOffset = 1
            getApiData(startoffset:dataOffset)
        }else{
            self.filteredData = listing_loc_data
            tableView.reloadData()
        }
        SETUP_BOTTOM_REFRESH_CONTROL()
    }
    override func viewWillAppear(_ animated: Bool) {
       tableView.reloadData()
    }
    //MARK: HIDE KEYBOARD ON TAP
    func HideKeyboard() {
        let tap :UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(DismissKeyboard))
        view.addGestureRecognizer(tap)
    }
    @objc func DismissKeyboard() {
        view.endEditing(true)
    }
    //MARK: SET SEARCH BAR CUSTOM TEXT COLOR
    func setCustomSearchBar()  {
        // TextField Color Customization
        let textFieldInsideSearchBar = searchBar.value(forKey: "searchField") as? UITextField
        textFieldInsideSearchBar?.textColor = hexStringToUIColor(hex: "#9FCFFF")
        // Placeholder Customization
        let textFieldInsideSearchBarLabel = textFieldInsideSearchBar!.value(forKey: "placeholderLabel") as? UILabel
        textFieldInsideSearchBarLabel?.textColor = hexStringToUIColor(hex: "#9FCFFF")
        // Glass Icon Customization
        let glassIconView = textFieldInsideSearchBar?.leftView as? UIImageView
        glassIconView?.image = glassIconView?.image?.withRenderingMode(.alwaysTemplate)
        glassIconView?.tintColor = hexStringToUIColor(hex: "#9FCFFF")
        if #available(iOS 13.0, *) {
        searchBar.searchTextField.backgroundColor = UIColor.white
        searchBar.searchTextField.textColor = hexStringToUIColor(hex: "#9FCFFF")
            
        }
    }
  
    func getApiData(startoffset:Int) {
        GetUserFavourite()
        needToRefreshLocationList = false
        view.showProgress()
        if isNearBy_Location == false || isShowSearchedLocation == true{
           if searchedLocData.count != 0{
                latitude = Double(searchedLocData["lattitude"] as? String ?? "33.420") ?? (current_Location?.coordinate.latitude)  ?? 33.420
                longitude = Double(searchedLocData["longittude"] as? String ?? "-117.620") ?? (current_Location?.coordinate.longitude) ?? -117.620
            }else{
                if listing_loc_data.count != 0{
                    let loc = listing_loc_data[0]
                    let lati = (loc["lattitude"] as! NSString).doubleValue
                    let longi = (loc["longittude"] as! NSString).doubleValue
                    latitude = lati
                    longitude = longi
                }else{
                    latitude = (current_Location?.coordinate.latitude)  ?? 33.420
                    longitude = (current_Location?.coordinate.longitude) ?? -117.620
                }
            }
        }else{
            // for current location
            if Range > 0{
                if listing_loc_data.count != 0{
                    let loc = listing_loc_data[0]
                    let lati = (loc["lattitude"] as! NSString).doubleValue
                    let longi = (loc["longittude"] as! NSString).doubleValue
                    latitude = lati
                    longitude = longi
                }else{
                    latitude = (current_Location?.coordinate.latitude)  ?? 33.420
                    longitude = (current_Location?.coordinate.longitude) ?? -117.620
                }
            }else{
                latitude = (current_Location?.coordinate.latitude)  ?? 33.420
                longitude = (current_Location?.coordinate.longitude) ?? -117.620
            }
        }
        
        let param = ["userid": "\(USER_ID)","Latitude":"\(latitude)","longitude":"\(longitude)","is_favourite":"\(isFav_Location)","range":"\(Range)","offset":"\(startoffset)"]
        //        "userid=\(USER_ID)&Latitude=\(latitude)&longitude=\(longitude)&is_favourite=\(isFav_Location)&range=\(Range)&offset=\(startoffset)"
        print(param)
        call.callPostApi(apiFor: "Getallregisterlocation", parameters: param) { (response) in
            if response.result.value != nil{
                let allvalue = response.result.value as! [String:AnyObject]
                let status = allvalue["status"] as! String
                if status == "success"{
                    listing_loc_data.removeAll()
                    self.filteredData.removeAll()
                    let data = allvalue["Locationdata"] as! [NSDictionary]
                    if isFav_Location == true{
                        for i in data{
                            let IntLocId = i["locationid"] as? Int
                            let strLocId = i["locationid"] as? String
                            let locationId = strLocId != nil ? strLocId : "\(IntLocId ?? 0)"
                            if userFavArr.contains("\(locationId ?? "0")"){
                                listing_loc_data.append(i)
                            }
                        }
                    }else{
                        for i in data{
                            listing_loc_data.append(i)
                        }
                    }
                    self.filteredData = listing_loc_data
//                    if isSortAlphabetically == true{
//                        let sortedResults = (listing_loc_data as NSArray).sortedArray(using: [NSSortDescriptor(key: "locationname", ascending: true)]) as! [[String:AnyObject]]
//                        self.filteredData = sortedResults as [NSDictionary]
//                               self.tableView.reloadData()
//                           }else{
//                               self.filteredData = listing_loc_data
//                               self.tableView.reloadData()
//                           }
                    self.view.dismissProgress()
                    self.tableView.reloadData()
                    self.spinner.stopAnimating()
                }else{
                    dataOffset = dataOffset - 1
                    self.PresentAlert(message: "All locations are in list or you can see more locations by increasing radius.", title: "SURFER Forecast")
                    self.view.dismissProgress()
                    self.tableView.reloadData()
                    self.spinner.stopAnimating()
                }
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
                self.spinner.stopAnimating()
            }
        }
    }
    //MARK : FOR BOTTOM UIREFRESH
    func SETUP_BOTTOM_REFRESH_CONTROL()  {
        spinner = UIActivityIndicatorView(style: .whiteLarge)
        spinner.color = UIColor.red
        spinner.stopAnimating()
        spinner.hidesWhenStopped = true
        spinner.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.size.width, height: 35)
        tableView.tableFooterView = spinner
    }
//    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
//        let offset = scrollView.contentOffset
//        let bounds = scrollView.bounds
//        let size = scrollView.contentSize
//        let inset = scrollView.contentInset
//        
//        let y = offset.y + bounds.size.height - inset.bottom
//        let h = size.height
//        
//        let reloadDistance = CGFloat(5.0)
//        if y > h + reloadDistance {
//            spinner.startAnimating()
//            dataOffset = dataOffset + 1
//            getApiData(startoffset:dataOffset)
//        }else{
//            // print("c")
//        }
//    }
    @objc func FavouriteBtnTapped(_ sender:UIButton) {
        let indexpath = NSIndexPath(row: sender.tag, section: 0)
        let cell = tableView.cellForRow(at: indexpath as IndexPath) as! ListingLocTVCell
        let locData = listing_loc_data[sender.tag]
        let locID = locData["locationid"] as? Int
        let location = locData["locationname"] as? String
        let region = locData["region"] as? String
        if cell.favouriteBtn.backgroundImage(for: .normal) == UIImage(named: "favourite_unselected"){
            if let userID = UserDefaults.standard.value(forKey: "userID"){
                call.callPostApi(apiFor: "makefavorite", parameters: ["user_id" : userID,"location_id":"\(locID ?? 0)" ,"image_id":"","Isimage":0]) { (response) in
                    if response.result.value != nil{
                        let value = response.result.value as! [String:Any]
                        let status = value["status"] as! String
                        if status == "success"{
                            cell.favouriteBtn.setBackgroundImage(UIImage(named: "favourite_selected"), for: .normal)
                            self.PresentAlert(message: "Location is in Favorites list now.", title: "SURFER Forecast")
                            if let loc = location,let reg = region{
                            self.TrackEvent.ADD_TO_FAVOURITES(CITY_NAME:loc, COUNTRY_NAME:reg )
                            }
//                            listing_loc_data.removeAll()
//                            self.filteredData.removeAll()
                          //  self.getApiData(startoffset:dataOffset)
                            self.GetUserFavourite()
                            NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationsKeys._favouriteAdded.rawValue), object: nil)
                        }else{
                            //UnFavorite
                            self.PresentAlert(message: "Could't make Location in Favorites list for now.", title: "SURFER Forecast")
                        }
                        
                    }else{
                        self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                        self.tableView.dismissProgress()
                    }
                }
            }
        }else{
            if let userID = UserDefaults.standard.value(forKey: "userID"){
                call.callPostApi(apiFor: "UnFavorite", parameters: ["user_id" : userID,"location_id":locID ?? "","image_id":"","Isimage":0]) { (response) in
                    if response.result.value != nil{
                        let value = response.result.value as! [String:Any]
                        let status = value["status"] as! String
                        if status == "success"{
                            cell.favouriteBtn.setBackgroundImage(UIImage(named: "favourite_unselected"), for: .normal)
                            self.PresentAlert(message: "Location is unfavorite now.", title: "SURFER Forecast")
                            if let loc = location,let reg = region{
                                self.TrackEvent.DELETE_FAVOURITES(CITY_NAME:loc, COUNTRY_NAME:reg )
                            }
//                           listing_loc_data.removeAll()
//                            self.filteredData.removeAll()
                           // self.getApiData(startoffset:dataOffset)
                            self.GetUserFavourite()
                        }else{
                            self.PresentAlert(message: "Could't remove Location from Favorites list for now.", title: "SURFER Forecast")
                        }
                        
                    }else{
                        self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                        self.tableView.dismissProgress()
                    }
                }
            }
        }
    }
    // MARK: - Actions
    
    @IBAction func sortAlphabetically(_ sender: Any) {
        if sorting == "ascending"{
        let sortedResults = (filteredData as NSArray).sortedArray(using: [NSSortDescriptor(key: "locationname", ascending: true)]) as! [[String:AnyObject]]
        filteredData = sortedResults as [NSDictionary]
            sortingBtn.setTitle("A-Z ↓↑", for: .normal)
            self.tableView.reloadData()
            sorting = "descending"
        }else if sorting == "descending"{
        let sortedResults = (filteredData as NSArray).sortedArray(using: [NSSortDescriptor(key: "locationname", ascending: false)]) as! [[String:AnyObject]]
            filteredData = sortedResults as [NSDictionary]
            sortingBtn.setTitle("Z-A ↓↑", for: .normal)
            self.tableView.reloadData()
            sorting = "default"
        }else{
            self.filteredData = listing_loc_data
            sortingBtn.setTitle("≈≈≈≈", for: .normal)
            self.tableView.reloadData()
            sorting = "ascending"
        }
    }
    
    @IBAction func filterBtnTapped(_ sender: Any) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "FilterLocationResultVC") as! FilterLocationResultVC
        self.present(vc, animated: true, completion: nil)
    }
    @IBAction func locationToggleImgTapped(_ sender: Any) {
        let transition = CATransition()
        transition.duration = 0.3
        transition.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
        transition.type = CATransitionType.fade
        self.navigationController?.view.layer.add(transition, forKey: nil)
        _ = self.navigationController?.popToRootViewController(animated: false)
    }
}
extension ListingLocationsVC:UITableViewDataSource,UITableViewDelegate{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredData.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ListingLocTVCell", for: indexPath) as! ListingLocTVCell
        let locData = filteredData[indexPath.row]
        cell.surfImage.image = UIImage(named:"surfable_background")
//        cell.surfImage.sd_setImage(with: URL(string:locData["locationimage"] as! String ), placeholderImage: UIImage(named: "1"), options: .continueInBackground, completed: nil)
        cell.favouriteBtn.addTarget(self, action: #selector(FavouriteBtnTapped(_ :)), for: .touchUpInside)
        cell.favouriteBtn.tag = indexPath.row
        
        let locationid = locData["locationid"] as? Int
        if userFavArr.contains("\(locationid ?? 0)"){
            cell.favouriteBtn.setBackgroundImage(UIImage(named: "favourite_selected"), for: .normal)
        }else{
            cell.favouriteBtn.setBackgroundImage(UIImage(named: "favourite_unselected"), for: .normal)
        }
        cell.beachLocation.text = locData["locationname"] as? String
        cell.beachStateLocation.text = locData["region"] as? String
        let i = filteredData[indexPath.row]
        let waveDirection = i["waveDirection"] as? String ?? "0"
        let waveDir = Double(waveDirection)
        let waveD = Get_Direction(Direction_in_Degree: waveDir ?? 0)
        let waveHeight:String = i["waveHeight"] as? String ?? "0"
        let waveHt  = Double(waveHeight) ?? 0
        if UNITS == "Metric"{
            cell.waveDescriptionLbl.text = "\(waveHt.rounded(toPlaces: 1))Mt \(waveD)"
        }else{
            cell.waveDescriptionLbl.text = "\((waveHt * 3.281).rounded(toPlaces: 1))FT \(waveD)"
        }
        let swellval = i["swelldirection"] as? String ?? "0"
        let swelldir = Double(swellval)
        let swlDir = Get_Direction(Direction_in_Degree: swelldir ?? 0)
        let swellHeight = i["swellheight"] as? String ?? "0"
        let swlHt = Double(swellHeight) ?? 0
        if UNITS == "Metric"{
            cell.swellDescriptionLbl.text = "\(swlHt.rounded(toPlaces: 1))Mt \(swlDir)"
        }else{
            cell.swellDescriptionLbl.text = "\((swlHt * 3.281).rounded(toPlaces: 1))FT \(swlDir)"
        }
        let windDirection = i["windDirection"] as? String ?? "0"
        let windDir = Double(windDirection)
        let windD = Get_Direction(Direction_in_Degree: windDir ?? 0)
        let windSpeed = i["windSpeed"] as? String ?? "0"
        let windSp = Double(windSpeed) ?? 0
        if UNITS == "Metric"{
            cell.windDescriptionLbl.text = "\(windSp.rounded(toPlaces: 1))mt/s \(windD)"
        }else{
            cell.windDescriptionLbl.text = "\((windSp * 2.237).rounded(toPlaces: 1))mi/h \(windD)"
        }
        let seaLevel = i["seaLevel"] as? String ?? "0"
        let seaLev = Double(seaLevel) ?? 0
        if seaLev < 0.0{
            if UNITS == "Metric"{
                cell.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Falling"
                cell.tideimg.transform = CGAffineTransform.identity
            }else{
                cell.sealevelMLLW.text = "\((seaLev * 3.281).rounded(toPlaces: 2))FT Falling"
                cell.tideimg.transform = CGAffineTransform.identity
            }
        }else{
            if UNITS == "Metric"{
                cell.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Rising"
                cell.tideimg.transform = CGAffineTransform(rotationAngle: .pi)
            }else{
                cell.sealevelMLLW.text = "\((seaLev * 3.281).rounded(toPlaces: 2))FT Rising"
                cell.tideimg.transform = CGAffineTransform(rotationAngle: .pi)
            }
        }
        return cell
    }
    //MARK: TABLEVIEW DELEGATE
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 250
    }
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        cellHeightsDictionary[indexPath] = cell.frame.size.height
    }
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        let height = cellHeightsDictionary[indexPath] as? NSNumber
        if height != nil {
            return CGFloat(Double(truncating: height ?? 0.0))
        }
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "ForcastDetailByLocationVC") as! ForcastDetailByLocationVC
        vc.loc_data = filteredData[indexPath.row]
        self.navigationController?.pushViewController(vc, animated: true)
    }
}
extension ListingLocationsVC:UISearchBarDelegate{
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        shouldShowSearchResults = false
        searchBar.text = ""
        filteredData = listing_loc_data
        tableView.reloadData()
    }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        if !shouldShowSearchResults {
            shouldShowSearchResults = true
            tableView.reloadData()
        }
        searchBar.resignFirstResponder()
    }
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        shouldShowSearchResults = true
       // isSortAlphabetically = false
       // self.updateSearchResultsForSearchController()
        tableView.reloadData()
    }
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        shouldShowSearchResults = true
        
        if searchText == ""{
            filteredData = listing_loc_data
        }else{
            let searchPredicate = NSPredicate(format: "locationname CONTAINS[C] %@", searchText)
            filteredData = (listing_loc_data as NSArray).filtered(using: searchPredicate) as! [NSDictionary]
        }
        tableView.reloadData()
    }
}
