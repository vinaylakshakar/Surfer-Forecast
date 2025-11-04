//
//  HomeLocVC.swift
//  surfable
//
//  Created by Silstone Group on 20/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import MapKit
import CoreLocation
import Alamofire
import SDWebImage
import FBSDKCoreKit
import PMAlertController
import Firebase
import Crashlytics
import Fabric
import MoEngage

var UNITS = ""
var USER_ID = 0
var searchedLocData = NSDictionary()
var isShowSearchedLocation = false
var latitude = Double()
var longitude = Double()
var needToRefresh = true
var isSearched = true
var BadgeCount = 0
var userFavArr = [String]()
var current_Location: CLLocation? = nil
class HomeLocVC: UIViewController,UITabBarControllerDelegate {
    
    @IBOutlet weak var viewForpullupImg: UIView!
    @IBOutlet weak var currentLocationImg: UIImageView!
    var gifImgView = UIImageView()
    var annotationFor = ""
    var user_ID = 0
    var call = HttpClientApi()
    var TrackEvent = Events()
    var lastLocation: CLLocation?
    let locationManager = CLLocationManager()
    var accuracyRangeCircle: MKCircle?
    var userAnnotationImage: UIImage?
    var location:CLLocation? = nil
    var firstlocationlat = Double()
    var firstlocationlong = Double()
    var Lat = CLLocationDegrees()
    var Long = CLLocationDegrees()
    var CurrentLocLat = CLLocationDegrees()
    var CurrentLocLong = CLLocationDegrees()
    var LocName = ""
    var region = ""
    var currentLocationName = ""
    var LocationData = [NSDictionary]()
    var IGData = [NSDictionary]()
    var loc_data = NSDictionary()
    var annotationView = MKAnnotationView()
    var Location_ID = ""
    var Image_ID = Int()
    var IG_ID = Int()
    @IBOutlet weak var tideimg: UIImageView!
    @IBOutlet weak var beachLocation: UILabel!
    @IBOutlet weak var beachStateLocation: UILabel!
    @IBOutlet weak var swellDescriptionLbl: UILabel!
    @IBOutlet weak var waveDescriptionLbl: UILabel!
    @IBOutlet weak var windDescriptionLbl: UILabel!
    @IBOutlet weak var waterTemperatureLbl: UILabel!
    @IBOutlet weak var airTemperatureLbl: UILabel!
    @IBOutlet weak var currentWeatherImg: UIImageView!
    @IBOutlet weak var currentweatherLbl: UILabel!
    @IBOutlet weak var sealevelMLLW: UILabel!
    @IBOutlet weak var searchImg: UIImageView!
    @IBOutlet weak var pullUpTop: NSLayoutConstraint!
    @IBOutlet weak var mapView: MKMapView!
    @IBOutlet weak var locationAndList: UIImageView!
    @IBOutlet weak var favouriteImg: UIImageView!
    @IBOutlet weak var PullUpImg: UIImageView!
    @IBOutlet weak var myCollectionView: UICollectionView!
    @IBOutlet var gridLayout: GridLayout!
    var images = [String]()
    var titles = [String]()
    var arrInstaBigCells = [Int]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        GetUserFavourite()
        addTapToImages()
        prepareIGlayout()
        getApiData()
        getUnitsUserSaved()
        updatingMap()
        // navigationController?.addCustomTransitioning()
        self.navigationController?.navigationBar.isHidden = true
        self.tabBarController?.delegate = self
        NotificationBadgesHandle()
        creatingCompassButton()
        setupProgressHud(view: view)
        setupProgressHud(view: myCollectionView)
        view.showProgress()
        pullUpTop.constant =  -70
        print("user_ID:",user_ID)
        print("Name:\t\(UIDevice.current.name)")
        print("Size:\t\(UIScreen.main.bounds.size)")
        print("Scale:\t\(UIScreen.main.scale)")
        print("Native:\t\(UIScreen.main.nativeBounds.size)")
        NotificationCenter.default.addObserver(self, selector: #selector(updateView(notification:)), name:NSNotification.Name(rawValue: NotificationsKeys._updateView.rawValue), object: nil)
    }

    func prepareIGlayout()  {
          images = Array(repeatElement("image1", count: 100))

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
    //
    func logEventToFirebase() {
        Analytics.logEvent(AnalyticsEventSelectContent, parameters: [
        AnalyticsParameterItemID: "id-Map Explore view",
        AnalyticsParameterItemName: "Map Explore view",
        AnalyticsParameterContentType: "cont"
        ])
    }
    //map view
    func updatingMap()  {
        self.mapView.delegate = self
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
               if( CLLocationManager.authorizationStatus() == .authorizedWhenInUse ||
                   CLLocationManager.authorizationStatus() ==  .authorizedAlways){
                   current_Location = locationManager.location
               }
    }
    //creating compass button
    func creatingCompassButton() {
        let compassX = self.view.frame.width - 45
        let compassBtn = MKCompassButton(mapView:mapView)
        compassBtn.frame.origin = CGPoint(x: compassX, y: 10)
        compassBtn.compassVisibility = .visible
        mapView.addSubview(compassBtn)
        mapView.showsCompass = false
    }
    //Handling badges and notification
    func NotificationBadgesHandle() {
        NotificationCenter.default.addObserver(self, selector: #selector(notificationBadgeCount(notification:)), name:NSNotification.Name(rawValue: NotificationsKeys._notificationBadgeCount.rawValue), object: nil)
        if let currentBadgeValue = UserDefaults.standard.value(forKey: "BadgeCount") {
            if let tabItems = tabBarController?.tabBar.items {
                let tabItem = tabItems[3]
                let totalBadges = currentBadgeValue as! Int == 0 ? nil : "\(currentBadgeValue)"
                tabItem.badgeValue = totalBadges
            }
        }
    }
    // MARK:To swipe down IG posts view
    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        let offset = scrollView.contentOffset
        _ = scrollView.bounds
        _ = scrollView.contentSize
        _ = scrollView.contentInset
        if offset.y < -90 {
            UIView.animate(withDuration: 0.8, delay: 0, options: .curveEaseInOut, animations: {
                self.PullUpImg.image = UIImage(named: "slideimages_up")
                self.pullUpTop.constant = -70
                self.view.layoutIfNeeded()
            }, completion: nil)
        }else{
            
        }
    }
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        if UserDefaults.standard.value(forKey: "userID") != nil{
            
        }else{
            if tabBarController.selectedIndex == 1 || tabBarController.selectedIndex == 3 || tabBarController.selectedIndex == 2 {
                tabBarController.selectedIndex = 0
              alertForGuestUser()
            }
        }
    }
    @objc func notificationBadgeCount(notification: NSNotification) {
        
        if let tabItems = tabBarController?.tabBar.items {
            // In this case we want to modify the badge number of the third tab:
            let tabItem = tabItems[3]
            let totalBadges = BadgeCount == 0 ? nil : "\(BadgeCount)"
            tabItem.badgeValue = totalBadges
        }
    }
//    func getFB() {
//        self.images.removeAll()
//        self.titles.removeAll()
//        self.myCollectionView.showProgress()
//        let request = GraphRequest(graphPath: "/17841515467103254/top_media", parameters: [
//            "fields": "id,media_type,comments_count,like_count,caption,permalink,media_url",
//            "user_id": "17841414358261678",
//            "limit": "150",
//            "access_token": "EAAgHGqZANgLcBAIsOo0AigmO6JFHRjhRMSV11ZADZAoUZAYdZCusd0Yacm3RmD2GRNMZBInPmpAxPZCjtrSWsUCz6crQtx8lrt3VSFZCZCkWSabVDgjj0dG5EO5awz5DFhpZCUo5W1zTRTEf0kM5dnvLKwxyxwdmzCxxTYvnwBpZBY5ZAEbAB1f24hgpnRxXW7950HI5juhAMw1hgRv17x6ZBSXmECV34hXdnKDJvboF2ZAYXgWoPW6ogFmyTZC"
//            ], httpMethod: HTTPMethod(rawValue: "GET"))
//        request.start(completionHandler: { connection, result, error in
//            if let error = error{
//                print(error.localizedDescription)
//                self.myCollectionView.dismissProgress()
//            }else{
//                let value  = result as! NSDictionary
//                print(value)
//                let data = value["data"] as! [NSDictionary]
//                for i in data {
//                    let mediaType = i["media_type"] as! String
//                    _ = i["caption"] as? String ?? ""
//                    let mediaId = i["id"] as! String
//                    if mediaType == "IMAGE"{
//                        _ = i["media_url"] as! String
////                        self.images.append(mediaURL)
////                        self.titles.append(caption)
//                    }else{
//
//                    }
//                    self.getInstagramMediaLocation(MediaID: mediaId)
//                }
//                //MARK:GETTING REMAINDER CELL FOR COLLECTIONVIEW
////                self.remaindercell = self.images.count % 6
////                self.myCollectionView.reloadData()
////                self.myCollectionView.dismissProgress()
//            }
//        })
//    }
    func getInstagramMediaLocation(MediaID:String){
        let request = GraphRequest(graphPath: MediaID,httpMethod: HTTPMethod(rawValue: "GET"))
        request.start(completionHandler: { connection, result, error in
            if let error = error{
                print(error.localizedDescription)
            }else{
                print(result as Any)
            }
        })
    }
    func loadingGIF()  {
        let imageData = try? Data(contentsOf: Bundle.main.url(forResource: "surfableLogo", withExtension: "gif")!)
        let jeremyGif = UIImage.sd_image(withGIFData: imageData)
        gifImgView = UIImageView(image: jeremyGif)
        gifImgView.frame = CGRect(x: 0, y:0, width: self.view.frame.size.width, height:self.view.frame.size.height)
        view.addSubview(gifImgView)
        
    }
    override func viewWillAppear(_ animated: Bool) {
        logEventToFirebase()
        updatingMap()
        Range = 0
        if needToRefresh == true{
            getApiData()
            isSearched = false
            if searchedLocData.count != 0 && isShowSearchedLocation{
            SelectSearchedAnnotation(DICT:searchedLocData)
            }
            // getFB()
        }else{
            needToRefresh = true
        }
        HandleSwipeGesture()
        self.myCollectionView.collectionViewLayout.invalidateLayout()
        self.myCollectionView.reloadData()
    }
    @objc func updateView(notification: NSNotification) {
        updatingMap()
        getApiData()
        // getFB()
        isSearched = true
        if searchedLocData.count != 0 && isShowSearchedLocation{
        SelectSearchedAnnotation(DICT:searchedLocData)
        }
        addTapToImages()
        HandleSwipeGesture()
        self.myCollectionView.collectionViewLayout.invalidateLayout()
        self.myCollectionView.reloadData()
    }
    //MARK: SELECT SEARCHED ANNOTATION
    func SelectSearchedAnnotation(DICT:NSDictionary) {
        let firstlocation = DICT
        self.firstlocationlat = (firstlocation["lattitude"] as! NSString).doubleValue
        self.firstlocationlong = (firstlocation["longittude"] as! NSString).doubleValue
        self.beachLocation.text = firstlocation["name"] as? String // locationname
        self.beachStateLocation.text = firstlocation["region"] as? String
        let annotation = MKPointAnnotation()
        self.annotationFor = "locations"
        annotation.title = firstlocation["name"] as? String ?? firstlocation["locationname"] as? String
        annotation.coordinate = CLLocationCoordinate2D(latitude: self.firstlocationlat, longitude:self.firstlocationlong)
        self.mapView.addAnnotation(annotation)
        let span = MKCoordinateSpan(latitudeDelta: 4, longitudeDelta: 4)
        let region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: self.firstlocationlat, longitude:self.firstlocationlong), span: span)
        self.mapView?.setRegion(region, animated: true)
        self.mapView.selectAnnotation(annotation, animated: true)
        self.location = CLLocation(latitude: self.firstlocationlat, longitude: self.firstlocationlong)
    }
    override func viewDidAppear(_ animated: Bool) {
       if searchedLocData.count != 0 && isShowSearchedLocation{
        SelectSearchedAnnotation(DICT:searchedLocData)
       }else if LocationData.count != 0{
        let firstlocation = listing_loc_data.first ?? ["":""]
        SelectSearchedAnnotation(DICT:firstlocation)
       }else{
        getApiData()
        }
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        self.tabBarItem.imageInsets.bottom = -5
        self.tabBarItem.imageInsets.top = 5
        self.tabBarItem.image = UIImage(named: "tab_home_unselected")?.withRenderingMode(.alwaysOriginal)
        self.tabBarItem.selectedImage = UIImage(named: "tab_home_selected")?.withRenderingMode(.alwaysOriginal)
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
                        let Img = data["profile_image"] as! String
                        _ = data["email"] as! String
                        _ = data["name"] as! String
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
    func getApiData() {
        
        //        let allAnnotations = self.mapView.annotations
        //        self.mapView.removeAnnotations(allAnnotations)
         //view.showProgress()
        locationManager.requestWhenInUseAuthorization()
        if( CLLocationManager.authorizationStatus() == .authorizedWhenInUse ||
            CLLocationManager.authorizationStatus() ==  .authorizedAlways){
            current_Location = locationManager.location
        }else{
            // initialise a pop up for using later
               let alertController = UIAlertController(title: "Location permission", message: "Please go to Settings and turn on the permissions", preferredStyle: .alert)
               let settingsAction = UIAlertAction(title: "Settings", style: .default) { (_) -> Void in
                guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                       return
                   }
                   if UIApplication.shared.canOpenURL(settingsUrl) {
                       UIApplication.shared.open(settingsUrl, completionHandler: { (success) in })
                    }
               }
               let cancelAction = UIAlertAction(title: "Cancel", style: .default, handler: nil)
               alertController.addAction(cancelAction)
               alertController.addAction(settingsAction)

               // check the permission status
               switch(CLLocationManager.authorizationStatus()) {
                   case .authorizedAlways, .authorizedWhenInUse:
                       print("Authorize.")
                       // get the user location
                   case .notDetermined, .restricted, .denied:
                       // redirect the users to settings
                       self.present(alertController, animated: true, completion: nil)
                @unknown default: break
                
            }
        }
        user_ID = Int(truncating: UserDefaults.standard.value(forKey: "userID") as? NSNumber != nil ? UserDefaults.standard.value(forKey: "userID") as! NSNumber : 0)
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
            latitude = (current_Location?.coordinate.latitude)  ?? 33.420
            longitude = (current_Location?.coordinate.longitude) ?? -117.620
        }
        let param = ["userid": "\(USER_ID)","Latitude":"\(latitude)","longitude":"\(longitude)","is_favourite":"\(false)","range":"\(Range)","offset":"\(dataOffset)"]
        print(param)
        call.callPostApi(apiFor: "Getallregisterlocation", parameters: param) { (response) in
            if response.result.value != nil{
                self.LocationData.removeAll()
                self.images.removeAll()
                self.titles.removeAll()
                let allvalue = response.result.value as! [String:AnyObject]
                let status = allvalue["status"] as? String
                if status == "success" {
                    let data = allvalue["Locationdata"] as! [NSDictionary]
                    self.LocationData = data
//                    let IG = allvalue["IG"] as! [NSDictionary]
//                    for n in IG{
//                        self.IGData.append(n)
//                        let imagename = n["locationname"] as? String ?? ""
//                        let ImageUrl = n["ImageUrl"] as? String ?? ""
//                        self.images.append(ImageUrl)
//                        self.titles.append(imagename)
//                    }
                    
//                    for i in data{
//                        self.LocationData.append(i)
//                    }
                    
//                    do {
//                        let jsonData = try JSONSerialization.data(withJSONObject: data, options: .prettyPrinted)
//                        let locationsData = try JSONDecoder().decode([Locationdatum].self, from: jsonData)
//
//                        print(locationsData[5].locationname )
//                    } catch {
//                        print(error.localizedDescription)
//                    }
                    listing_loc_data = self.LocationData
                    self.annotationFor = "locations"
                    for loc in self.LocationData{
                        let lati = (loc["lattitude"] as! NSString).doubleValue
                        let longi = (loc["longittude"] as! NSString).doubleValue
                        self.Lat = CLLocationDegrees(lati)
                        self.Long = CLLocationDegrees(longi)
                        let Location_title = loc["locationname"] as! String
                        let annotation = MKPointAnnotation()
                        annotation.title = Location_title
                        annotation.coordinate = CLLocationCoordinate2D(latitude: self.Lat, longitude:self.Long)
                        self.mapView.addAnnotation(annotation)
                        // self.mapView.showsUserLocation = true
                        // self.mapView.selectAnnotation(annotation, animated: true)
                    }
                    self.locationManager.delegate = self
                    self.locationManager.desiredAccuracy = kCLLocationAccuracyBest
                    self.locationManager.requestWhenInUseAuthorization()
                    self.locationManager.requestLocation()
                    
                    //To show User already searched location or current location
                    if isSearched == false{
                    let firstlocation = self.LocationData.first ?? ["":""]
                    self.firstlocationlat = (firstlocation["lattitude"] as! NSString).doubleValue
                    self.firstlocationlong = (firstlocation["longittude"] as! NSString).doubleValue
                    self.beachLocation.text = firstlocation["locationname"] as? String
                    self.beachStateLocation.text = firstlocation["region"] as? String
                    let annotation = MKPointAnnotation()
                    self.annotationFor = "locations"
                    annotation.title = firstlocation["locationname"] as? String
                    annotation.coordinate = CLLocationCoordinate2D(latitude: self.firstlocationlat, longitude:self.firstlocationlong)
                    self.mapView.addAnnotation(annotation)
                    let span = MKCoordinateSpan(latitudeDelta: 4, longitudeDelta: 4)
                    let region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: self.firstlocationlat, longitude:self.firstlocationlong), span: span)
                    self.mapView?.setRegion(region, animated: true)
                    self.mapView.selectAnnotation(annotation, animated: true)
                    self.location = CLLocation(latitude: self.firstlocationlat, longitude: self.firstlocationlong)
                    }
                    if self.LocationData.count != 0{
                        self.setBlueBoxData(Dict: self.loc_data)
//                        let  i = self.loc_data
//                        let air:String = i["airTemperature"] as? String ?? "0"
//                        let aitTemp = Double(air) ?? 0
//                        if UNITS == "Metric"{
//                            self.airTemperatureLbl.text = "\(aitTemp.rounded(toPlaces: 1))°C"
//                        }else{
//                            self.airTemperatureLbl.text = "\((aitTemp.roundedDecimalToFahrenheit(roundPlaces: 1)))°F"
//                        }
//                        let water = i["watertemprature"] as? String ?? "0"
//                        let waterTemp = Double(water) ?? 0
//                        if UNITS == "Metric"{
//                            self.waterTemperatureLbl.text = "\(waterTemp.rounded(toPlaces: 1))°C"
//                        }else{
//                            self.waterTemperatureLbl.text = "\(waterTemp.roundedDecimalToFahrenheit(roundPlaces: 1))°F"
//                        }
//                        let waveDirection = i["waveDirection"] as? String ?? "0"
//                        let waveDir = Double(waveDirection)
//                        let waveD = Get_Direction(Direction_in_Degree: waveDir ?? 0)
//
//                        let waveHeight:String = i["waveHeight"] as? String ?? "0"
//                        let waveHt  = Double(waveHeight) ?? 0
//
//                        let wavePeriod = i["wavePeriod"] as? String ?? "0"
//                        let waveper = Double(wavePeriod) ?? 0
//
//                        if UNITS == "Metric"{
//                            self.waveDescriptionLbl.text = "\(waveHt.rounded(toPlaces: 1))Mt \(waveD) \(waveper.rounded(toPlaces: 1))s"
//                        }else{
//                            self.waveDescriptionLbl.text = "\(waveHt.roundedHeightMeterToFeet(roundPlaces: 1))FT \(waveD) \(waveper)s"
//                        }
//                        let swellval = i["swelldirection"] as? String ?? "0"
//                        let swelldir = Double(swellval)
//                        let swlDir = Get_Direction(Direction_in_Degree: swelldir ?? 0)
//
//                        let swellHeight = i["swellheight"] as? String ?? "0"
//                        let swlHt = Double(swellHeight) ?? 0
//
//                        let swellPeriod = i["swellPeriod"] as? String ?? "0"
//                        let swlper = Double(swellPeriod) ?? 0
//
//                        if UNITS == "Metric"{
//                            self.swellDescriptionLbl.text = "\(swlHt.rounded(toPlaces: 1))Mt \(swlDir) \(swlper)s"
//                        }else{
//                            self.swellDescriptionLbl.text = "\(swlHt.roundedHeightMeterToFeet(roundPlaces: 1))FT \(swlDir) \(swlper.rounded(toPlaces: 1))s"
//                        }
//                        let windDirection = i["windDirection"] as? String ?? "0"
//                        let windDir = Double(windDirection)
//                        let windD = Get_Direction(Direction_in_Degree: windDir ?? 0)
//
//
//                        let windSpeed = i["windSpeed"] as? String ?? "0"
//                        let windSp = Double(windSpeed) ?? 0
//
//                        if UNITS == "Metric"{
//                            self.windDescriptionLbl.text = "\(windSp.rounded(toPlaces: 1))mt/s \(windD)"
//                        }else{
//                            self.windDescriptionLbl.text = "\(windSp.roundedSpeedMpsToMph(roundPlaces: 1))mi/h \(windD)"
//                        }
//                        let seaLevel = i["seaLevel"] as? String ?? "0"
//                        let seaLev = Double(seaLevel) ?? 0
//                        if seaLev < 0.0{
//                            if UNITS == "Metric"{
//                                self.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Falling"
//                                self.tideimg.transform = CGAffineTransform.identity
//                            }else{
//                                self.sealevelMLLW.text = "\(seaLev.roundedHeightMeterToFeet(roundPlaces: 2))FT Falling"
//                                self.tideimg.transform = CGAffineTransform(rotationAngle: .pi)
//                                self.tideimg.transform = CGAffineTransform.identity
//                            }
//                        }else{
//                            if UNITS == "Metric"{
//                                self.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Rising"
//                                self.tideimg.transform = CGAffineTransform(rotationAngle: .pi)
//                            }else{
//                                self.sealevelMLLW.text = "\(seaLev.roundedHeightMeterToFeet(roundPlaces: 2))FT Rising"
//                                self.tideimg.transform = CGAffineTransform(rotationAngle: .pi)
//                            }
//                        }
//                        let Weather = i["Weather"] as? String ?? ""
//                        self.currentweatherLbl.text = Weather
//                        let Weatherimage = i["Weatherimage"] as? String ?? ""
//                        self.currentWeatherImg.sd_setImage(with: URL(string:Weatherimage), placeholderImage: UIImage(named: "weather"), options: .continueInBackground, completed: nil)
                    }
                    self.myCollectionView.reloadData()
                    self.view.dismissProgress()
                }else{
                    self.myCollectionView.reloadData()
                    self.view.dismissProgress()
//                    self.PresentAlert(message: "No Record Found !", title: "SURFER Forecast")
                }
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
    }
    
    //MARK: HANDLE TAP ON ANNOTATION DROP
    func mapView(_ mapView: MKMapView, didSelect view: MKAnnotationView) {
        
        IG_ID = view.tag
        // print(IG_ID)
        let lat = view.annotation?.coordinate.latitude as! CLLocationDegrees
        let long = view.annotation?.coordinate.longitude as! CLLocationDegrees
        guard let title = view.annotation?.title else { return () }
        let resultPredicate = NSPredicate(format: "locationname contains[c] %@", title ?? "")
        let arrFilter = LocationData.filter{resultPredicate.evaluate(with: $0)}
        self.loc_data = arrFilter.first ?? [:]
        let IntLocId = arrFilter.first?["locationid"] as? Int
        let strLocId = arrFilter.first?["locationid"] as? String
        let locationId = strLocId != nil ? strLocId : "\(IntLocId ?? 0)"
        _ = arrFilter.first?["favlocation"] as? Bool
        let beachloc = arrFilter.first?["locationname"] as? String
        let beachstatusloc = arrFilter.first?["region"] as? String
        self.beachLocation.text = beachloc
        self.beachStateLocation.text = beachstatusloc
        if userFavArr.contains(locationId ?? "fav"){
            self.favouriteImg.image = UIImage(named: "favourite_selected")
        }else{
            self.favouriteImg.image = UIImage(named: "favourite_unselected")
        }
        // print(LocationData)
        self.Location_ID = locationId ?? "\(arrFilter.first?["locationid"] as? Int ?? 0)"
        
//        let location = CLLocation(latitude: lat, longitude: long)
//        let geoCoder = CLGeocoder()
//        geoCoder.reverseGeocodeLocation(location) { (placemarks, err) in
//            if (placemarks?[0]) != nil {
//
//                // self.beachStateLocation.text = placemark.subAdministrativeArea
//                let today = Date().timeIntervalSince1970
//                let date = Date(timeIntervalSince1970: today)
//                let dateFormatter = DateFormatter()
//                dateFormatter.dateFormat = "yyyy-MM-dd"//this your string date format
//                // dateFormatter.timeZone = placemark.timeZone
//                _ = dateFormatter.string(from: date)
//                dateFormatter.dateFormat = "HH"//this your string date format
//                _ = dateFormatter.string(from: date)
//                // let convertedDate = dateFormatter.date(from: currenttime)
//            }
            if self.loc_data.count != 0{
                self.setBlueBoxData(Dict: self.loc_data)
//                let air:String = i["airTemperature"] as? String ?? "0"
//                let aitTemp = Double(air) ?? 0
//                if UNITS == "Metric"{
//                    self.airTemperatureLbl.text = "\(aitTemp.rounded(toPlaces: 1))°C"
//                }else{
//                    self.airTemperatureLbl.text = "\(aitTemp.roundedDecimalToFahrenheit(roundPlaces: 1))°F"
//                }
//                let water = i["watertemprature"] as? String ?? "0"
//                let waterTemp = Double(water) ?? 0
//                if UNITS == "Metric"{
//                    self.waterTemperatureLbl.text = "\(waterTemp.rounded(toPlaces:1))°C"
//                }else{
//                    self.waterTemperatureLbl.text = "\(waterTemp.roundedDecimalToFahrenheit(roundPlaces: 1))°F"
//                }
//                let waveDirection = i["waveDirection"] as? String ?? "0"
//                let waveDir = Double(waveDirection)
//                let waveD = Get_Direction(Direction_in_Degree: waveDir ?? 0)
//                let waveHeight:String = i["waveHeight"] as? String ?? "0"
//                let waveHt  = Double(waveHeight) ?? 0
//                let wavePeriod = i["wavePeriod"] as? String ?? "0"
//                let waveper = Double(wavePeriod) ?? 0
//                if UNITS == "Metric"{
//                    self.waveDescriptionLbl.text = "\(waveHt.rounded(toPlaces: 1))Mt \(waveD) \(waveper.rounded(toPlaces: 1))s"
//                }else{
//                    self.waveDescriptionLbl.text = "\(waveHt.roundedHeightMeterToFeet(roundPlaces: 1))FT \(waveD) \(waveper)s"
//                }
//                let swellval = i["swelldirection"] as? String ?? "0"
//                let swelldir = Double(swellval)
//                let swlDir = Get_Direction(Direction_in_Degree: swelldir ?? 0)
//                let swellHeight = i["swellheight"] as? String ?? "0"
//                let swlHt = Double(swellHeight) ?? 0
//                let swellPeriod = i["swellPeriod"] as? String ?? "0"
//                let swlper = Double(swellPeriod) ?? 0
//                if UNITS == "Metric"{
//                    self.swellDescriptionLbl.text = "\(swlHt.rounded(toPlaces: 1))Mt \(swlDir) \(swlper)s"
//                }else{
//                    self.swellDescriptionLbl.text = "\(swlHt.roundedHeightMeterToFeet(roundPlaces: 1))FT \(swlDir) \(swlper.rounded(toPlaces: 1))s"
//                }
//                let windDirection = i["windDirection"] as? String ?? "0"
//                let windDir = Double(windDirection)
//                let windD = Get_Direction(Direction_in_Degree: windDir ?? 0)
//                let windSpeed = i["windSpeed"] as? String ?? "0"
//                let windSp = Double(windSpeed) ?? 0
//                if UNITS == "Metric"{
//                    self.windDescriptionLbl.text = "\(windSp.rounded(toPlaces: 1))mt/s \(windD)"
//                }else{
//                    self.windDescriptionLbl.text = "\(windSp.roundedSpeedMpsToMph(roundPlaces: 1))mi/h \(windD)"
//                }
//                let seaLevel = i["seaLevel"] as? String ?? "0"
//                let seaLev = Double(seaLevel) ?? 0
//                if seaLev < 0.0{
//                    if UNITS == "Metric"{
//                        self.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Falling"
//                    }else{
//                        self.sealevelMLLW.text = "\(seaLev.roundedHeightMeterToFeet(roundPlaces: 2))FT Falling"
//                    }
//                }else{
//                    if UNITS == "Metric"{
//                        self.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Rising"
//                    }else{
//                        self.sealevelMLLW.text = "\(seaLev.roundedHeightMeterToFeet(roundPlaces: 2))FT Rising"
//                    }
//                }
//                let Weather = i["Weather"] as? String ?? ""
//                self.currentweatherLbl.text = Weather
//                let Weatherimage = i["Weatherimage"] as? String ?? ""
//                self.currentWeatherImg.sd_setImage(with: URL(string:Weatherimage), placeholderImage: UIImage(named: "weather"), options: .continueInBackground, completed: nil)
            }
      //  }
    }
    @IBAction func locationToggleImgTapped(_ sender: Any) {
        needToRefreshLocationList = false
        let vc  = storyboard?.instantiateViewController(withIdentifier: "ListingLocationsVC") as! ListingLocationsVC
        let transition = CATransition()
        transition.duration = 0.3
        transition.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
        transition.type = CATransitionType.fade
        self.navigationController?.view.layer.add(transition, forKey: nil)
        self.navigationController?.pushViewController(vc, animated: false)
    }
    
    @IBAction func viewForecastTapped(_ sender: Any) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "ForcastDetailByLocationVC") as! ForcastDetailByLocationVC
        vc.loc_data = loc_data
        vc.Location_ID = Location_ID
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func addTapToImages() {
        let tap :UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(favouriteImgTapped))
        favouriteImg.isUserInteractionEnabled = true
        favouriteImg.addGestureRecognizer(tap)
        let tap1 :UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(PullUpImgTapped))
        PullUpImg.isUserInteractionEnabled = true
        PullUpImg.addGestureRecognizer(tap1)
        let tap2 :UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(searchImgTapped))
        searchImg.isUserInteractionEnabled = true
        searchImg.addGestureRecognizer(tap2)
        let tap3 :UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(currentlocationImgTapped))
        currentLocationImg.isUserInteractionEnabled = true
        currentLocationImg.addGestureRecognizer(tap3)
    }
    func setUpValuesForCurrentLocation() {
        self.airTemperatureLbl.text = "°C"
        self.waterTemperatureLbl.text = "°C"
        self.waveDescriptionLbl.text = "Mt s"
        self.swellDescriptionLbl.text = "Mt s"
        self.windDescriptionLbl.text = "mt/s"
        self.sealevelMLLW.text = "Mt Rising"
        self.currentweatherLbl.text = ""
        self.currentWeatherImg.sd_setImage(with: URL(string:""), placeholderImage: UIImage(named: "weather"), options: .continueInBackground, completed: nil)
    }
    @objc func currentlocationImgTapped(){
        setUpValuesForCurrentLocation()
        //        let span = MKCoordinateSpan(latitudeDelta: 4, longitudeDelta: 4)
        //        let region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: self.Lat, longitude: self.Long), span: span)
        //        mapView?.setRegion(region, animated: true)
        
        annotationFor = "cl"
        locationManager.stopMonitoringSignificantLocationChanges()
        // let locationValue:CLLocationCoordinate2D = manager.location!.coordinate
        guard let currentlat =  current_Location?.coordinate.latitude else{return}
        guard let currentlong =  current_Location?.coordinate.longitude else{return}//manager.location?.coordinate else { return }
        latitude = currentlat
        longitude = currentlong
        let span = MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
        let region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: currentlat, longitude: currentlong), span: span)
        let location = CLLocation(latitude: currentlat, longitude: currentlong)
        let geoCoder = CLGeocoder()
        geoCoder.reverseGeocodeLocation(location) { (placemarks, err) in
            if let placemark = placemarks?[0] {
                self.currentLocationName = placemark.name ?? ""
                self.beachLocation.text = placemark.name
                self.beachStateLocation.text = placemark.locality
            }
        }
        let annotation = MKPointAnnotation()
        annotation.title = self.currentLocationName
        annotation.coordinate = CLLocationCoordinate2D(latitude: currentlat, longitude:currentlong)
        mapView.addAnnotation(annotation)
        mapView.selectAnnotation(annotation, animated: true)
        mapView?.setRegion(region, animated: true)
        locationManager.stopUpdatingLocation()
    }
    @objc func searchImgTapped(){
        let vc = storyboard?.instantiateViewController(withIdentifier: "SearchfromHomeVC") as! SearchfromHomeVC
        vc.searchFor = "Home"
        vc.modalPresentationStyle = .fullScreen
        self.present(vc, animated: true, completion: nil)
    }
    @objc func favouriteImgTapped(){
        
        if favouriteImg.image == UIImage(named: "favourite_unselected"){
            if let userID = UserDefaults.standard.value(forKey: "userID"){
                call.callPostApi(apiFor: "makefavorite", parameters: ["user_id" : userID,"location_id":Location_ID,"image_id":"","Isimage":0]) { (response) in
                    if response.result.value != nil{
                        let value = response.result.value as! [String:Any]
                        let status = value["status"] as! String
                        if status == "success"{
                            self.PresentAlert(message: "Location is in Favorites list now.", title: "SURFER Forecast")
                            self.favouriteImg.image = UIImage(named: "favourite_selected")
                            if let location = self.beachLocation.text, let region = self.beachStateLocation.text{
                            self.TrackEvent.ADD_TO_FAVOURITES(CITY_NAME:location, COUNTRY_NAME:region )
                            }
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
            
        }else{
            
            if let userID = UserDefaults.standard.value(forKey: "userID"){
                call.callPostApi(apiFor: "UnFavorite", parameters: ["user_id" : userID,"location_id":Location_ID,"image_id":"","Isimage":0]) { (response) in
                    if response.result.value != nil{
                        let value = response.result.value as! [String:Any]
                        let status = value["status"] as! String
                        if status == "success"{
                            self.PresentAlert(message: "Location is unfavorite now.", title: "SURFER Forecast")
                            self.favouriteImg.image = UIImage(named: "favourite_unselected")
                            if let location = self.beachLocation.text, let region = self.beachStateLocation.text{
                            self.TrackEvent.DELETE_FAVOURITES(CITY_NAME:location, COUNTRY_NAME:region )
                            }
                            self.GetUserFavourite()
                        }else{
                            //UnFavorite
                            self.PresentAlert(message: "Could't remove Location from Favorites list for now.", title: "SURFER Forecast")
                        }
                    }else{
                        self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                        self.view.dismissProgress()
                    }
                }
            }
        }
    }
    @objc func PullUpImgTapped(){
        if pullUpTop.constant == -70{
            UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
                if self.view.frame.height >= 812 {
                    self.pullUpTop.constant = -(self.view.frame.height - 120)
                    self.PullUpImg.image = UIImage(named: "slideimages_down")
                }
                else{
                    self.PullUpImg.image = UIImage(named: "slideimages_down")
                    self.pullUpTop.constant = -(self.view.frame.height - 60)
                }
                self.view.layoutIfNeeded()
            }, completion: nil)
            
        }else{
            UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
                self.PullUpImg.image = UIImage(named: "slideimages_up")
                self.pullUpTop.constant = -70
                self.view.layoutIfNeeded()
            }, completion: nil)
        }
    }
    //MARK: SWIPE INSTA IMAGE HANDLING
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
                    self.PullUpImg.image = UIImage(named: "slideimages_down")
                    if self.view.frame.height >= 812 {
                        self.pullUpTop.constant = -(self.view.frame.height - 120)}
                    else{
                        self.pullUpTop.constant = -(self.view.frame.height - 60)
                    }
                    self.view.layoutIfNeeded()
                }, completion: nil)
                
            case UISwipeGestureRecognizer.Direction.down:
                UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseInOut, animations: {
                    self.PullUpImg.image = UIImage(named: "slideimages_up")
                    self.pullUpTop.constant = -70
                    self.view.layoutIfNeeded()
                }, completion: nil)
                
            default:
                break
            }
        }
    }
    func coordinateRegion(for coordinates: [CLLocationCoordinate2D]) -> MKCoordinateRegion {
        var region: MKMapRect = MKMapRect.null
        for coord in coordinates {
            let point = MKMapPoint(coord)
            region = region.union(MKMapRect(x: point.x, y: point.y, width: 0, height: 0)) }
        return MKCoordinateRegion(region)
        
    }
    //
    func setBlueBoxData(Dict:NSDictionary)  {
        let  i = Dict
        let air:String = i["airTemperature"] as? String ?? "0"
        let aitTemp = Double(air) ?? 0
        if UNITS == "Metric"{
            self.airTemperatureLbl.text = "\(aitTemp.rounded(toPlaces: 1))°C"
        }else{
            self.airTemperatureLbl.text = "\((aitTemp.roundedDecimalToFahrenheit(roundPlaces: 1)))°F"
        }
        let water = i["watertemprature"] as? String ?? "0"
        let waterTemp = Double(water) ?? 0
        if UNITS == "Metric"{
            self.waterTemperatureLbl.text = "\(waterTemp.rounded(toPlaces: 1))°C"
        }else{
            self.waterTemperatureLbl.text = "\(waterTemp.roundedDecimalToFahrenheit(roundPlaces: 1))°F"
        }
        let waveDirection = i["waveDirection"] as? String ?? "0"
        let waveDir = Double(waveDirection)
        let waveD = Get_Direction(Direction_in_Degree: waveDir ?? 0)
        
        let waveHeight:String = i["waveHeight"] as? String ?? "0"
        let waveHt  = Double(waveHeight) ?? 0
        
        let wavePeriod = i["wavePeriod"] as? String ?? "0"
        let waveper = Double(wavePeriod) ?? 0
        
        if UNITS == "Metric"{
            self.waveDescriptionLbl.text = "\(waveHt.rounded(toPlaces: 1))Mt \(waveD) \(waveper.rounded(toPlaces: 1))s"
        }else{
            self.waveDescriptionLbl.text = "\(waveHt.roundedHeightMeterToFeet(roundPlaces: 1))FT \(waveD) \(waveper)s"
        }
        let swellval = i["swelldirection"] as? String ?? "0"
        let swelldir = Double(swellval)
        let swlDir = Get_Direction(Direction_in_Degree: swelldir ?? 0)
        
        let swellHeight = i["swellheight"] as? String ?? "0"
        let swlHt = Double(swellHeight) ?? 0
        
        let swellPeriod = i["swellPeriod"] as? String ?? "0"
        let swlper = Double(swellPeriod) ?? 0
        
        if UNITS == "Metric"{
            self.swellDescriptionLbl.text = "\(swlHt.rounded(toPlaces: 1))Mt \(swlDir) \(swlper)s"
        }else{
            self.swellDescriptionLbl.text = "\(swlHt.roundedHeightMeterToFeet(roundPlaces: 1))FT \(swlDir) \(swlper.rounded(toPlaces: 1))s"
        }
        let windDirection = i["windDirection"] as? String ?? "0"
        let windDir = Double(windDirection)
        let windD = Get_Direction(Direction_in_Degree: windDir ?? 0)
        
        
        let windSpeed = i["windSpeed"] as? String ?? "0"
        let windSp = Double(windSpeed) ?? 0
        
        if UNITS == "Metric"{
            self.windDescriptionLbl.text = "\(windSp.rounded(toPlaces: 1))mt/s \(windD)"
        }else{
            self.windDescriptionLbl.text = "\(windSp.roundedSpeedMpsToMph(roundPlaces: 1))mi/h \(windD)"
        }
        let seaLevel = i["seaLevel"] as? String ?? "0"
        let seaLev = Double(seaLevel) ?? 0
        if seaLev < 0.0{
            if UNITS == "Metric"{
                self.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Falling"
                self.tideimg.transform = CGAffineTransform.identity
            }else{
                self.sealevelMLLW.text = "\(seaLev.roundedHeightMeterToFeet(roundPlaces: 2))FT Falling"
                self.tideimg.transform = CGAffineTransform(rotationAngle: .pi)
                self.tideimg.transform = CGAffineTransform.identity
            }
        }else{
            if UNITS == "Metric"{
                self.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Rising"
                self.tideimg.transform = CGAffineTransform(rotationAngle: .pi)
            }else{
                self.sealevelMLLW.text = "\(seaLev.roundedHeightMeterToFeet(roundPlaces: 2))FT Rising"
                self.tideimg.transform = CGAffineTransform(rotationAngle: .pi)
            }
        }
        let Weather = i["Weather"] as? String ?? ""
        self.currentweatherLbl.text = Weather
        let Weatherimage = i["Weatherimage"] as? String ?? ""
        self.currentWeatherImg.sd_setImage(with: URL(string:Weatherimage), placeholderImage: UIImage(named: "weather"), options: .continueInBackground, completed: nil)
    }
}
extension HomeLocVC : CLLocationManagerDelegate {
    
    private func locationManager(manager: CLLocationManager, didChangeAuthorizationStatus status: CLAuthorizationStatus) {
        if status == .authorizedWhenInUse {
            locationManager.requestLocation()
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        current_Location = locations.last
        CurrentLocLat = (locations.last?.coordinate.latitude)!
        CurrentLocLong = (locations.last?.coordinate.longitude)!
        MoEngage.sharedInstance().setUserLocationLatitude(CurrentLocLat, andLongitude: CurrentLocLong)
    }
  
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("error:: \(error)")
    }
    
    
    //MARK: HANDLE IMAGES TAP
    @objc func handleTapImg(_ recognizer: UITapGestureRecognizer?) {
        let imgView = recognizer?.view as! UIImageView
        let idToMove = imgView.tag
        let data = IGData[idToMove]
        let locationID = data["locationid"] as! String
        let ImgId = data["Imageid"] as! String
        let vc = storyboard?.instantiateViewController(withIdentifier: "DetailByIgPostVC") as! DetailByIgPostVC
        vc.Loc_ID = locationID
        vc.Img_ID = ImgId
        //        vc.images = images
        //        vc.titles = titles
        vc.allIGData = IGData
        vc.index = idToMove
        let transition = CATransition()
        transition.duration = 0.3
        transition.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
        transition.type = CATransitionType.fade
        transition.subtype = .fromBottom
        self.navigationController?.view.layer.add(transition, forKey: nil)
        self.navigationController?.pushViewController(vc, animated: false)
    }
}

extension HomeLocVC:MKMapViewDelegate{
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        if annotation is MKUserLocation {
            return nil
        }
        if annotation.title == self.currentLocationName {
            let clView = mapView.dequeueReusableAnnotationView(withIdentifier: "cl") ?? MKAnnotationView()
            clView.image = UIImage(named: "rec")
            clView.canShowCallout = true
            let center = CLLocationCoordinate2D(
                latitude:CurrentLocLat,
                longitude: CurrentLocLong)
            let rad = CLLocationDistance(1000)
            self.accuracyRangeCircle = MKCircle(center: center, radius: rad)
            self.mapView.removeOverlays(self.mapView.overlays)
            self.mapView.addOverlay(self.accuracyRangeCircle!)
            // annotationFor = ""
            return clView
        }else{
            let annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: "annotationView") ?? MKAnnotationView()
            annotationView.image = UIImage(named: "location_pin")
            annotationView.canShowCallout = true
            annotationView.calloutOffset = CGPoint(x: -5, y: 5)
            annotationView.rightCalloutAccessoryView = UIButton(type: .detailDisclosure)
            return annotationView
        }
    }
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        if overlay is MKCircle {
            let circle = MKCircleRenderer(overlay: overlay)
            circle.strokeColor = UIColor.red
            circle.fillColor = UIColor(red: 255, green: 0, blue: 0, alpha: 0.1)
            circle.lineWidth = 1
            return circle
        } else {
            return MKPolylineRenderer()
        }
    }
    func mapView(_ mapView: MKMapView, annotationView view: MKAnnotationView, calloutAccessoryControlTapped control: UIControl) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "ForcastDetailByLocationVC") as! ForcastDetailByLocationVC
        vc.loc_data = loc_data
        vc.Location_ID = Location_ID
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension HomeLocVC:UICollectionViewDelegate,UICollectionViewDataSource,GridLayoutDelegate{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
       return 50
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeCVCell", for: indexPath) as! HomeCVCell
        return cell
       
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
    
}


