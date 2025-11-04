//
//  SearchfromHomeVC.swift
//  surfable
//
//  Created by Silstone Group on 26/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit

class SearchfromHomeVC: UIViewController {
    
    @IBOutlet weak var searchBar: UISearchBar!
    var call = HttpClientApi()
    var TrackEvent = Events()
    var searchVia = "Browse"
    var activeFor = ""
    var searchFor = "Alert"
    var shouldShowSearchResults = false
    var LocationID = Int()
    @IBOutlet weak var searchBtn: RoundedButtonWithShadow!
    @IBOutlet weak var countryBtn: RoundedButtonWithShadow!
    @IBOutlet weak var regionBtn: RoundedButtonWithShadow!
    @IBOutlet weak var continentBtn: RoundedButtonWithShadow!
    @IBOutlet weak var countryView: UIView!
    @IBOutlet weak var RegionView: UIView!
    @IBOutlet weak var LocationView: UIView!
    @IBOutlet weak var locationBtn: RoundedButtonWithShadow!
    @IBOutlet weak var subRegionView: UIView!
    @IBOutlet weak var subRegionBtn: RoundedButtonWithShadow!
    @IBOutlet weak var tableViewTop: NSLayoutConstraint!
    @IBOutlet weak var table_view: UITableView!
    @IBOutlet weak var viewforTable: UIView!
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
    var locationData = [NSDictionary]()
    var FullDataOfLocation = [NSDictionary]()
    var allLocations = [NSDictionary]()
    //var SearchedLocation = [NSDictionary]()
    var DataForSearch = [NSDictionary]()
    var filteredData = [NSDictionary]()
    override func viewDidLoad() {
        super.viewDidLoad()
        viewforTable.dropShadowSurfable()
        viewforTable.isHidden = true
        //HandleSwipeGesture()
        
        viewAppear()
    }
    
    func viewAppear() {
        countryView.isHidden = true
        RegionView.isHidden = true
        LocationView.isHidden = true
        subRegionView.isHidden = true
        setCustomSearchBar()
        setupProgressHud(view: view)
        getCountriesAndRegion(searchedText:"")
        if searchFor == "Alert"{
            searchBtn.setTitle("Done", for: .normal)
        }else if searchFor == "Home" {
            searchBtn.setTitle("Search", for: .normal)
        }else{
            searchBtn.setTitle("Add to favorite", for: .normal)
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let verticalIndicator = scrollView.subviews.last as? UIImageView
        verticalIndicator?.backgroundColor = UIColor.blue
    }
    //MARK: SET SEARCH BAR CUSTOM TEXT COLOR
    func setCustomSearchBar() {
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
    //MARK: GET COUNTRIES AND REGION
    func getCountriesAndRegion(searchedText:String) {
        
        view.showProgress()
        
        call.callGetApi(apiFor: "GetAllCountriesAndLocationInside", parameters: "userid=\(USER_ID)&Search=\(searchedText)") { (response) in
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
                    }
                    if self.activeFor == "search"{
                        self.tableViewTop.constant = 10
                        self.viewforTable.isHidden = false
                    }
                    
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
    
    // MARK: - Navigation
    @IBAction func clearBtnAction(_ sender: Any) {
        region.removeAll()
        locations.removeAll()
        continentBtn.setTitle("Continent", for: .normal)
        countryBtn.setTitle("Country", for: .normal)
        regionBtn.setTitle("Region", for: .normal)
        locationBtn.setTitle("Location", for: .normal)
        subRegionBtn.setTitle("Sub Region", for: .normal)
    }
    @IBAction func backBtnAction(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func continentBtnAction(_ sender: Any) {
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        searchBar.resignFirstResponder()
        searchBar.text = ""
        if activeFor == "search"{
            getCountriesAndRegion(searchedText:"")
        }
        activeFor = "continent"
        continentBtn.setTitle("Continent", for: .normal)
        countryBtn.setTitle("Country", for: .normal)
        regionBtn.setTitle("Region", for: .normal)
        locationBtn.setTitle("Location", for: .normal)
        subRegionBtn.setTitle("Sub Region", for: .normal)
        if viewforTable.isHidden == true{
            tableViewTop.constant = 102
            viewforTable.isHidden = false
            table_view.reloadData()
        }else{
            viewforTable.isHidden = true
        }
    }
    @IBAction func coutryBtnAction(_ sender: Any) {
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        searchBar.resignFirstResponder()
        if activeFor == "search"{
            getCountriesAndRegion(searchedText:"")
        }
        activeFor = "country"
        countryBtn.setTitle("Country", for: .normal)
        regionBtn.setTitle("Region", for: .normal)
        locationBtn.setTitle("Location", for: .normal)
        subRegionBtn.setTitle("Sub Region", for: .normal)
        if viewforTable.isHidden == true{
            if continentBtn.title(for: .normal) == "Continent"{
                self.PresentAlert(message: "Please choose a continent first.", title: "SURFER Forecast")
            }else{
                tableViewTop.constant = 160
                viewforTable.isHidden = false
                table_view.reloadData()
            }
        }else{
            viewforTable.isHidden = true
        }
    }
    @IBAction func regionBtnAction(_ sender: Any) {
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        searchBar.resignFirstResponder()
        activeFor = "region"
        regionBtn.setTitle("Region", for: .normal)
        locationBtn.setTitle("Location", for: .normal)
        subRegionBtn.setTitle("Sub Region", for: .normal)
        if viewforTable.isHidden == true{
            if countryBtn.title(for: .normal) == "Country"{
                self.PresentAlert(message: "Please choose a country first.", title: "SURFER Forecast")
            }else{
                tableViewTop.constant = 220
                viewforTable.isHidden = false
                table_view.reloadData()
            }
        }else{
            viewforTable.isHidden = true
        }
    }
    @IBAction func subRegionBtnAction(_ sender: Any) {
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        searchBar.resignFirstResponder()
        activeFor = "subregion"
        locationBtn.setTitle("Location", for: .normal)
        subRegionBtn.setTitle("Sub Region", for: .normal)
        if viewforTable.isHidden == true{
            if regionBtn.title(for: .normal) == "Region"{
                self.PresentAlert(message: "Please choose a Region first.", title: "SURFER Forecast")
            }else{
                tableViewTop.constant = 280
                viewforTable.isHidden = false
                table_view.reloadData()
            }
        }else{
            viewforTable.isHidden = true
        }
    }
    
    @IBAction func locationBtnAction(_ sender: Any) {
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        searchBar.resignFirstResponder()
        activeFor = "location"
        locationBtn.setTitle("Location", for: .normal)
        if viewforTable.isHidden == true{
            if subRegionBtn.title(for: .normal) == "Sub Region"{
                self.PresentAlert(message: "Please choose a Sub Region first.", title: "SURFER Forecast")
            }else{
                if regionBtn.title(for: .normal) == "Region"{
                    self.PresentAlert(message: "Please choose a region first.", title: "SURFER Forecast")
                }else{
                    tableViewTop.constant = 340
                    viewforTable.isHidden = false
                    table_view.reloadData()
                }
            }
        }else{
            viewforTable.isHidden = true
        }
    }
    @IBAction func searchBtnAction(_ sender: Any) {
        // PushTo(FromVC: self, ToStoryboardID: "SearchResultVC")
        if activeFor == "country" || activeFor == "region" || activeFor == "subregion" || activeFor == "location"{
            if selectedcountry == "" || selectedstate == "" || selectedLocation == ""{
                if selectedcountry == "" {
                    PresentAlert(message: "Choose a country.", title: "SURFER Forecast")
                }else{
                    PresentAlert(message: "Choose a region.", title: "SURFER Forecast")
                }
            }else{
                if searchFor == "Alert"{
                    isShowSearchedLocation = false
                    self.dismiss(animated: true, completion: nil)
                }else if searchFor == "Home"{
                    self.TrackEvent.SEARCH_ATTEMPT(is_result_found: true, RESULT_CLICKED: selectedLocationForAlert)
                    needToRefresh = false
                    isShowSearchedLocation = true
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue:NotificationsKeys._updateView.rawValue), object: nil)
                    self.dismiss(animated: true, completion: nil)
                    Range = 0
                }else{
                    self.dismiss(animated: true, completion: nil)
                    makingFav()
                }
            }
        }else{
            if searchBar.text == ""{
                self.PresentAlert(message: "Please search location or you can browse locations.", title: "SURFER Forecast")
            }else{
                if searchFor == "Alert"{
                    isShowSearchedLocation = false
                    self.dismiss(animated: true, completion: nil)
                }else if searchFor == "Home"{
                    self.TrackEvent.SEARCH_ATTEMPT(is_result_found: true, RESULT_CLICKED: selectedLocationForAlert)
                    needToRefresh = false
                    isShowSearchedLocation = true
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue:NotificationsKeys._updateView.rawValue), object: nil)
                    self.dismiss(animated: true, completion: nil)
                    Range = 0
                }else{
                    self.dismiss(animated: true, completion: nil)
                    makingFav()
                }
            }
        }
    }
    func makingFav() {
        call.Make_FavouritApi(USERID:"\(USER_ID)", Location_ID: locationIDforAlert) { (response) in
            if response.result.value != nil{
                let value = response.result.value as! [String:Any]
                let status = value["status"] as! String
                if status == "success"{
                    self.PresentAlert(message: "Location is in Favorites list now.", title: "SURFER Forecast")
                    self.TrackEvent.ADD_TO_FAVOURITES(CITY_NAME:selectedLocationForAlert, COUNTRY_NAME:self.selectedstate )
                    self.GetUserFavourite()
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationsKeys._favouriteAdded.rawValue), object: nil)
                }else{
                    //UnFavorite
                    self.PresentAlert(message: "Could't make Location in Favorites list for now.", title: "SURFER Forecast")
                }
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }
}
extension SearchfromHomeVC:UITableViewDelegate,UITableViewDataSource{
    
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
        }else if activeFor == "region"{
            return region.count
        }else{
            //return filteredData.count
            return allLocations.count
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
        }else{
            // let Data = filteredData[indexPath.row]
            let Data = allLocations[indexPath.row]
            cell.country_region_lbl.text = Data["name"] as? String
        }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cell = self.table_view.cellForRow(at: indexPath) as! CountryRegionSearchTVCell
        cell.backgroundColor = hexStringToUIColor(hex: "#374785")
        cell.country_region_lbl.textColor = UIColor.white
        if activeFor == "continent"{
            ViewAnimation(view: countryView)
            self.searchBar.text = ""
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
            ViewAnimation(view: RegionView)
            self.searchBar.text = ""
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
            ViewAnimation(view:subRegionView)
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
            ViewAnimation(view:LocationView)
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
        }else{
            activeFor = "search"
            //            region.removeAll()
            //            locations.removeAll()
            //            countryBtn.setTitle("Country", for: .normal)
            //            regionBtn.setTitle("Region", for: .normal)
            //            locationBtn.setTitle("Location", for: .normal)
            //            let loc = filteredData[indexPath.row]["locationname"] as! String
            //            searchBar.text = loc
            //            var myStringArr = loc.components(separatedBy: ",")
            //            let name = myStringArr[0]
            //            let searchPredicate = NSPredicate(format: "name contains[c] %@", name)
            //            let array = SearchedLocation.filter{searchPredicate.evaluate(with: $0)}
            //            searchedLocData = array[0]
            //            locationIDforAlert = array[0]["locationid"] as! String
            //            selectedLocationForAlert = name
            let Data = allLocations[indexPath.row]
            let locName = Data["name"] as? String
            let locId = Data["locationid"] as? Int
            searchedLocData = Data
            searchBar.text = locName
            locationIDforAlert = "\(locId ?? 0)"
            selectedLocationForAlert = locName ?? "could't get location"
            self.searchBar.resignFirstResponder()
        }
        viewforTable.isHidden = true
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 40
    }
}
extension SearchfromHomeVC:UISearchBarDelegate{
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        shouldShowSearchResults = false
        searchBar.text = ""
        filteredData = DataForSearch
        table_view.reloadData()
        viewforTable.isHidden = true
        self.view.endEditing(true)
    }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        if !shouldShowSearchResults {
            shouldShowSearchResults = true
            table_view.reloadData()
        }
        viewforTable.isHidden = true
        searchBar.resignFirstResponder()
    }
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        shouldShowSearchResults = true
        // self.updateSearchResultsForSearchController()
        table_view.reloadData()
    }
    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 200, right: 0)
        activeFor = "search"
        continentBtn.setTitle("Continent", for: .normal)
        viewforTable.isHidden = true
        countryView.isHidden = true
        RegionView.isHidden = true
        LocationView.isHidden = true
        subRegionView.isHidden = true
    }
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        
        shouldShowSearchResults = true
        activeFor = "search"
        if searchText == ""{
            viewforTable.isHidden = true
        }else{
            //            tableViewTop.constant = 10
            //            viewforTable.isHidden = false
            getCountriesAndRegion(searchedText: searchText)
        }
        
        //        if searchText == ""{
        //            filteredData = DataForSearch
        //        }else{
        //            let searchPredicate = NSPredicate(format: "locationname CONTAINS[C] %@", searchText)
        //            filteredData = (DataForSearch as NSArray).filtered(using: searchPredicate) as! [NSDictionary]
        //        }
        //        table_view.reloadData()
    }
    //Animation For View appearance
    func ViewAnimation(view:UIView) {
        UIView.animate(withDuration: 0.3, delay: 0, options: .transitionFlipFromRight, animations: {
            view.isHidden = false
            self.view.layoutIfNeeded()
        }, completion: nil)
    }
}

