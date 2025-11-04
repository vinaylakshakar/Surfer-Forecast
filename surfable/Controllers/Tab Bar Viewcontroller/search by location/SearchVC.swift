//
//  SearchVC.swift
//  surfable
//
//  Created by Silstone Group on 25/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import SDWebImage

var BackFromDetail = false
class SearchVC: UIViewController,UITabBarDelegate {
    
    @IBOutlet weak var searchBar: UISearchBar!
    var shouldShowSearchResults = false
    @IBOutlet weak var backBtnViewWidth: NSLayoutConstraint!
    var call = HttpClientApi()
    var remaindercell = 0
    var numberOfCell = 0
    var indexpathForThickBar = 0
    var verticalCVData = [NSDictionary]()
    var horizontalCVData = [NSDictionary]()
    var stateData = [NSDictionary]()
    var locationData = [NSDictionary]()
    var allLocationsData = [NSDictionary]()
    var filteredData = [NSDictionary]()
    var countries = [String]()
    var dataFor = "country"
    var selectedcountry = ""
    var indexForCountry = 0
    @IBOutlet weak var vertical_collection_view: UICollectionView!
    @IBOutlet weak var horizon_collection_view: UICollectionView!
    @IBOutlet var gridLayout: GridLayout!
    var arrInstaBigCells = [Int]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // navigationController?.addCustomTransitioning()
        self.navigationController?.navigationBar.isHidden = true
        setupProgressHud(view: vertical_collection_view)
        setupProgressHud(view: horizon_collection_view)
        getCountriesAndRegionData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        //MARK:GETTING REMAINDER CELL FOR COLLECTIONVIEW
        setCustomSearchBar()
        if dataFor == "country"{
            self.backBtnViewWidth.constant = 0
        }else if dataFor == "state"{
            self.backBtnViewWidth.constant = 35
        }
        vertical_collection_view.contentInset = UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
        horizon_collection_view.contentInset = UIEdgeInsets(top: 5, left: 0, bottom: 5, right: 0)
//        if BackFromDetail == false{
//            getCountriesAndRegion()
//        }
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        self.tabBarItem.imageInsets.bottom = -5
        self.tabBarItem.imageInsets.top = 5
        self.tabBarItem.image = UIImage(named: "tabbar_search_unselected")?.withRenderingMode(.alwaysOriginal)
        self.tabBarItem.selectedImage = UIImage(named: "tabbar_search_selected")?.withRenderingMode(.alwaysOriginal)
        
    }
    func prepareIGlayout()  {
              arrInstaBigCells.append(1)
              var tempStorage = false
              for _ in 1...21 {
                  if(tempStorage){
                      arrInstaBigCells.append(arrInstaBigCells.last! + 7)
                  } else {
                      arrInstaBigCells.append(arrInstaBigCells.last! + 5)
                  }
                  tempStorage = !tempStorage
              }

              gridLayout.delegate = self
              gridLayout.itemSpacing = 3
              gridLayout.fixedDivisionCount = 3
    }
    func HandleSwipeGesture() {
        let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(respondToSwipeGesture(gesture:)))
        swipeRight.direction = UISwipeGestureRecognizer.Direction.right
        self.view.addGestureRecognizer(swipeRight)
        
        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(respondToSwipeGesture(gesture:)))
        swipeLeft.direction = UISwipeGestureRecognizer.Direction.left
        self.view.addGestureRecognizer(swipeLeft)
    }
    
    @objc func respondToSwipeGesture(gesture: UIGestureRecognizer) {
        if let swipeGesture = gesture as? UISwipeGestureRecognizer {
            switch swipeGesture.direction {
            case UISwipeGestureRecognizer.Direction.right:
                if indexpathForThickBar > 0{
                    indexpathForThickBar = indexpathForThickBar - 1
                    SetCountryData(index:indexpathForThickBar)
                }else{
                    SetCountryData(index:indexpathForThickBar)
                }
            case UISwipeGestureRecognizer.Direction.left:
                if indexpathForThickBar < verticalCVData.count - 1{
                    indexpathForThickBar = indexpathForThickBar + 1
                    SetCountryData(index:indexpathForThickBar)
                }else{
                    SetCountryData(index:indexpathForThickBar)
                }
            default:
                break
            }
        }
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
    }
    
    
    @IBAction func BackBtnAction(_ sender: Any) {
        
        if dataFor == "country"{
            
        }else if dataFor == "state"{
            dataFor = "country"
            UIView.animate(withDuration: 0.3) {
                self.backBtnViewWidth.constant = 0
                self.view.layoutIfNeeded()
            }
            SetCountryData(index:indexForCountry)
        }
    }
    //MARK: GET COUNTRIES AND REGION
    func getCountriesAndRegionData() {
        BackFromDetail = false
        self.vertical_collection_view.showProgress()
        self.horizon_collection_view.showProgress()
        dataFor = "country"
        indexpathForThickBar = 0
        call.callGetApi(apiFor: "GetAllCountriesAndLocationInside", parameters: "userid=\(USER_ID)&Search=") { (response) in
            if response.result.value != nil{
                self.verticalCVData.removeAll()
                self.horizontalCVData.removeAll()
                self.stateData.removeAll()
                self.locationData.removeAll()
                self.countries.removeAll()
                self.filteredData.removeAll()
                self.allLocationsData.removeAll()
                let value = response.result.value as! [String:Any]
                let data = value["Data"] as! [NSDictionary]
                
                for c in data{
                    let Countrydata = c["Countrydata"] as! [NSDictionary]
                    for i in Countrydata{
                        let countries = i["name"] as! String
                        self.countries.append(countries)
                        self.allLocationsData.append(i)
                    }
                    
                }
                
                self.HandleSwipeGesture()
                self.verticalCVData = self.allLocationsData
                self.selectedcountry = self.allLocationsData.first?["name"] as! String
                self.horizontalCVData = self.allLocationsData.first?["Statedata"] as! [NSDictionary]
                self.filteredData = self.allLocationsData.first?["Statedata"] as! [NSDictionary]
                self.stateData = self.allLocationsData.first?["Statedata"] as! [NSDictionary]
                //MARK:GETTING REMAINDER CELL FOR COLLECTIONVIEW
                self.remaindercell = self.horizontalCVData.count % 6
                self.horizon_collection_view.reloadData()
                self.vertical_collection_view.reloadData()
                self.vertical_collection_view.dismissProgress()
                self.horizon_collection_view.dismissProgress()
                let index = NSIndexPath(row: 0, section: 0)
                self.vertical_collection_view.scrollToItem(at: index as IndexPath, at: .left, animated: true)
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.vertical_collection_view.dismissProgress()
                self.horizon_collection_view.dismissProgress()
            }
        }
    }
    // SETUP VERTICAL COLLECTIONVIEW DATA
    func SetCountryData(index:Int) {
        if dataFor == "country"{
            self.stateData.removeAll()
            selectedcountry = countries[index]
            let resultPredicate = NSPredicate(format: "name contains[c] %@", selectedcountry)
            let arrFilter = allLocationsData.filter{resultPredicate.evaluate(with: $0)}
            let state = arrFilter[0]["Statedata"] as! [NSDictionary]
            for n in state{
                self.stateData.append(n)
            }
            indexForCountry = index
            indexpathForThickBar = index
            self.verticalCVData = self.allLocationsData
            self.horizontalCVData = self.stateData
            self.filteredData = self.stateData
            self.remaindercell = self.stateData.count % 6
            self.horizon_collection_view.reloadData()
            self.vertical_collection_view.reloadData()
            let index = NSIndexPath(row: index, section: 0)
            vertical_collection_view.scrollToItem(at: index as IndexPath, at: .left, animated: true)
        }else if dataFor == "state"{
            self.locationData.removeAll()
            let tappedstate = self.stateData[index]
            let locationdata = tappedstate["LocationData"] as! [NSDictionary]
            self.horizontalCVData = locationdata
            self.filteredData = locationdata
            self.locationData = locationdata
            self.remaindercell = self.horizontalCVData.count % 6
            indexpathForThickBar = index
            self.horizon_collection_view.reloadData()
            self.vertical_collection_view.reloadData()
            let index = NSIndexPath(row: index, section: 0)
            vertical_collection_view.scrollToItem(at: index as IndexPath, at: .left, animated: true)
        }else{
            
        }
    }
    
    //MARK: HANDLE IMAGES TAP
    @objc func handleTapImg(_ recognizer: UITapGestureRecognizer?) {
        let imgView = recognizer?.view as! UIImageView
        let idToMove = imgView.tag
        UIView.animate(withDuration:0.3) {
            self.backBtnViewWidth.constant = 35
            self.view.layoutIfNeeded()
        }
        if dataFor == "country"{
            indexpathForThickBar = idToMove
            let location = self.stateData[idToMove]["LocationData"] as! [NSDictionary]
            self.verticalCVData = self.stateData
            self.horizontalCVData = location
            self.filteredData = location
            self.locationData = location
            self.remaindercell = self.horizontalCVData.count % 6
            self.horizon_collection_view.reloadData()
            self.vertical_collection_view.reloadData()
            dataFor = "state"
            let index = NSIndexPath(row: idToMove, section: 0)
            vertical_collection_view.scrollToItem(at: index as IndexPath, at: .left, animated: true)
        }else{
            let data = locationData[idToMove]
            BackFromDetail = true
            let vc = storyboard?.instantiateViewController(withIdentifier: "ForcastDetailByLocationVC") as! ForcastDetailByLocationVC
            vc.loc_data = data
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}
extension SearchVC:UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout,GridLayoutDelegate{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == vertical_collection_view{
            return verticalCVData.count
        }else{
            numberOfCell = horizontalCVData.count / 6
            let cellnum = horizontalCVData.count % 6 != 0 ? 1 : 0
            
            return numberOfCell + cellnum
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == vertical_collection_view{
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SearchCVCell", for: indexPath) as! SearchCVCell
            let Data = verticalCVData[indexPath.row]
            if dataFor == "country"{
                let url = Data["image"] as? String ?? "1"
                let Imgurl = URL(string: url )
                cell.BackGroundImg.sd_setImage(with: Imgurl, placeholderImage: UIImage(named: "1"), options: .continueInBackground, completed: nil)
                let name = Data["name"] as? String ?? "err"
                cell.nameLbl.text = name
                
            }else if dataFor == "state"{
                let url = Data["image"] as? String ?? "1"
                let Imgurl = URL(string: url )
                cell.BackGroundImg.sd_setImage(with: Imgurl, placeholderImage: UIImage(named: "1"), options: .continueInBackground, completed: nil)
                let name = Data["name"] as? String ?? "err"
                cell.nameLbl.text = name
            }else{
                let url = Data["image"] as? String ?? "1"
                let Imgurl = URL(string: url )
                cell.BackGroundImg.sd_setImage(with: Imgurl, placeholderImage: UIImage(named: "1"), options: .continueInBackground, completed: nil)
                let name = Data["name"] as? String ?? "err"
                cell.nameLbl.text = name
            }
            if indexPath.row == indexpathForThickBar{
                cell.ThickBarLine.isHidden = false
            }else{
                cell.ThickBarLine.isHidden = true
            }
            cell.CornerRadius(8)
            return cell
        }else{
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeCVCell", for: indexPath) as! HomeCVCell
                   return cell
        }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView == vertical_collection_view{
            let height = vertical_collection_view.frame.height
            let width = vertical_collection_view.frame.width/3.7
            return CGSize(width: width, height: height)
        }else{
            return CGSize(width: 0, height: 0)
        }
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        if collectionView == vertical_collection_view{
            return 5
        }else{
            return 1
        }
    }
    // MARK: - GridDelegate
    
    func scaleForItem(inCollectionView collectionView: UICollectionView, withLayout layout: UICollectionViewLayout, atIndexPath indexPath: IndexPath) -> UInt {
        if(arrInstaBigCells.contains(indexPath.row) || (indexPath.row == 1)){
            return 2
        } else {
            return 1
        }
    }
    
    func itemFlexibleDimension(inCollectionView collectionView: UICollectionView, withLayout layout: UICollectionViewLayout, fixedDimension: CGFloat) -> CGFloat {
        return fixedDimension
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == vertical_collection_view{
            SetCountryData(index:indexPath.row)
        }
    }
}
extension SearchVC:UISearchBarDelegate{
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        shouldShowSearchResults = false
        searchBar.text = ""
        horizontalCVData = filteredData
        horizon_collection_view.reloadData()
    }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        if !shouldShowSearchResults {
            shouldShowSearchResults = true
            horizon_collection_view.reloadData()
        }
        searchBar.resignFirstResponder()
    }
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        shouldShowSearchResults = true
        // self.updateSearchResultsForSearchController()
        horizon_collection_view.reloadData()
    }
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        shouldShowSearchResults = true
        if searchText == ""{
            SetCountryData(index:indexpathForThickBar)
        }else{
            let searchPredicate = NSPredicate(format: "name CONTAINS[C] %@", searchText)
            horizontalCVData = (filteredData as NSArray).filtered(using: searchPredicate) as! [NSDictionary]
            self.remaindercell = self.horizontalCVData.count % 6
        }
        horizon_collection_view.reloadData()
    }
}

