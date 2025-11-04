//
//  FilterLocationResultVC.swift
//  surfable
//
//  Created by Silstone Group on 26/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit

class FilterLocationResultVC: UIViewController {
    
    let emptyDic = NSDictionary()
    var call = HttpClientApi()
    var activeFor = ""
    var selectedContinent = ""
    var selectedcountry = ""
    var selectedstate = ""
    var selectedLocation = ""
    var selectrdSubRegion = ""
    var continents = [String]()
    var countries = [String]()
    var region = [String]()
    var subregion = [String]()
    var locations = [String]()
    var FullDataOfLocation = [NSDictionary]()
    var allLocations = [NSDictionary]()
    var locationData = [NSDictionary]()
    var filteredData = [NSDictionary]()
    @IBOutlet weak var viewForSlider: UIView!
    @IBOutlet weak var rangeLbl: UILabel!
    @IBOutlet weak var showfavouriteSwitch: UISwitch!
    @IBOutlet weak var showNearbySwitch: UISwitch!
    var isRegionActive = false
    @IBOutlet weak var continentBtn: RoundedButtonWithShadow!
    @IBOutlet weak var countryBtn: RoundedButtonWithShadow!
    @IBOutlet weak var regionBtn: RoundedButtonWithShadow!
    @IBOutlet weak var locationBtn: RoundedButtonWithShadow!
    @IBOutlet weak var subRegionBtn: RoundedButtonWithShadow!
    @IBOutlet weak var continentView: UIView!
    @IBOutlet weak var countryView: UIView!
    @IBOutlet weak var RegionView: UIView!
    @IBOutlet weak var LocationView: UIView!
    @IBOutlet weak var subRegionView: UIView!
    @IBOutlet weak var tableViewTop: NSLayoutConstraint!
    @IBOutlet weak var table_view: UITableView!
    @IBOutlet weak var viewforTable: UIView!
    @IBOutlet weak var slider: UISlider!
    //var sliderLabel: UILabel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupProgressHud(view: view)
        viewforTable.dropShadowSurfable()
        viewforTable.isHidden = true
        HandleSwipeGesture()
        viewAppear()
    }
    override func viewWillAppear(_ animated: Bool) {
       let panGesture = UIPanGestureRecognizer()
       panGesture.cancelsTouchesInView = false
       slider.addGestureRecognizer(panGesture)
        SetupSwitches()
    }
    
    func viewAppear() {
        continentView.isHidden = true
           countryView.isHidden = true
           RegionView.isHidden = true
           LocationView.isHidden = true
           subRegionView.isHidden = true
        
       }
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let verticalIndicator = scrollView.subviews.last as? UIImageView
        verticalIndicator?.backgroundColor = UIColor.blue
    }
    //MARK: SWIPE HANDLING
    func HandleSwipeGesture() {
        let swipeUp = UISwipeGestureRecognizer(target: self, action: #selector(respondToSwipeGesture(gesture:)))
        swipeUp.direction = UISwipeGestureRecognizer.Direction.up
        self.view.addGestureRecognizer(swipeUp)
        
        let swipeDown = UISwipeGestureRecognizer(target: self, action: #selector(respondToSwipeGesture(gesture:)))
        swipeDown.direction = UISwipeGestureRecognizer.Direction.down
        self.view.addGestureRecognizer(swipeDown)
    }
    
    @objc func respondToSwipeGesture(gesture: UIGestureRecognizer) {
        if let swipeGesture = gesture as? UISwipeGestureRecognizer {
            switch swipeGesture.direction {
            case UISwipeGestureRecognizer.Direction.up:
                UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut, animations: {
                    
                    self.view.layoutIfNeeded()
                }, completion: nil)
                
            case UISwipeGestureRecognizer.Direction.down:
                UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut, animations: {
                    self.dismiss(animated: true, completion: nil)
                    self.view.layoutIfNeeded()
                }, completion: nil)
                
            default:
                break
            }
        }
    }
    //MARK:SetupSwitches
    func SetupSwitches() {
        rangeLbl?.text = "Sort by distance -\(Range) Km"
        slider.value = Float(Range)
        showfavouriteSwitch.isOn = isFav_Location
        showNearbySwitch.isOn = isNearBy_Location
        if showNearbySwitch.isOn == true{
            UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut, animations:{
                self.continentView.isHidden = true
                self.view.layoutIfNeeded()
            }, completion: nil)
        }else{
            UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut, animations: {
                self.continentView.isHidden = false
                self.view.layoutIfNeeded()
            }, completion: nil)
        }
    }
    //MARK: GET COUNTRIES AND REGION
    func getCountriesAndRegion() {
        self.view.showProgress()
        call.callGetApi(apiFor: "GetAllCountriesAndLocationInside", parameters: "userid=\(USER_ID)&Search=") { (response) in
            self.continents.removeAll()
            self.countries.removeAll()
            self.region.removeAll()
            self.FullDataOfLocation.removeAll()
            self.allLocations.removeAll()
            if response.result.value != nil{
                let value = response.result.value as! [String:Any]
                let status = value["status"] as! String
                if status == "success"{
                    let data = value["Data"] as! [NSDictionary]
                    for c in data{
                        let continents = c["name"] as! String
                        self.continents.append(continents)
                        self.FullDataOfLocation.append(c)
                        self.allLocations.append(c)
                        //                    let states = c["Statedata"] as! [NSDictionary]
                        //                    for s in states{
                        //                        let stateName = s["name"] as! String
                        //                        let locations = s["LocationData"] as! [NSDictionary]
                        //                        for l in locations{
                        //                            let locationname = l["name"] as! String
                        //                            let loc = "\(locationname), \(stateName), \(countries)"
                        //                            let locDet = ["locationname":loc,"name":locationname] as NSDictionary
                        //                            self.DataForSearch.append(locDet)
                        //                            self.SearchedLocation.append(l)
                        //                        }
                        //                    }
                    }
                    //self.filteredData = self.DataForSearch
                    //                    if searchedText == ""{
                    //                        let index = self.countries.firstIndex(of: "United States")
                    //                        let element = self.countries.remove(at: index!)
                    //                        self.countries.insert(element,at: 0)
                    //                    }
                    self.table_view.reloadData()
                    self.view.dismissProgress()
                }else{
                    self.table_view.reloadData()
                    self.view.dismissProgress()
                }
            }else{
                self.table_view.reloadData()
                self.PresentAlert(message:"Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }
    //MARK : ACTIONS
    @IBAction func sliderValueChange(_ sender: UISlider) {
        
        // Updating label text
        rangeLbl?.text = "Radius range of nearby locations is \(Int(slider.value)) Km"
        Range = Int(slider.value)
        // Updating Thumb text
//        if let handleView = slider.subviews.last as? UIImageView {
//            var label = handleView.viewWithTag(1000) as? UILabel
//            if label == nil {
//                label = UILabel(frame: handleView.bounds)
//                label?.tag = 1000
//                label?.backgroundColor = UIColor.clear
//                label?.font = UIFont(name:"SFProDisplay-Regular", size: 17)
//                label?.textColor = hexStringToUIColor(hex: "#374785")
//                label?.textAlignment = .center
//                label?.center = setUISliderThumbValueWithLabel(slider: sender)
//                handleView.addSubview(label!)
//            }
//            label?.text = "\(Int(slider.value))"
//        }
    }
    func setUISliderThumbValueWithLabel(slider: UISlider) -> CGPoint {
        let slidertTrack : CGRect = slider.trackRect(forBounds: slider.bounds)
        let sliderFrm : CGRect = slider.thumbRect(forBounds: slider.bounds, trackRect: slidertTrack, value: slider.value)
        return CGPoint(x: sliderFrm.origin.x , y:  -15)//+ slider.frame.origin.x , y:  -15)
    }
    
      @IBAction func continentBtnAction(_ sender: Any) {
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        activeFor = "continent"
        continentBtn.setTitle("Continent", for: .normal)
        countryBtn.setTitle("Country", for: .normal)
        regionBtn.setTitle("Region", for: .normal)
        locationBtn.setTitle("Location", for: .normal)
        subRegionBtn.setTitle("Sub Region", for: .normal)
        if viewforTable.isHidden == true{
            tableViewTop.constant = 70
            viewforTable.isHidden = false
            table_view.reloadData()
        }else{
            viewforTable.isHidden = true
        }
    }
    @IBAction func countryBtnAction(_ sender: Any) {
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        activeFor = "country"
        countryBtn.setTitle("Country", for: .normal)
        regionBtn.setTitle("Region", for: .normal)
        locationBtn.setTitle("Location", for: .normal)
        subRegionBtn.setTitle("Sub Region", for: .normal)
        if viewforTable.isHidden == true{
            if continentBtn.title(for: .normal) == "Continent"{
                self.PresentAlert(message: "Please choose a continent first.", title: "SURFER Forecast")
            }else{
                tableViewTop.constant = 130
                viewforTable.isHidden = false
                table_view.reloadData()
            }
        }else{
            viewforTable.isHidden = true
        }
    }
    @IBAction func regionBtnAction(_ sender: Any) {
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        activeFor = "region"
        regionBtn.setTitle("Region", for: .normal)
        locationBtn.setTitle("Location", for: .normal)
        subRegionBtn.setTitle("Sub Region", for: .normal)
        if viewforTable.isHidden == true{
            if countryBtn.title(for: .normal) == "Country"{
                self.PresentAlert(message: "Please choose a country first.", title: "SURFER Forecast")
            }else{
                tableViewTop.constant = 190
                viewforTable.isHidden = false
                table_view.reloadData()
            }
        }else{
            viewforTable.isHidden = true
        }
    }
    @IBAction func subRegionBtnAction(_ sender: Any) {
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        activeFor = "subregion"
        locationBtn.setTitle("Location", for: .normal)
        subRegionBtn.setTitle("Sub Region", for: .normal)
        if viewforTable.isHidden == true{
            if regionBtn.title(for: .normal) == "Region"{
                self.PresentAlert(message: "Please choose a Region first.", title: "SURFER Forecast")
            }else{
                tableViewTop.constant = 190//250
                viewforTable.isHidden = false
                table_view.reloadData()
            }
        }else{
            viewforTable.isHidden = true
        }
    }
    
    @IBAction func locationBtnAction(_ sender: Any) {
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        activeFor = "location"
        locationBtn.setTitle("Location", for: .normal)
        if viewforTable.isHidden == true{
            if subRegionBtn.title(for: .normal) == "Sub Region"{
                self.PresentAlert(message: "Please choose a Sub Region first.", title: "SURFER Forecast")
            }else{
                if regionBtn.title(for: .normal) == "Region"{
                    self.PresentAlert(message: "Please choose a region first.", title: "SURFER Forecast")
                }else{
                    tableViewTop.constant = 190//310
                    viewforTable.isHidden = false
                    table_view.reloadData()
                }
            }
        }else{
            viewforTable.isHidden = true
        }
    }
    
    // MARK: - Navigation
    @IBAction func doneBtnAction(_ sender: Any) {
        if isNearBy_Location == true{
            searchedLocData = emptyDic
            NotificationCenter.default.post(name: NSNotification.Name(rawValue:NotificationsKeys._refreshListLocation.rawValue), object: nil)
            self.dismiss(animated: true, completion: nil)
        }else{
            if searchedLocData["lattitude"] != nil{
                NotificationCenter.default.post(name: NSNotification.Name(rawValue:NotificationsKeys._refreshListLocation.rawValue), object: nil)
                self.dismiss(animated: true, completion: nil)
            }else{
                self.PresentAlert(message: "Please choose location.", title: "SURFER Forecast")
            }
        }
        needToRefreshLocationList = true
        dataOffset = 1
        
    }
    @IBAction func backBtnAction(_ sender: Any) {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue:NotificationsKeys._refreshListLocation.rawValue), object: nil)
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func showfavouritesBtnAction(_ sender: Any) {
            isFav_Location = showfavouriteSwitch.isOn
    }
    @IBAction func showNearbyBtnAction(_ sender: Any) {
        if showNearbySwitch.isOn == true{
            isShowSearchedLocation = false
            isNearBy_Location = true
            UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut, animations: {
                self.continentView.isHidden = true
                self.viewforTable.isHidden = true
                self.view.layoutIfNeeded()
            }, completion: nil)
            
        }else{
            if continents.count == 0{
                getCountriesAndRegion()
            }
            isNearBy_Location = false
            UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut, animations: {
                self.continentView.isHidden = false
                self.view.layoutIfNeeded()
            }, completion: nil)
        }
    }
}
extension FilterLocationResultVC:UITableViewDelegate,UITableViewDataSource{
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if activeFor == "subregion" {
            if subregion.count == 0{
                self.PresentAlert(message: "This country may have not shortlisted subregions.you are advised to search directly by location name in search field.", title: "SURFER Forecast")
            }
            return subregion.count
        }else if activeFor == "country"{
            return countries.count
        }else if activeFor == "location"{
            return locations.count
        }else if activeFor == "continent"{
            return continents.count
        }else{
            return region.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CountryRegionSearchTVCell", for: indexPath) as! CountryRegionSearchTVCell
        cell.backgroundColor = UIColor.white
        cell.country_region_lbl.textColor = hexStringToUIColor(hex: "#374785")
        if activeFor == "subregion" {
            let subreg = subregion.count != 0 ? subregion[indexPath.row] : ""
            cell.country_region_lbl.text = subreg
        }else if activeFor == "region"{
            cell.country_region_lbl.text = region[indexPath.row]
        }else if activeFor == "continent"{
            cell.country_region_lbl.text = continents[indexPath.row]
        }else if activeFor == "country"{
            cell.country_region_lbl.text = countries[indexPath.row]
        }else if activeFor == "location"{
            cell.country_region_lbl.text = locations[indexPath.row]
        }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cell = self.table_view.cellForRow(at: indexPath) as! CountryRegionSearchTVCell
        cell.backgroundColor = hexStringToUIColor(hex: "#374785")
        cell.country_region_lbl.textColor = UIColor.white
        if activeFor == "continent"{
            countryView.isHidden = false
            self.countries.removeAll()
            selectedContinent = continents[indexPath.row]
            let resultPredicate = NSPredicate(format: "name contains[c] %@", selectedContinent)
            let arrFilter = FullDataOfLocation.filter{resultPredicate.evaluate(with: $0)}
            let country = arrFilter[0]["Countrydata"] as! [NSDictionary]
            for n in country{
                let statename = n["name"] as! String
                self.countries.append(statename)
            }
            table_view.reloadData()
            continentBtn.setTitle(continents[indexPath.row], for: .normal)
        }else if activeFor == "country"{
            RegionView.isHidden = false
            self.region.removeAll()
            selectedcountry = countries[indexPath.row]
            let resultPredicate = NSPredicate(format: "name contains[c] %@", selectedContinent)
            let arrFilter = FullDataOfLocation.filter{resultPredicate.evaluate(with: $0)}
            let Country = arrFilter[0]["Countrydata"] as! [NSDictionary]
            
            let nextResultPredicate = NSPredicate(format: "name contains[c] %@", selectedcountry)
            let nextArrFilter = Country.filter{nextResultPredicate.evaluate(with: $0)}
            let state = nextArrFilter[0]["Statedata"] as! [NSDictionary]
            for n in state{
                let statename = n["name"] as! String
                self.region.append(statename)
            }
            table_view.reloadData()
            countryBtn.setTitle(countries[indexPath.row], for: .normal)
        } else if activeFor == "region" {
            subRegionView.isHidden = false
            self.subregion.removeAll()
            selectedstate = region[indexPath.row]
            regionBtn.setTitle(region[indexPath.row], for: .normal)
            let resultPredicate1 = NSPredicate(format: "name contains[c] %@", selectedContinent)
            let arrFilter1 = FullDataOfLocation.filter{resultPredicate1.evaluate(with: $0)}
            let Country = arrFilter1[0]["Countrydata"] as! [NSDictionary]
            let resultPredicate = NSPredicate(format: "name contains[c] %@", selectedcountry)
            let arrFilter = Country.filter{resultPredicate.evaluate(with: $0)}
            let stateData = arrFilter[0]["Statedata"] as! [NSDictionary]
            let nextresultPredicate = NSPredicate(format: "name contains[c] %@", selectedstate)
            let nextarrFilter = stateData.filter{nextresultPredicate.evaluate(with: $0)}
            let SubRegions = nextarrFilter[0]["SubRegionData"] as! [NSDictionary]
            for i in SubRegions{
                let SubRegionsName = i["name"] as! String
                self.subregion.append(SubRegionsName)
            }
            table_view.reloadData()
        }else if activeFor == "subregion"{
            LocationView.isHidden = false
            self.locations.removeAll()
            self.locationData.removeAll()
            selectrdSubRegion = subregion[indexPath.row]
            subRegionBtn.setTitle(subregion[indexPath.row], for: .normal)
            let resultPredicate1 = NSPredicate(format: "name contains[c] %@", selectedContinent)
            let arrFilter1 = FullDataOfLocation.filter{resultPredicate1.evaluate(with: $0)}
            let Country = arrFilter1[0]["Countrydata"] as! [NSDictionary]
            let resultPredicate = NSPredicate(format: "name contains[c] %@", selectedcountry)
            let arrFilter = Country.filter{resultPredicate.evaluate(with: $0)}
            let stateData = arrFilter[0]["Statedata"] as! [NSDictionary]
            let nextresultPredicate = NSPredicate(format: "name contains[c] %@", selectedstate)
            let nextarrFilter = stateData.filter{nextresultPredicate.evaluate(with: $0)}
            let SubRegion = nextarrFilter[0]["SubRegionData"] as! [NSDictionary]
            let SubRegionPredicate = NSPredicate(format: "name contains[c] %@", selectrdSubRegion)
            let SubRegionPredicatearrFilter = SubRegion.filter{SubRegionPredicate.evaluate(with: $0)}
            let location = SubRegionPredicatearrFilter[0]["LocationData"] as! [NSDictionary]
            for i in location{
                let LocationName = i["name"] as! String
                self.locations.append(LocationName)
                self.locationData.append(i)
            }
            table_view.reloadData()
        } else if activeFor == "location"{
            let location = locationData[indexPath.row]
            searchedLocData = location
            locationIDforAlert = location["locationid"] as? String ?? "0"
            selectedLocation = locations[indexPath.row]
            selectedLocationForAlert = selectedLocation
            locationBtn.setTitle(locations[indexPath.row], for: .normal)
            isShowSearchedLocation = true
        }
        viewforTable.isHidden = true
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 40
    }
}
