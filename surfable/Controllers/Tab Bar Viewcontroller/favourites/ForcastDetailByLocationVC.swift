//
//  ForcastDetailByLocationVC.swift
//  surfable
//
//  Created by Silstone on 10/09/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import WebKit
import PMAlertController

var dataFor = "Day"
var alertWithHistData = NSMutableDictionary()
var lastTimeInterval:TimeInterval = 0
class ForcastDetailByLocationVC: UIViewController,WKNavigationDelegate,UIScrollViewDelegate{
    var currentTime = ""
    var currentHour = ""
    var locationname = ""
    var latitude:String?
    var longitude:String?
    var call = HttpClientApi()
    var TrackEvent = Events()
    var Location_ID = ""
    var dateFromCalendar = 0.0
    var hitApiForAlert = Bool()
    var PickerIsActiveFor = "Day"
    var selectedIndexapth = 12900
    var todayIndexPath = Int()
    @IBOutlet var mainScrollView: UIScrollView!
    @IBOutlet weak var MenuForDateSelection: UIView!
    @IBOutlet weak var MenuHeight: NSLayoutConstraint!
    @IBOutlet weak var viewContainedLabels: UIView!
    @IBOutlet weak var viewContainedAlertMatch: UIView!
    @IBOutlet weak var MenuLabelTop: NSLayoutConstraint!
    @IBOutlet weak var MenuCVviewHt: NSLayoutConstraint!
    @IBOutlet weak var AlertLineLabelTop: NSLayoutConstraint!
    @IBOutlet weak var timeLBl: UILabel!
    @IBOutlet weak var infoforWaveSwellLBl: UILabel!
    @IBOutlet weak var infoViewforWaveSwell: UIView!
    @IBOutlet weak var primarySwellheightlbl: UILabel!
    @IBOutlet weak var Swellheightlbl: UILabel!
    @IBOutlet weak var secondarySwellheightlbl: UILabel!
    @IBOutlet weak var tideHeightlbl: UILabel!
    @IBOutlet weak var speedLbl: UILabel!
    @IBOutlet weak var tempWaterLbl: UILabel!
    @IBOutlet weak var tempAirLbl: UILabel!
    @IBOutlet weak var web_view: WKWebView!
    @IBOutlet weak var forecastCollectionView: UICollectionView!
    @IBOutlet weak var MenuforecastCollectionView: UICollectionView!
    @IBOutlet weak var DateLbl: UILabel!
    @IBOutlet weak var MenuDateLbl: UILabel!
    @IBOutlet weak var yearBtn: UIButton!
    @IBOutlet weak var monthBtn: UIButton!
    @IBOutlet weak var weekBtn: UIButton!
    @IBOutlet weak var todayBtn: UIButton!
    @IBOutlet weak var yearV2Btn: UIButton!
    @IBOutlet weak var monthV2Btn: UIButton!
    @IBOutlet weak var weekV2Btn: UIButton!
    @IBOutlet weak var todayV2Btn: UIButton!
    @IBOutlet weak var rightArrowBtn: UIButton!
    @IBOutlet weak var leftArrowBtn: UIButton!
    @IBOutlet weak var myDatepicker: UIDatePicker!
    @IBOutlet weak var mainViewHt: NSLayoutConstraint!
    @IBOutlet weak var pickerViewHeight: NSLayoutConstraint!
    @IBOutlet weak var calendarView: UIView!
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
    @IBOutlet weak var favouriteImg: UIImageView!
    @IBOutlet weak var tideimg: UIImageView!
    @IBOutlet weak var waveSourceControl: UISegmentedControl!
    @IBOutlet weak var swellSourceControl: UISegmentedControl!
    @IBOutlet weak var windSourceControl: UISegmentedControl!
    @IBOutlet weak var tideSourceControl: UISegmentedControl!
    @IBOutlet weak var tempSourceControl: UISegmentedControl!
    @IBOutlet weak var secondaryswellSourceControl: UISegmentedControl!
   
    var alertToEditValue = NSDictionary()
    var loc_data = NSDictionary()
    var HistoricalHourlyData = [NSDictionary]()
    var waveSG = [Double]()
    var surfDir = [Double]()
    var surfDura = [Double]()
    var swell = [Double]()
    var swellDir = [Double]()
    var swellDura = [Double]()
    var windWaveDir  = [Double]()
    var windWaveHt   = [Double]()
    var windWavePer  = [Double]()
    var humidity    = [Double]()
    var wind = [Double]()
    var windDir = [Double]()
    var tide = [Double]()
    var weather = [Double]()
    var waterTemp = [Double]()
    var weatherImg = [String]()
    var timeData = [String]()
    var dateMatchingAlertArr = [String]()
    var allAlertsDate = [String:String]()
    var weatherText = [String]()
    var date = [String]()
    var day = [String]()
    var dateAndDayData = [String]()
    @IBOutlet weak var HistoricalBtn: UIButton!
    @IBOutlet weak var IGpostBtn: UIButton!
    @IBOutlet weak var BlueThickLine1: UIView!
    @IBOutlet weak var BlueThickLine2: UIView!
    @IBOutlet weak var HistoricalLbl: UILabel!
    @IBOutlet weak var IGpostLbl: UILabel!
    @IBOutlet weak var myCollectionView: UICollectionView!
    @IBOutlet weak var collectionview_Ht: NSLayoutConstraint!
    @IBOutlet var gridLayout: GridLayout!
    var arrInstaBigCells = [Int]()
    var remaindercell = 0
    var numberOfCell = 0
    var images = ["1","2","3","4","8","9","10","11","12","13","14","15","16","17","18","19","20"]
    var titles = ["Ghost street","Brooks street","17th street","Fort point","Gualala rivermouth","poiint saint george","Saint george reef","garth's Reef","Gold Coast","D Street","Doheny State beach","Doheny Rivermouth","Sands","El Capitan","Devereux","Corona del mar","El Porto"]
    override func viewDidLoad() {
        super.viewDidLoad()
        addTapGestToObj()
        self.infoViewforWaveSwell.isHidden = true
        viewContainedLabels.dropShadow(scale: true)
        setupProgressHud(view: view)
        BlueThickLine2.isHidden = true
        HistoricalBtn.isUserInteractionEnabled = false
        forecastCollectionView.contentInset = UIEdgeInsets(top:0, left: 0, bottom: 0, right: 0)
        MenuforecastCollectionView.contentInset = UIEdgeInsets(top:0, left: 0, bottom: 0, right: 0)
        self.mainScrollView.delegate = self
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.MenuForDateSelection.isHidden = true
    }
    override func viewDidAppear(_ animated: Bool) {
        needToRefreshLocationList = false
        needToRefresh = false
        setupPlaceholders()
        remaindercell = images.count % 6
        // GetCurrentWeather()
        setUpPicker()
        setupCollection()
        alertWithHistData.removeAllObjects()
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

    func setupPlaceholders() {
        if UNITS == "Metric"{
            self.tempWaterLbl.text = "Water (°C)"
            self.tempAirLbl.text = "Air (°C)"
            self.primarySwellheightlbl.text = "Height (Mt)"
            self.Swellheightlbl.text = "Height (Mt)"
            self.secondarySwellheightlbl.text = "Height (Mt)"
            self.tideHeightlbl.text = "Height (Mt)"
            self.speedLbl.text = "Speed (mps)"
        } else {
            self.tempWaterLbl.text = "Water (°F)"
            self.tempAirLbl.text = "Air (°F)"
            self.primarySwellheightlbl.text = "Height (ft)"
            self.Swellheightlbl.text = "Height (ft)"
            self.secondarySwellheightlbl.text = "Height (ft)"
            self.tideHeightlbl.text = "Height (ft)"
            self.speedLbl.text = "Speed (mph)"
        }
    }
    func setUpPicker() {
        dateFromCalendar = self.myDatepicker.date.timeIntervalSince1970
        pickerViewHeight.constant = 0
        calendarView.isHidden = true
        myDatepicker.datePickerMode = .date
        myDatepicker.backgroundColor = hexStringToUIColor(hex: "#FFFFFF")
        if dataFor == "Day"{
            todayBtnAction(self)
        }else if dataFor == "year"{
            YearBtnAction(self)
        }else if dataFor == "month"{
            MonthBtnAction(self)
        }else if dataFor == "week"{
            WeekBtnAction(self)
        }
        
        // minimum date of picker
        let calendar = Calendar.current
        var minDateComponent = calendar.dateComponents([.day,.month,.year], from: Date())
        minDateComponent.day = 08
        minDateComponent.month = 01
        minDateComponent.year = 2017
        let minDate = calendar.date(from: minDateComponent)
        myDatepicker.minimumDate = minDate
        myDatepicker.maximumDate = Calendar.current.date(byAdding: .day, value:7, to: Date())
    }
    //MARK: SETUP COLLECTIONVIEW
    func setupCollection()  {
        myCollectionView.isHidden = true
        HistoricalBtn.isUserInteractionEnabled = false
        IGpostBtn.isUserInteractionEnabled = true
        HistoricalLbl.textColor = hexStringToUIColor(hex: "#374785")
        HistoricalLbl.font = UIFont(name:"OpenSans-Bold", size: 13)
        IGpostLbl.textColor = hexStringToUIColor(hex: "#9FCFFF")
        IGpostLbl.font = UIFont(name:"OpenSans-Bold", size: 12)
        BlueThickLine2.isHidden = true
        BlueThickLine1.isHidden = false
    }
    //MARK:- SCROLL VIEW DID SCROLL
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
            if self.mainScrollView.contentOffset.y >= 377{
                self.MenuForDateSelection.isHidden = false
              //  if scrollView == forecastCollectionView{
                    MenuforecastCollectionView.contentOffset = forecastCollectionView.contentOffset
//                }else if scrollView == MenuforecastCollectionView{
//                    forecastCollectionView.contentOffset = MenuforecastCollectionView.contentOffset
//                }
                if self.mainScrollView.contentOffset.y >= 377 && self.mainScrollView.contentOffset.y <= 397{
                    //print(self.mainScrollView.contentOffset.y - 377)
                }
            }else{
                self.MenuForDateSelection.isHidden = true
            }
//        let visibleIndexPaths = MenuforecastCollectionView.indexPathsForVisibleItems
//        print(visibleIndexPaths)
    }
    
   
    //MARK:- Fav Img Btn Tapped
    @IBAction func FavImgBtnTapped(_ sender: Any) {
        
        if favouriteImg.image == UIImage(named: "favourite_unselected"){
            if let userID = UserDefaults.standard.value(forKey: "userID"){
                call.callPostApi(apiFor: "makefavorite", parameters: ["user_id" : userID,"location_id":Location_ID,"image_id":"","Isimage":0]) { (response) in
                    if response.result.value != nil{
                        let value = response.result.value as! [String:Any]
                        let status = value["status"] as! String
                        if status == "success"{
                            self.favouriteImg.image = UIImage(named: "favourite_selected")
                            self.PresentAlert(message: "Location is in Favorites list now.", title: "SURFER Forecast")
                            if let location = self.beachLocation.text, let region = self.beachStateLocation.text{
                                self.TrackEvent.ADD_TO_FAVOURITES(CITY_NAME:location, COUNTRY_NAME:region )
                            }
                            needToRefresh = true
                            isSearched = false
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
                            self.favouriteImg.image = UIImage(named: "favourite_unselected")
                            self.PresentAlert(message: "Location is unfavorite now.", title: "SURFER Forecast")
                            if let location = self.beachLocation.text, let region = self.beachStateLocation.text{
                                self.TrackEvent.DELETE_FAVOURITES(CITY_NAME:location, COUNTRY_NAME:region )
                            }
                            needToRefresh = true
                            isSearched = false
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
    
    func removeArrData() {
        self.waveSG.removeAll()
        self.swell.removeAll()
        self.wind.removeAll()
        self.tide.removeAll()
        self.waterTemp.removeAll()
        self.weather.removeAll()
        self.weatherImg.removeAll()
        self.timeData.removeAll()
        self.dateAndDayData.removeAll()
        self.date.removeAll()
        self.day.removeAll()
        self.dateMatchingAlertArr.removeAll()
        self.windWaveHt.removeAll()
        self.waveSourceControl.selectedSegmentIndex = 0
        self.swellSourceControl.selectedSegmentIndex = 0
        self.secondaryswellSourceControl.selectedSegmentIndex = 0
        self.windSourceControl.selectedSegmentIndex = 0
        self.tempSourceControl.selectedSegmentIndex = 2
        self.tideSourceControl.selectedSegmentIndex = 0
     
    }
    
    func getHistoricalData(DateTimeStamp:Double,data_for:String) {
        self.view.showProgress()
        if self.loc_data.count != 0{
            self.latitude = self.loc_data["lattitude"] as? String
            self.longitude = self.loc_data["longittude"] as? String
            let locationname = self.loc_data["locationname"] as? String
            let region = self.loc_data["region"] as? String
            TrackEvent.DETAILS_PAGE_VISITED(CITY_NAME: locationname ?? "", COUNTRY_NAME: region ?? "")
            print(self.latitude as AnyObject)
            print(self.longitude as AnyObject)
            var locationid = Int()
            if self.loc_data["locationid"] as? Int != nil{
                locationid = self.loc_data["locationid"] as! Int
            }else if self.loc_data["locationid"] as? String != nil{
                locationid = Int(self.loc_data["locationid"] as! String)!
            }
            let actualTimeStamp = DateTimeStamp
            let stamp = actualTimeStamp.rounded(toPlaces: 0)
            let todaydate = stamp.getDateStringFromUTCWithFormat(Format: "yyyy-MM-dd")
            let params = "userid=\(USER_ID)&lat=\(self.latitude ?? "")&lon=\(self.longitude ?? "")&datetime=\(todaydate)&utctimestamp=\(Int(stamp))&data_for=\(data_for)&locationid=\(locationid)"
            //GetForecast_historicalDataWithSources
            //GetForecast_historicalData
            print(params)
            call.callGetApi(apiFor: "GetForecast_historicalDataWithSources", parameters: params) { (response) in
                if response.result.value != nil{
                    self.removeArrData()
                    let value = response.result.value as! NSDictionary
                    let status = value["status"] as! String
                    let timeZone = value["TimeZone"] as? Double ?? 0.0
                    if status == "success"{
                        let data = value["Data"] as! NSDictionary
                        let hourlyData = data["hours"] as! [NSDictionary]
                        self.HistoricalHourlyData = hourlyData
                        for (index,i) in hourlyData.enumerated(){
                            let windWaveDic = i["secondarySwellDirection"] as? [NSDictionary]
                            if windWaveDic?.count != 0{
                                let windWaveDir = windWaveDic?[0]["sg"] as? Double
                                self.windWaveDir.append(windWaveDir?.rounded(toPlaces: 2) ?? 0)
                            }else{
                                self.windWaveDir.append(0)
                            }
                            let secondarySwellHtdic = i["secondarySwellHeight"] as? [NSDictionary]
                            if secondarySwellHtdic?.count != 0{
                                let secondarySwellHt = secondarySwellHtdic?[0]["sg"] as? Double
                                self.windWaveHt.append(valueAppendToArray(valueType: "height", arrayof: secondarySwellHt ?? 0))
                            }else{
                                self.windWaveHt.append(0)
                            }
                            let windWavePerDic = i["secondarySwellPeriod"] as? [NSDictionary]
                            if windWavePerDic?.count != 0{
                                let windWavePer = windWavePerDic?[0]["sg"] as? Double
                                self.windWavePer.append(windWavePer?.rounded(toPlaces:1) ?? 0)
                            }else{
                                self.windWavePer.append(0)
                            }
                            let humidityDic = i["humidity"] as? [NSDictionary]
                            if humidityDic?.count != 0{
                                let humidity = humidityDic?[0]["sg"] as? Double
                                self.humidity.append(humidity?.rounded(toPlaces:1) ?? 0)
                            }else{
                                self.humidity.append(0)
                            }
                            let waveDirectionDic = i["waveDirection"] as? [NSDictionary]
                            if waveDirectionDic?.count != 0{
                                let waveDirection = waveDirectionDic?[0]["sg"] as? Double
                                self.surfDir.append(waveDirection?.rounded(toPlaces: 2) ?? 0)
                            }else{
                                self.surfDir.append(0)
                            }
                            let waveHeightDic = i["waveHeight"] as? [NSDictionary]
                            if waveHeightDic?.count != 0{
                                let waveHeight = waveHeightDic?[0]["sg"] as? Double
                                self.waveSG.append(valueAppendToArray(valueType: "height", arrayof: waveHeight ?? 0))
                            }else{
                                self.waveSG.append(0)
                            }
                            let wavePeriodDic = i["wavePeriod"] as? [NSDictionary]
                            if wavePeriodDic?.count != 0{
                                let wavePeriod = wavePeriodDic?[0]["sg"] as? Double
                                self.surfDura.append(wavePeriod?.rounded(toPlaces: 1) ?? 0)
                            }else{
                                self.surfDura.append(0)
                            }
                            let swellDirectionDic = i["swellDirection"] as? [NSDictionary]
                            if swellDirectionDic?.count != 0{
                                let swellDirection = swellDirectionDic?[0]["sg"] as? Double
                                self.swellDir.append(swellDirection?.rounded(toPlaces: 2) ?? 0)
                            }else{
                                self.swellDir.append(0)
                            }
                            let swellHeightDic = i["swellHeight"] as? [NSDictionary]
                            if swellHeightDic?.count != 0{
                                let swellHeight = swellHeightDic?[0]["sg"] as? Double
                                self.swell.append(valueAppendToArray(valueType: "height", arrayof: swellHeight ?? 0))
                            }else{
                                self.swell.append(0)
                            }
                            let swellPeriodDic = i["swellPeriod"] as? [NSDictionary]
                            if swellPeriodDic?.count != 0{
                                let swellPeriod = swellPeriodDic?[0]["sg"] as? Double
                                self.swellDura.append(swellPeriod?.rounded(toPlaces: 1) ?? 0)
                            }else{
                                self.swellDura.append(0)
                            }
                            let windSpeedDic = i["windSpeed"] as? [NSDictionary]
                            if windSpeedDic?.count != 0{
                                let windSpeed = windSpeedDic?[0]["sg"] as? Double
                                self.wind.append(valueAppendToArray(valueType: "speed", arrayof: windSpeed ?? 0))
                            }else{
                                self.wind.append(0)
                            }
                            let windDirectionDic = i["windDirection"] as? [NSDictionary]
                            if windDirectionDic?.count != 0{
                                let windDirection = windDirectionDic?[0]["sg"] as? Double
                                self.windDir.append(windDirection?.rounded(toPlaces: 2) ?? 0)
                            }else{
                                self.windDir.append(0)
                            }
                            let seaLevelDic = i["seaLevel"] as? [NSDictionary]
                            if seaLevelDic?.count != 0{
                                let seaLevel = seaLevelDic?[0]["sg"] as? Double
                                self.tide.append(valueAppendToArray(valueType: "height", arrayof: seaLevel ?? 0))
                            }else{
                                self.tide.append(0)
                            }
                            let waterTemperatureDic = i["waterTemperature"] as? [NSDictionary]
                            if waterTemperatureDic?.count != 0{
                                let waterTemperature = waterTemperatureDic?[0]["meto"] as? Double
                                self.waterTemp.append(valueAppendToArray(valueType: "temp", arrayof: waterTemperature ?? 0))
                            }else{
                                self.waterTemp.append(0)
                            }
                            let airTemperatureDic = i["airTemperature"] as? [NSDictionary]
                            if airTemperatureDic?.count != 0{
                                let airTemperature = airTemperatureDic?[0]["meto"] as? Double
                                self.weather.append(valueAppendToArray(valueType: "temp", arrayof: airTemperature ?? 0))
                            }else{
                                self.weather.append(0)
                            }
                            let weatherTxt = i["WeatherStatement"] as? String
                            self.weatherText.append(weatherTxt ?? "")
                            let ImgUrl = i["WeatherImage"] as? String
                            self.weatherImg.append(ImgUrl ?? "")
                            let date = i["time"] as? String ?? ""
                            
                            if dataFor == "year"{
                                let strindex = StringToDate(dateString: date,Format: "yyyy-MM-dd'T'HH:mm:ss")
                              let month = strindex?.getMonth()
                                self.timeData.append(month ?? "")
                                self.dateAndDayData.append("")
                                self.date.append("")
                                self.day.append("")
                                let today = (self.myDatepicker.date).getMonth()
                                self.dateMatchingAlertArr.append("")
                                if today == month{
                                    self.todayIndexPath = index
                                }
                            }else if dataFor == "month"{
                                let dateWithoutGMT = getGMTdateTime(dateString: date, timeZone: timeZone)
                                let day = ChangeDateFormat(date: dateWithoutGMT, FromFormat: "yyyy-MM-dd'T'HH:mm:ss", ToFormat: "EEEE")
                                self.day.append(day)
                                let myStringArr = dateWithoutGMT.components(separatedBy: "T")
                                let dat = myStringArr[0]
                                self.date.append(dat)
                                if let date = StringToDate(dateString: dat,Format: "yyyy-MM-dd") {
                                    let strDate = date.getDay()
                                    let strmonth = date.getMonth()
                                    let today = (self.myDatepicker.date).getDay()
                                    let alertDate = date.getDateStringFromDate(Format: "EEEE, MMMM d, yyyy")
                                    self.dateMatchingAlertArr.append(alertDate)
                                    if today == strDate{
                                        self.todayIndexPath = index
                                    }
                                    self.timeData.append(strDate)
                                    self.dateAndDayData.append(strmonth)
                                }else{
                                    print("There was an error decoding the string")
                                    self.timeData.append("")
                                    self.dateAndDayData.append("")
                                }
                            }else{
                                let dateWithoutGMT = getGMTdateTime(dateString: date, timeZone: timeZone)
                                let day = ChangeDateFormat(date: dateWithoutGMT, FromFormat: "yyyy-MM-dd'T'HH:mm:ss", ToFormat: "EEEE")
                                self.day.append(day)
                                let myStringArr = dateWithoutGMT.components(separatedBy: "T")
                                let dat = myStringArr[0]
                                self.date.append(dat)
                                let today = (self.myDatepicker.date).getDateStringFromDate(Format: "yyyy-MM-dd'T'HH:mm:ss")
                                if today.prefix(13) == dateWithoutGMT.prefix(13){
                                    self.todayIndexPath = index
                                }
                                if let date = StringToDate(dateString: dat,Format: "yyyy-MM-dd") {
                                    let alertDate = date.getDateStringFromDate(Format:"EEEE, MMMM d, yyyy")
                                    self.dateMatchingAlertArr.append(alertDate)
                                    let strDate = date.getDay()
                                    let strmonth = date.getMonth()
                                    let string = "\(strmonth) \(strDate)"
                                    self.dateAndDayData.append(string)
                                }else{
                                    print("There was an error decoding the string")
                                    self.dateAndDayData.append("")
                                }
                                if UNITS == "Metric"{
                                    if dateWithoutGMT.contains("T"){
                                        let myStringArr = dateWithoutGMT.components(separatedBy: "T")
                                        let dat = myStringArr[1]
                                        let index = dat.index(dat.startIndex,offsetBy:5)
                                        let time = dat.prefix(upTo: index)
                                        self.timeData.append(String(time))
                                    }else{
                                        self.timeData.append("")
                                    }
                                    }else{
                                    if let time = StringToDate(dateString: dateWithoutGMT,Format: "yyyy-MM-dd'T'HH:mm:ss") {
                                        let amPmTime = time.getDateStringFromDate(Format: "h:mm a")
                                        self.timeData.append(String(amPmTime))
                                    }else{
                                        print("There was an error decoding the string")
                                        self.timeData.append("")
                                    }
                                       }
                            }
                        }
                        self.GetCurrentWeather()
                        self.forecastCollectionView.reloadData()
                        self.MenuforecastCollectionView.reloadData()
                        lastTimeInterval = 0
                        if self.todayIndexPath <= self.timeData.count - 1  && self.todayIndexPath >= 0{
                            let indexpath = NSIndexPath(item: self.todayIndexPath, section: 0)
                            self.forecastCollectionView.scrollToItem(at: indexpath as IndexPath, at: .centeredHorizontally, animated: true)
                            self.MenuforecastCollectionView.scrollToItem(at: indexpath as IndexPath, at: .centeredHorizontally, animated: true)
                            self.collectDataForAlert(index:self.todayIndexPath)
                        }else{
                            self.todayIndexPath = self.timeData.count - 1
                        }
                        self.view.dismissProgress()
                    }else{
                        self.view.dismissProgress()
                        self.PresentAlert(message:"No record found.", title: "SURFER Forecast")
                    }
                }else{
                    self.forecastCollectionView.reloadData()
                    self.MenuforecastCollectionView.reloadData()
                    self.PresentAlert(message: "Could not connect.", title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
            }
        }else{
            view.dismissProgress()
            self.forecastCollectionView.reloadData()
            self.MenuforecastCollectionView.reloadData()
        }
    }
    //MARK: Scroll to item for menu
    func ScrollToItemForMenu() {
        if self.todayIndexPath <= self.timeData.count - 1  && self.todayIndexPath >= 0{
            let indexpath = IndexPath(item: self.todayIndexPath, section: 0)
            self.forecastCollectionView.scrollToItem(at: indexpath , at: .centeredHorizontally, animated: true)
            self.MenuforecastCollectionView.scrollToItem(at: indexpath , at: .centeredHorizontally, animated: true)
            self.collectDataForAlert(index:self.todayIndexPath)
        }else{
            self.todayIndexPath = self.timeData.count - 1
        }
    }
    //MARK: Put data in dictionary for other sources
    func putDatainEachSource(source:String,needdatafor:String) {
        
        if needdatafor == "secondarySwell"{
            self.windWaveHt.removeAll()
            self.windWaveDir.removeAll()
            self.windWavePer.removeAll()
            for (_,i) in HistoricalHourlyData.enumerated(){
                let windWaveDic = i["secondarySwellDirection"] as? [NSDictionary]
                if windWaveDic?.count != 0{
                    let windWaveDir = windWaveDic?[0][source] as? Double
                    self.windWaveDir.append(windWaveDir?.rounded(toPlaces: 2) ?? 0)
                }else{
                    self.windWaveDir.append(0)
                }
                let secondarySwellHtdic = i["secondarySwellHeight"] as? [NSDictionary]
                if secondarySwellHtdic?.count != 0{
                    let secondarySwellHt = secondarySwellHtdic?[0][source] as? Double
                    self.windWaveHt.append(valueAppendToArray(valueType: "height", arrayof: secondarySwellHt ?? 0))
                }else{
                    self.windWaveHt.append(0)
                }
                let windWavePerDic = i["secondarySwellPeriod"] as? [NSDictionary]
                if windWavePerDic?.count != 0{
                    let windWavePer = windWavePerDic?[0][source] as? Double
                    self.windWavePer.append(windWavePer?.rounded(toPlaces:1) ?? 0)
                }else{
                    self.windWavePer.append(0)
                }
            }
            self.forecastCollectionView.reloadData()
            self.MenuforecastCollectionView.reloadData()
        }else if needdatafor == "wave"{
            self.waveSG.removeAll()
            self.surfDir.removeAll()
            self.surfDura.removeAll()
            for (_,i) in HistoricalHourlyData.enumerated(){
                let waveDirectionDic = i["waveDirection"] as? [NSDictionary]
                if waveDirectionDic?.count != 0{
                    let waveDirection = waveDirectionDic?[0][source] as? Double
                    self.surfDir.append(waveDirection?.rounded(toPlaces: 2) ?? 0)
                }else{
                    self.surfDir.append(0)
                }
                let waveHeightDic = i["waveHeight"] as? [NSDictionary]
                if waveHeightDic?.count != 0{
                    let waveHeight = waveHeightDic?[0][source] as? Double
                    self.waveSG.append(valueAppendToArray(valueType: "height", arrayof: waveHeight ?? 0))
                }else{
                    self.waveSG.append(0)
                }
                let wavePeriodDic = i["wavePeriod"] as? [NSDictionary]
                if wavePeriodDic?.count != 0{
                    let wavePeriod = wavePeriodDic?[0][source] as? Double
                    self.surfDura.append(wavePeriod?.rounded(toPlaces: 1) ?? 0)
                }else{
                    self.surfDura.append(0)
                }
            }
            self.forecastCollectionView.reloadData()
            self.MenuforecastCollectionView.reloadData()
        }else if needdatafor == "swell"{
            self.swell.removeAll()
            self.swellDir.removeAll()
            self.swellDura.removeAll()
            for (_,i) in HistoricalHourlyData.enumerated(){
                let swellDirectionDic = i["swellDirection"] as? [NSDictionary]
                if swellDirectionDic?.count != 0{
                    let swellDirection = swellDirectionDic?[0][source] as? Double
                    self.swellDir.append(swellDirection?.rounded(toPlaces: 2) ?? 0)
                }else{
                    self.swellDir.append(0)
                }
                let swellHeightDic = i["swellHeight"] as? [NSDictionary]
                if swellHeightDic?.count != 0{
                    let swellHeight = swellHeightDic?[0][source] as? Double
                    self.swell.append(valueAppendToArray(valueType: "height", arrayof: swellHeight ?? 0))
                }else{
                    self.swell.append(0)
                }
                let swellPeriodDic = i["swellPeriod"] as? [NSDictionary]
                if swellPeriodDic?.count != 0{
                    let swellPeriod = swellPeriodDic?[0][source] as? Double
                    self.swellDura.append(swellPeriod?.rounded(toPlaces: 1) ?? 0)
                }else{
                    self.swellDura.append(0)
                }
            }
            self.forecastCollectionView.reloadData()
            self.MenuforecastCollectionView.reloadData()
        }else if needdatafor == "humidity"{
            self.humidity.removeAll()
            for (_,i) in HistoricalHourlyData.enumerated(){
                let humidityDic = i["humidity"] as? [NSDictionary]
                if humidityDic?.count != 0{
                    let humidity = humidityDic?[0][source] as? Double
                    self.humidity.append(humidity?.rounded(toPlaces:1) ?? 0)
                }else{
                    self.humidity.append(0)
                }
            }
            self.forecastCollectionView.reloadData()
            self.MenuforecastCollectionView.reloadData()
        }else if needdatafor == "wind"{
            self.wind.removeAll()
            self.windDir.removeAll()
            for (_,i) in HistoricalHourlyData.enumerated(){
                let windSpeedDic = i["windSpeed"] as? [NSDictionary]
                if windSpeedDic?.count != 0{
                    let windSpeed = windSpeedDic?[0][source] as? Double
                    self.wind.append(valueAppendToArray(valueType: "speed", arrayof: windSpeed ?? 0))
                }else{
                    self.wind.append(0)
                }
                let windDirectionDic = i["windDirection"] as? [NSDictionary]
                if windDirectionDic?.count != 0{
                    let windDirection = windDirectionDic?[0][source] as? Double
                    self.windDir.append(windDirection?.rounded(toPlaces: 2) ?? 0)
                }else{
                    self.windDir.append(0)
                }
            }
            self.forecastCollectionView.reloadData()
            self.MenuforecastCollectionView.reloadData()
        }else if needdatafor == "seaLevel"{
            self.tide.removeAll()
            for (_,i) in HistoricalHourlyData.enumerated(){
                let seaLevelDic = i["seaLevel"] as? [NSDictionary]
                if seaLevelDic?.count != 0{
                    let seaLevel = seaLevelDic?[0][source] as? Double
                    self.tide.append(valueAppendToArray(valueType: "height", arrayof: seaLevel ?? 0))
                }else{
                    self.tide.append(0)
                }
            }
            self.forecastCollectionView.reloadData()
            self.MenuforecastCollectionView.reloadData()
        }else if needdatafor == "temperature"{
            self.waterTemp.removeAll()
            self.weather.removeAll()
            for (_,i) in HistoricalHourlyData.enumerated(){
                let waterTemperatureDic = i["waterTemperature"] as? [NSDictionary]
                if waterTemperatureDic?.count != 0{
                    let waterTemperature = waterTemperatureDic?[0][source] as? Double
                    self.waterTemp.append(valueAppendToArray(valueType: "temp", arrayof: waterTemperature ?? 0))
                }else{
                    self.waterTemp.append(0)
                }
                let airTemperatureDic = i["airTemperature"] as? [NSDictionary]
                if airTemperatureDic?.count != 0{
                    let airTemperature = airTemperatureDic?[0][source] as? Double
                    self.weather.append(valueAppendToArray(valueType: "temp", arrayof: airTemperature ?? 0))
                }else{
                    self.weather.append(0)
                }
            }
            self.forecastCollectionView.reloadData()
            self.MenuforecastCollectionView.reloadData()
        }
    }
    // MARK: - GET Alert
    func getAlert(){
        call.callPostApi(apiFor: "Getallalerts", parameters: ["user_id":"\(USER_ID)"]) { (response) in
            if response.result.value != nil{
                self.allAlertsDate.removeAll()
                let value = response.result.value as! [String:AnyObject]
                let status = value["status"] as! String
                if status == "success"{
                    let data = value["Trigger_data"] as! [NSDictionary]
                    for i in data{
                        let alertDate = i["AlertDate"] as! String
                        let percent = i["Percentage"] as! Int
                        let locid = i["locationid"] as! Int
                        if locid == Int(self.Location_ID){
                            self.allAlertsDate.updateValue("\(percent)", forKey: alertDate)
                        }
                    }
                    self.forecastCollectionView.reloadData()
                    self.MenuforecastCollectionView.reloadData()
                }else{
                    self.forecastCollectionView.reloadData()
                    self.MenuforecastCollectionView.reloadData()
                    _ = value["Message"] as! String
                    //   self.PresentAlert(message: Message, title: "SURFER Forecast")
                }
            }else{
                
                //   self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.forecastCollectionView.reloadData()
                self.MenuforecastCollectionView.reloadData()
                self.view.dismissProgress()
            }
        }
    }
    //MARK:- SETUP LOCATION DETAIL
    func GetCurrentWeather() {
        //self.view.showProgress()
        if self.loc_data.count != 0{
            self.latitude = self.loc_data["lattitude"] as? String
            self.longitude = self.loc_data["longittude"] as? String
        }else{
            view.dismissProgress()
            self.forecastCollectionView.reloadData()
            self.MenuforecastCollectionView.reloadData()
        }
        
        // let Url=URL(string:"https://www.windy.com/\(self.latitude ?? "-38.753")/\(self.longitude ?? "143.371")/waves?waves,32.752,-117.266,11,m:ezPacTI")
        let Url = URL(string: "https://embed.windy.com/embed2.html?lat=\(self.latitude ?? "-38.753")&lon=\(self.longitude ?? "143.371")&zoom=8&level=surface&overlay=gust&menu=remove&message=true&marker=&calendar=&pressure=&type=map&location=coordinates&detail=&detailLat=\(self.latitude ?? "-38.753")&detailLon=\(self.longitude ?? "143.371")&metricWind=default&metricTemp=default&radarRange=-1")
        self.web_view.navigationDelegate = self
        let urlRequest = URLRequest.init(url:Url!)
        self.web_view.load(urlRequest)
        let param = "userid=\(USER_ID)&lat=\(self.latitude ?? "33.420000000000002")&lon=\(self.longitude ?? "-117.62")"
        call.callGetApi(apiFor:"GetForecast_CurrentWeather", parameters: param) { (response) in
            if response.result.value != nil{
                let value = response.result.value as! [String:Any]
                let status = value["status"] as? String
                if status == "success"{
                    self.loc_data = value["CurrentWeather"] as! NSDictionary
                }else{
                    self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
            }
            let i = self.loc_data
            
            let beachloc = i["locationname"] as? String
            self.Location_ID = i["locationid"] as? String ?? ""
            self.locationname = beachloc ?? ""
            let beachstatusloc = i["region"] as? String
            let isFav = i["favlocation"] as? Bool
            self.favouriteImg.image = isFav == true ? UIImage(named: "favourite_selected") : UIImage(named: "favourite_unselected")
            self.beachLocation.text = beachloc
            self.beachStateLocation.text = beachstatusloc
            if self.timeData.count != 0{
                self.SetupDataOnTap(index:self.todayIndexPath)
            }
            self.getAlert()
            
        }
    }
    //MARK: Set up Data On Tap
    func SetupDataOnTap(index:Int) {
        let air = weather[index]
        // let aitTemp = Double(air)
        if UNITS == "Metric"{
            self.airTemperatureLbl.text = "\(air)°C"
        }else{
            self.airTemperatureLbl.text = "\(air)°F"
        }
        let water = waterTemp[index]
        //        let waterTemp = Double(water)
        if UNITS == "Metric"{
            self.waterTemperatureLbl.text = "\(water)°C"
        }else{
            self.waterTemperatureLbl.text = "\(water)°F"
        }
        let waveDir = surfDir[index]
        let waveD = Get_Direction(Direction_in_Degree: waveDir)
        
        let waveHt = waveSG[index]
        
        let waveper = surfDura[index]
        if UNITS == "Metric"{
            self.waveDescriptionLbl.text = "\(waveHt)Mt \(waveD) \(waveper)s"
        }else{
            self.waveDescriptionLbl.text = "\(waveHt)FT \(waveD) \(waveper)s"
        }
        let swellval = swellDir[index]
        let swlDir = Get_Direction(Direction_in_Degree: swellval )
        let swlHt = swell[index]
        let swlper = swellDura[index]
        if UNITS == "Metric"{
            self.swellDescriptionLbl.text = "\(swlHt)Mt \(swlDir) \(swlper)s"
        }else{
            self.swellDescriptionLbl.text = "\(swlHt)FT \(swlDir) \(swlper)s"
        }
        let windDi = windDir[index]
        let windD = Get_Direction(Direction_in_Degree: windDi )
        let windSp = wind[index]
        if UNITS == "Metric"{
            self.windDescriptionLbl.text = "\(windSp)mt/s \(windD)"
        }else{
            self.windDescriptionLbl.text = "\(windSp)mi/h \(windD)"
        }
        let Weather = weatherText[index]
        self.currentweatherLbl.text = Weather
        let Weatherimage = weatherImg[index]
        self.currentWeatherImg.sd_setImage(with: URL(string:Weatherimage), placeholderImage: UIImage(named: "weather"), options: .continueInBackground, completed: nil)
        //seaLevel/tide
        let seaLevel = tide[index]
        var seaLev = Double()
        if index>0&&index<=tide.count-1{
            //            print(index)
            //            let lastDaySeaLevel = tide[index-1]
            //            let thisDaySeaLevel = tide[index]
            //            seaLev = thisDaySeaLevel - lastDaySeaLevel
            seaLev = seaLevel
        }else{
            seaLev = seaLevel
        }
        
        if UNITS == "Metric"{
            if seaLev < 0.0{
                self.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Falling"
                self.tideimg.transform = CGAffineTransform.identity
            }else{
                self.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Rising"
                self.tideimg.transform = CGAffineTransform(rotationAngle: .pi)
            }
        }else{
            if seaLev < 0.0{
                self.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))ft Falling"
                self.tideimg.transform = CGAffineTransform.identity
            }else{
                self.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))ft Rising"
                self.tideimg.transform = CGAffineTransform(rotationAngle: .pi)
            }
        }
        
    }
    // MARK: - ACTIONS
    func addTapGestToObj(){
        let tap :UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(DismissKeyboard))
        view.addGestureRecognizer(tap)
        tap.cancelsTouchesInView = false
    }
    
    @objc func DismissKeyboard() {
        self.infoViewforWaveSwell.isHidden = true
        
    }
    
    @IBAction func waveInfoBtn(_ sender: Any) {
        infoforWaveSwellLBl.text = "Our 'wave' heights(surf heights)  are an attempt to give you an idea of how big the actual waves on the beach will be."
        if self.infoViewforWaveSwell.isHidden == true{
            self.infoViewforWaveSwell.isHidden = false
        }else{
            self.infoViewforWaveSwell.isHidden = true
        }
    }
    @IBAction func swellInfoBtn(_ sender: Any) {
        infoforWaveSwellLBl.text = "A great deal of the wave information you'll see on SURFER Forecast and elsewhere will be 'swell height' - that is the height of unbroken waves as they approach the beach in deep water. As these swells approach the beach they change in shape and size and start to form into breaking waves that are surf heights."
        if self.infoViewforWaveSwell.isHidden == true{
            self.infoViewforWaveSwell.isHidden = false
        }else{
            self.infoViewforWaveSwell.isHidden = true
        }
    }
    @IBAction func datePickerValueChanged(_ sender: Any) {
        dateFromCalendar = self.myDatepicker.date.timeIntervalSince1970
        if PickerIsActiveFor == "year"{
            let year: String = (self.myDatepicker.date).getYear()
            DateLbl.text = year
            MenuDateLbl.text = year
            
        }else if PickerIsActiveFor == "month"{
            let year: String = (self.myDatepicker.date).getYear()
            let mon: String = (self.myDatepicker.date).getMonth()
            DateLbl.text = "\(mon) \(year)"
            MenuDateLbl.text = "\(mon) \(year)"
        }else if PickerIsActiveFor == "week"{
            
            let date = self.myDatepicker.date
            
            if date < self.myDatepicker.maximumDate! {
                //last date
                let pickeddate = self.myDatepicker.date
                let backdate = pickeddate.subtract(years: 0, months: 0, days:7, hours: 0, minutes: 0, seconds: 0)
                let day1: String = backdate!.getDay()
                let mon1: String = backdate!.getMonth()
                let year1: String = backdate!.getYear()
                
                let forwarddate = pickeddate.add(years: 0, months: 0, days: 7, hours: 0, minutes: 0, seconds: 0)
                let day2: String = forwarddate!.getDay()
                let mon2: String = forwarddate!.getMonth()
                let year2: String = forwarddate!.getYear()
                
                DateLbl.text = "\(mon1) \(day1) \(year1) - \(mon2) \(day2) \(year2)"
                MenuDateLbl.text = "\(mon1) \(day1) \(year1) - \(mon2) \(day2) \(year2)"
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.subtract(years: 0, months: 0, days: 7, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
        }else{
            let dat = self.myDatepicker.date
            let day: String = dat.getDay()
            let mon: String = dat.getMonth()
            let year: String = dat.getYear()
            DateLbl.text = "\(mon) \(day) \(year)"
            MenuDateLbl.text = "\(mon) \(day) \(year)"
        }
        
    }
    @IBAction func YearBtnAction(_ sender: Any) {
        PickerIsActiveFor = "year"
        self.timeLBl.text = "Month"
        myDatepicker.datePickerMode = .date
        rightArrowBtn.isUserInteractionEnabled = true
        leftArrowBtn.isUserInteractionEnabled = true
        rightArrowBtn.backgroundColor = .clear
        leftArrowBtn.backgroundColor = .clear
        yearBtn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        yearBtn.isUserInteractionEnabled = false
        monthBtn.isUserInteractionEnabled = true
        weekBtn.isUserInteractionEnabled = true
        todayBtn.isUserInteractionEnabled = true
        monthBtn.backgroundColor = .clear
        weekBtn.backgroundColor = .clear
        todayBtn.backgroundColor = .clear
        yearV2Btn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        yearV2Btn.isUserInteractionEnabled = false
        monthV2Btn.isUserInteractionEnabled = true
        weekV2Btn.isUserInteractionEnabled = true
        todayV2Btn.isUserInteractionEnabled = true
        monthV2Btn.backgroundColor = .clear
        weekV2Btn.backgroundColor = .clear
        todayV2Btn.backgroundColor = .clear
        let year: String = (self.myDatepicker.date).getYear()
        DateLbl.text = year
        MenuDateLbl.text = year
        dataFor = "year"
        getHistoricalData(DateTimeStamp: dateFromCalendar, data_for: "year")
        
    }
    @IBAction func MonthBtnAction(_ sender: Any) {
        PickerIsActiveFor = "month"
        self.timeLBl.text = "Day"
        myDatepicker.datePickerMode = .date
        rightArrowBtn.isUserInteractionEnabled = true
        leftArrowBtn.isUserInteractionEnabled = true
        rightArrowBtn.backgroundColor = .clear
        leftArrowBtn.backgroundColor = .clear
        yearBtn.backgroundColor = .clear
        monthBtn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        weekBtn.backgroundColor = .clear
        todayBtn.backgroundColor = .clear
        yearBtn.isUserInteractionEnabled = true
        monthBtn.isUserInteractionEnabled = false
        weekBtn.isUserInteractionEnabled = true
        todayBtn.isUserInteractionEnabled = true
        yearV2Btn.backgroundColor = .clear
        monthV2Btn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        weekV2Btn.backgroundColor = .clear
        todayV2Btn.backgroundColor = .clear
        yearV2Btn.isUserInteractionEnabled = true
        monthV2Btn.isUserInteractionEnabled = false
        weekV2Btn.isUserInteractionEnabled = true
        todayV2Btn.isUserInteractionEnabled = true
        let year: String = (self.myDatepicker.date).getYear()
        let mon: String = (self.myDatepicker.date).getMonth()
        DateLbl.text = "\(mon) \(year)"
        MenuDateLbl.text = "\(mon) \(year)"
        dataFor = "month"
        getHistoricalData(DateTimeStamp: dateFromCalendar, data_for: "month")
        
    }
    @IBAction func WeekBtnAction(_ sender: Any) {
        PickerIsActiveFor = "week"
        self.timeLBl.text = "Time"
        myDatepicker.datePickerMode = .date
        rightArrowBtn.isUserInteractionEnabled = true
        leftArrowBtn.isUserInteractionEnabled = true
        rightArrowBtn.backgroundColor = .clear
        leftArrowBtn.backgroundColor = .clear
        yearBtn.backgroundColor = .clear
        monthBtn.backgroundColor = .clear
        weekBtn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        todayBtn.backgroundColor = .clear
        yearBtn.isUserInteractionEnabled = true
        monthBtn.isUserInteractionEnabled = true
        weekBtn.isUserInteractionEnabled = false
        todayBtn.isUserInteractionEnabled = true
        yearV2Btn.backgroundColor = .clear
        monthV2Btn.backgroundColor = .clear
        weekV2Btn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        todayV2Btn.backgroundColor = .clear
        yearV2Btn.isUserInteractionEnabled = true
        monthV2Btn.isUserInteractionEnabled = true
        weekV2Btn.isUserInteractionEnabled = false
        todayV2Btn.isUserInteractionEnabled = true
        let pickerdate = self.myDatepicker.date
        
        //last date
        
        let backdate = pickerdate.subtract(years: 0, months: 0, days: 7, hours: 0, minutes: 0, seconds: 0)
        let day1: String = backdate!.getDay()
        let mon1: String = backdate!.getMonth()
        let year1: String = backdate!.getYear()
        
        let forwarddate = pickerdate.add(years: 0, months: 0, days: 7, hours: 0, minutes: 0, seconds: 0)
        let day2: String = forwarddate!.getDay()
        let mon2: String = forwarddate!.getMonth()
        let year2: String = forwarddate!.getYear()
        DateLbl.text = "\(mon1) \(day1) \(year1) - \(mon2) \(day2) \(year2)"
        MenuDateLbl.text = "\(mon1) \(day1) \(year1) - \(mon2) \(day2) \(year2)"
        dataFor = "week"
        getHistoricalData(DateTimeStamp: dateFromCalendar, data_for: "week")
        
    }
    @IBAction func todayBtnAction(_ sender: Any) {
        PickerIsActiveFor = "Day"
        self.timeLBl.text = "Time"
        myDatepicker.datePickerMode = .date
        myDatepicker.date = Date()
        rightArrowBtn.isUserInteractionEnabled = true
        leftArrowBtn.isUserInteractionEnabled = true
        rightArrowBtn.backgroundColor = .clear
        leftArrowBtn.backgroundColor = .clear
        yearBtn.backgroundColor = .clear
        monthBtn.backgroundColor = .clear
        weekBtn.backgroundColor = .clear
        todayBtn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        yearBtn.isUserInteractionEnabled = true
        monthBtn.isUserInteractionEnabled = true
        weekBtn.isUserInteractionEnabled = true
        todayBtn.isUserInteractionEnabled = false
        yearV2Btn.backgroundColor = .clear
        monthV2Btn.backgroundColor = .clear
        weekV2Btn.backgroundColor = .clear
        todayV2Btn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        yearV2Btn.isUserInteractionEnabled = true
        monthV2Btn.isUserInteractionEnabled = true
        weekV2Btn.isUserInteractionEnabled = true
        todayV2Btn.isUserInteractionEnabled = false
        let dat = self.myDatepicker.date
        let year: String = dat.getYear()
        let day: String = dat.getDay()
        let mon: String = dat.getMonth()
        DateLbl.text = "\(mon) \(day) \(year)"
        MenuDateLbl.text = "\(mon) \(day) \(year)"
        dataFor = "Day"
        getHistoricalData(DateTimeStamp: dateFromCalendar, data_for: "Day")
    }
    
    @IBAction func datePickerDone(_ sender: Any) {
        dateFromCalendar = self.myDatepicker.date.timeIntervalSince1970
        getHistoricalData(DateTimeStamp: dateFromCalendar, data_for: dataFor)
        UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
            self.pickerViewHeight.constant = 0
            self.calendarView.isHidden = true
            self.view.layoutIfNeeded()
        }, completion: nil)
    }
    
    @IBAction func rightArrowDate(_ sender: Any) {
        if PickerIsActiveFor == "year"{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.add(years: 1, months: 0, days: 0, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! < self.myDatepicker.maximumDate!{
                let year: String = date!.getYear()
                dateFromCalendar = self.myDatepicker.date.timeIntervalSince1970
                getHistoricalData(DateTimeStamp: dateFromCalendar, data_for: "year")
                DateLbl.text = year
                MenuDateLbl.text = year
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.subtract(years: 1, months: 0, days: 0, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
            
        }else if PickerIsActiveFor == "month"{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.add(years: 0, months: 1, days: 0, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! < self.myDatepicker.maximumDate! {
                let year: String = date!.getYear()
                let mon: String = date!.getMonth()
                DateLbl.text = "\(mon) \(year)"
                MenuDateLbl.text = "\(mon) \(year)"
                dateFromCalendar = self.myDatepicker.date.timeIntervalSince1970
                getHistoricalData(DateTimeStamp: dateFromCalendar, data_for: "month")
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.subtract(years: 0, months: 1, days: 0, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
        }else if PickerIsActiveFor == "week"{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.add(years: 0, months: 0, days: 1, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! < self.myDatepicker.maximumDate! {
                //last date
                let pickeddate = self.myDatepicker.date
                let backdate = pickeddate.subtract(years: 0, months: 0, days:7, hours: 0, minutes: 0, seconds: 0)
                let day1: String = backdate!.getDay()
                let mon1: String = backdate!.getMonth()
                let year1: String = backdate!.getYear()
                
                let forwarddate = pickeddate.add(years: 0, months: 0, days: 7, hours: 0, minutes: 0, seconds: 0)
                let day2: String = forwarddate!.getDay()
                let mon2: String = forwarddate!.getMonth()
                let year2: String = forwarddate!.getYear()
                DateLbl.text = "\(mon1) \(day1) \(year1) - \(mon2) \(day2) \(year2)"
                MenuDateLbl.text = "\(mon1) \(day1) \(year1) - \(mon2) \(day2) \(year2)"
                dateFromCalendar = self.myDatepicker.date.timeIntervalSince1970
                getHistoricalData(DateTimeStamp: dateFromCalendar, data_for: "week")
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.subtract(years: 0, months: 0, days: 1, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
        }else{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.add(years: 0, months: 0, days: 1, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! < self.myDatepicker.maximumDate! {
                let year: String = date!.getYear()
                let day: String = date!.getDay()
                let mon: String = date!.getMonth()
                DateLbl.text = "\(mon) \(day) \(year)"
                MenuDateLbl.text = "\(mon) \(day) \(year)"
                dateFromCalendar = self.myDatepicker.date.timeIntervalSince1970
                getHistoricalData(DateTimeStamp: dateFromCalendar, data_for: "Day")
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.subtract(years: 0, months: 0, days: 1, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
        }
    }
    
    @IBAction func leftArrowDate(_ sender: Any) {
        if PickerIsActiveFor == "year"{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.subtract(years: 1, months: 0, days: 0, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! > self.myDatepicker.minimumDate! {
                let year: String = date!.getYear()
                DateLbl.text = year
                MenuDateLbl.text = year
                dateFromCalendar = self.myDatepicker.date.timeIntervalSince1970
                getHistoricalData(DateTimeStamp: dateFromCalendar, data_for: "year")
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.add(years: 1, months: 0, days: 0, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
        }else if PickerIsActiveFor == "month"{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.subtract(years: 0, months: 1, days: 0, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! > self.myDatepicker.minimumDate! {
                let year: String = date!.getYear()
                let mon: String = date!.getMonth()
                DateLbl.text = "\(mon) \(year)"
                MenuDateLbl.text = "\(mon) \(year)"
                dateFromCalendar = self.myDatepicker.date.timeIntervalSince1970
                getHistoricalData(DateTimeStamp: dateFromCalendar, data_for: "month")
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.add(years: 0, months: 1, days: 0, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
        }else if PickerIsActiveFor == "week"{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.subtract(years: 0, months: 0, days: 1, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! > self.myDatepicker.minimumDate! {
                //last date
                let pickeddate = self.myDatepicker.date
                let backdate = pickeddate.subtract(years: 0, months: 0, days:7, hours: 0, minutes: 0, seconds: 0)
                let day1: String = backdate!.getDay()
                let mon1: String = backdate!.getMonth()
                let year1: String = backdate!.getYear()
                
                let forwarddate = pickeddate.add(years: 0, months: 0, days: 7, hours: 0, minutes: 0, seconds: 0)
                let day2: String = forwarddate!.getDay()
                let mon2: String = forwarddate!.getMonth()
                let year2: String = forwarddate!.getYear()
                
                DateLbl.text = "\(mon1) \(day1) \(year1) - \(mon2) \(day2) \(year2)"
                MenuDateLbl.text = "\(mon1) \(day1) \(year1) - \(mon2) \(day2) \(year2)"
                dateFromCalendar = self.myDatepicker.date.timeIntervalSince1970
                getHistoricalData(DateTimeStamp: dateFromCalendar, data_for: "week")
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.add(years: 0, months: 0, days: 1, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
        }else{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.subtract(years: 0, months: 0, days: 1, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! > self.myDatepicker.minimumDate! {
                let year: String = date!.getYear()
                let day: String = date!.getDay()
                let mon: String = date!.getMonth()
                DateLbl.text = "\(mon) \(day) \(year)"
                MenuDateLbl.text = "\(mon) \(day) \(year)"
                dateFromCalendar = self.myDatepicker.date.timeIntervalSince1970
                getHistoricalData(DateTimeStamp: dateFromCalendar, data_for: "Day")
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.add(years: 0, months: 0, days: 1, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
        }
    }
    
    @IBAction func calendarBtnAction(_ sender: Any) {
        UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
            if self.pickerViewHeight.constant == 0  {
                self.calendarView.isHidden = false
                self.pickerViewHeight.constant = 260
            }else{
                self.pickerViewHeight.constant = 0
                self.calendarView.isHidden = true
            }
            self.view.layoutIfNeeded()
        }, completion: nil)
    }
    
    @IBAction func BackBtnActioon(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func HistoricalBtnAction(_ sender: Any) {
        myCollectionView.isHidden = true
        forecastCollectionView.isHidden = false
        MenuforecastCollectionView.isHidden = false
        HistoricalBtn.isUserInteractionEnabled = false
        IGpostBtn.isUserInteractionEnabled = true
        HistoricalLbl.textColor = hexStringToUIColor(hex: "#374785")
        HistoricalLbl.font = UIFont(name:"OpenSans-Bold", size: 13)
        IGpostLbl.textColor = hexStringToUIColor(hex: "#9FCFFF")
        IGpostLbl.font = UIFont(name:"OpenSans-Bold", size: 12)
        BlueThickLine2.isHidden = true
        BlueThickLine1.isHidden = false
        
    }
    @IBAction func IgpostBtnAction(_ sender: Any) {
        
        //        myCollectionView.reloadData()
        //        forecastCollectionView.isHidden = true
        //        myCollectionView.isHidden = false
        //        let CollectionViewheight = self.myCollectionView.collectionViewLayout.collectionViewContentSize.height
        //        self.collectionview_Ht.constant = CollectionViewheight
        //        self.mainViewHt.constant = CollectionViewheight + 220
        //        IGpostBtn.isUserInteractionEnabled = false
        //        HistoricalBtn.isUserInteractionEnabled = true
        //        IGpostLbl.textColor = hexStringToUIColor(hex: "#374785")
        //        IGpostLbl.font = UIFont(name:"OpenSans-Bold", size: 13)
        //        HistoricalLbl.textColor = hexStringToUIColor(hex: "#9FCFFF")
        //        HistoricalLbl.font = UIFont(name:"OpenSans-Bold", size: 12)
        //        BlueThickLine1.isHidden = true
        //        BlueThickLine2.isHidden = false
        
    }
    
    @IBAction func alertBellBtn(_ sender: Any) {
        if USER_ID == 0{
            alertForGuestUser()
        }else{
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "SetAlertVC") as! SetAlertVC
            vc.alertToEditValue = NSDictionary()
            vc.alertFromDetail = alertWithHistData
            selectedLocationForAlert = locationname
            locationIDforAlert = "\(Location_ID)"
            vc.modalPresentationStyle = .fullScreen
            self.present(vc, animated: true, completion: nil)
        }
    }
    //MARK: Actions for sources
    @IBAction func waveSourceChange(_ sender: UISegmentedControl) {
        if sender.selectedSegmentIndex == 0{
            putDatainEachSource(source: "sg", needdatafor: "wave")
        }else if sender.selectedSegmentIndex == 1{
            putDatainEachSource(source: "noaa", needdatafor: "wave")
        }else if sender.selectedSegmentIndex == 2{
            putDatainEachSource(source: "meto", needdatafor: "wave")
        }else if sender.selectedSegmentIndex == 3{
            putDatainEachSource(source: "meteo", needdatafor: "wave")
        }else if sender.selectedSegmentIndex == 4{
            putDatainEachSource(source: "icon", needdatafor: "wave")
        }
    }
    @IBAction func swellSourceChange(_ sender: UISegmentedControl) {
        if sender.selectedSegmentIndex == 0{
            putDatainEachSource(source: "sg", needdatafor: "swell")
        }else if sender.selectedSegmentIndex == 1{
            putDatainEachSource(source: "noaa", needdatafor: "swell")
        }else if sender.selectedSegmentIndex == 2{
            putDatainEachSource(source: "meto", needdatafor: "swell")
        }else if sender.selectedSegmentIndex == 3{
            putDatainEachSource(source: "meteo", needdatafor: "swell")
        }else if sender.selectedSegmentIndex == 4{
            putDatainEachSource(source: "icon", needdatafor: "swell")
        }
    }
    @IBAction func windSourceChange(_ sender: UISegmentedControl) {
        if sender.selectedSegmentIndex == 0{
            putDatainEachSource(source: "sg", needdatafor: "wind")
        }else if sender.selectedSegmentIndex == 1{
            putDatainEachSource(source: "noaa", needdatafor: "wind")
        }else if sender.selectedSegmentIndex == 2{
            putDatainEachSource(source: "meto", needdatafor: "wind")
        }else if sender.selectedSegmentIndex == 3{
            putDatainEachSource(source: "meteo", needdatafor: "wind")
        }else if sender.selectedSegmentIndex == 4{
            putDatainEachSource(source: "icon", needdatafor: "wind")
        }
    }
    @IBAction func tideSourceChange(_ sender: UISegmentedControl) {
        if sender.selectedSegmentIndex == 0{
            putDatainEachSource(source: "sg", needdatafor: "seaLevel")
        }else if sender.selectedSegmentIndex == 1{
            putDatainEachSource(source: "noaa", needdatafor: "seaLevel")
        }else if sender.selectedSegmentIndex == 2{
            putDatainEachSource(source: "meto", needdatafor: "seaLevel")
        }else if sender.selectedSegmentIndex == 3{
            putDatainEachSource(source: "meteo", needdatafor: "seaLevel")
        }else if sender.selectedSegmentIndex == 4{
            putDatainEachSource(source: "icon", needdatafor: "seaLevel")
        }
    }
    @IBAction func tempSourceChange(_ sender: UISegmentedControl) {
        if sender.selectedSegmentIndex == 0{
            putDatainEachSource(source: "sg", needdatafor: "temperature")
        }else if sender.selectedSegmentIndex == 1{
            putDatainEachSource(source: "noaa", needdatafor: "temperature")
        }else if sender.selectedSegmentIndex == 2{
            putDatainEachSource(source: "meto", needdatafor: "temperature")
        }else if sender.selectedSegmentIndex == 3{
            putDatainEachSource(source: "meteo", needdatafor: "temperature")
        }else if sender.selectedSegmentIndex == 4{
            putDatainEachSource(source: "icon", needdatafor: "temperature")
        }
    }
    @IBAction func secondarySwellSourceChange(_ sender: UISegmentedControl) {
        if sender.selectedSegmentIndex == 0{
            putDatainEachSource(source: "sg", needdatafor: "secondarySwell")
        }else if sender.selectedSegmentIndex == 1{
            putDatainEachSource(source: "noaa", needdatafor: "secondarySwell")
        }else if sender.selectedSegmentIndex == 2{
            putDatainEachSource(source: "meto", needdatafor: "secondarySwell")
        }else if sender.selectedSegmentIndex == 3{
            putDatainEachSource(source: "meteo", needdatafor: "secondarySwell")
        }else if sender.selectedSegmentIndex == 4{
            putDatainEachSource(source: "icon", needdatafor: "secondarySwell")
        }
    }
    @IBAction func pressureSourceChange(_ sender: UISegmentedControl) {
        if sender.selectedSegmentIndex == 0{
            putDatainEachSource(source: "sg", needdatafor: "pressure")
        }else if sender.selectedSegmentIndex == 1{
            putDatainEachSource(source: "noaa", needdatafor: "pressure")
        }else if sender.selectedSegmentIndex == 2{
            putDatainEachSource(source: "meto", needdatafor: "pressure")
        }else if sender.selectedSegmentIndex == 3{
            putDatainEachSource(source: "meteo", needdatafor: "pressure")
        }else if sender.selectedSegmentIndex == 4{
            putDatainEachSource(source: "icon", needdatafor: "pressure")
        }
    }
    @IBAction func humiditySourceChange(_ sender: UISegmentedControl) {
        if sender.selectedSegmentIndex == 0{
            putDatainEachSource(source: "sg", needdatafor: "humidity")
        }else if sender.selectedSegmentIndex == 1{
            putDatainEachSource(source: "noaa", needdatafor: "humidity")
        }else if sender.selectedSegmentIndex == 2{
            putDatainEachSource(source: "meto", needdatafor: "humidity")
        }else if sender.selectedSegmentIndex == 3{
            putDatainEachSource(source: "meteo", needdatafor: "humidity")
        }else if sender.selectedSegmentIndex == 4{
            putDatainEachSource(source: "icon", needdatafor: "humidity")
        }
    }
    @IBAction func visibilitySourceChange(_ sender: UISegmentedControl) {
        if sender.selectedSegmentIndex == 0{
            putDatainEachSource(source: "sg", needdatafor: "visibility")
        }else if sender.selectedSegmentIndex == 1{
            putDatainEachSource(source: "noaa", needdatafor: "visibility")
        }else if sender.selectedSegmentIndex == 2{
            putDatainEachSource(source: "meto", needdatafor: "visibility")
        }else if sender.selectedSegmentIndex == 3{
            putDatainEachSource(source: "meteo", needdatafor: "visibility")
        }else if sender.selectedSegmentIndex == 4{
            putDatainEachSource(source: "icon", needdatafor: "visibility")
        }
    }
}
extension ForcastDetailByLocationVC:UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout,GridLayoutDelegate
{
    // MARK: UIGestureRecognizerDelegate methods
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if touch.view?.isDescendant(of: self.forecastCollectionView ) ?? false {

            // Don't let selections of auto-complete entries fire the
            // gesture recognizer
            return false
        }

        return true
    }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if (collectionView == forecastCollectionView || collectionView == MenuforecastCollectionView) {
            return timeData.count
        }else {
            return images.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if (collectionView == MenuforecastCollectionView){
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MenuForecastTileCVCell", for: indexPath) as! MenuForecastTileCVCell
            // get visible cells
            
                       cell.timeLbl.text = timeData[indexPath.row]
                       cell.DateAndDay.text = dateAndDayData[indexPath.row]
                       cell.dayLbl.text = day[indexPath.row]
                       // alert matching
                       let alertdate = dateMatchingAlertArr[indexPath.row]
            if allAlertsDate.count != 0{
                self.MenuLabelTop.constant = 55
                self.MenuHeight.constant = 205
                cell.labelTopConst.constant = 50
                self.MenuCVviewHt.constant = 106
                if allAlertsDate.keys.contains(alertdate){
                    cell.alertMatchImg.isHidden = false
                    cell.alertPercentage.isHidden = false
                    let percent = allAlertsDate[alertdate]
                    cell.alertPercentage.text = (percent ?? "")+"%"
                    cell.backgroundColor = hexStringToUIColor(hex: "#59A1EB")
                }else{
                    cell.alertMatchImg.isHidden = true
                    cell.alertPercentage.isHidden = true
                    cell.backgroundColor = hexStringToUIColor(hex: "#FFFFFF")
                }
            }else{
                self.MenuHeight.constant = 130
                self.MenuCVviewHt.constant = 49
                self.MenuLabelTop.constant = 0
                cell.labelTopConst.constant = 0
                cell.alertMatchImg.isHidden = true
                cell.alertPercentage.isHidden = true
            }
            viewContainedAlertMatch.dropShadow(scale: true)
            MenuforecastCollectionView.dropShadow(scale: true)
            if todayIndexPath == indexPath.row {
                           cell.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
                           let borderLayer  = dashedBorderLayerWithColor(color: UIColor.black.cgColor, view: cell)
                           cell.layer.addSublayer(borderLayer)
                       } else {
                           cell.backgroundColor = .white
                           cell.backgroundColor = .white//hexStringToUIColor(hex:  "#F8E9A1")//"#ccff66")
                           for layer in cell.layer.sublayers! {
                               if layer.name == "borderLayer" {
                                   layer.removeFromSuperlayer()
                               }
                           }
                       }
            return cell
        }else if (collectionView == forecastCollectionView )  {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ForecastTileCVCell", for: indexPath) as! ForecastTileCVCell
            cell.timeLbl.text = timeData[indexPath.row]
            cell.DateAndDay.text = dateAndDayData[indexPath.row]
            cell.dayLbl.text = day[indexPath.row]
            // alert matching
            let alertdate = dateMatchingAlertArr[indexPath.row]
            if allAlertsDate.count != 0{
                self.AlertLineLabelTop.constant = 55
                cell.labelTopConst.constant = 50
                if allAlertsDate.keys.contains(alertdate){
                    cell.alertMatchImg.isHidden = false
                    cell.alertPercentage.isHidden = false
                    let percent = allAlertsDate[alertdate]
                    cell.alertPercentage.text = (percent ?? "")+"%"
                    cell.backgroundColor = hexStringToUIColor(hex: "#59A1EB")
                }else{
                    cell.alertMatchImg.isHidden = true
                    cell.alertPercentage.isHidden = true
                    cell.backgroundColor = hexStringToUIColor(hex: "#FFFFFF")
                }
            }else{
                self.AlertLineLabelTop.constant = 0
                cell.labelTopConst.constant = 0
                cell.alertMatchImg.isHidden = true
                cell.alertPercentage.isHidden = true
            }
           
            // Primary swell
            let maxPrimarySwell = (waveSG.max() ?? 0.0)
            let primarySwellValue = waveSG[indexPath.row]
            let primarySwellHeightPercentage = (primarySwellValue / maxPrimarySwell) * 60
            if(!(primarySwellHeightPercentage.isNaN)) {
                UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
                    cell.primarySwellHeightConstant.constant = CGFloat(primarySwellHeightPercentage)
                    self.view.layoutIfNeeded()
                }, completion: nil)
            }else{
                UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
                    cell.primarySwellHeightConstant.constant = CGFloat(0.0)
                    self.view.layoutIfNeeded()
                }, completion: nil)
            }
            cell.primarySwellHeightVLbl.text = "\(waveSG[indexPath.row])"
            cell.primarySwellPeriodsLbl.text = "\(surfDura[indexPath.row])"
            let wavedirTxt = Get_Direction(Direction_in_Degree: surfDir[indexPath.row])
            let waveDirInt = Int(surfDir[indexPath.row].rounded())
            cell.primarySwellDirLbl.text = "\(wavedirTxt) \(waveDirInt)°"
            let primarySwellAngle = (CGFloat(surfDir[indexPath.row] - 180) / CGFloat(180.0) * CGFloat.pi)
            cell.primarySwellDirectionImg.transform = CGAffineTransform(rotationAngle:primarySwellAngle)
            
            // Secondary swell
            let maxSecondarySwell = (swell.max() ?? 0.0)
            let secondarySwellValue = swell[indexPath.row]
            let secondarySwellheightPercentage = (secondarySwellValue / maxSecondarySwell) * 60
            if(!(secondarySwellheightPercentage.isNaN)) {
                UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
                    cell.secondarySwellHeightConstant.constant = CGFloat(secondarySwellheightPercentage)
                    self.view.layoutIfNeeded()
                }, completion: nil)
            }else {
                UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
                   cell.secondarySwellHeightConstant.constant = CGFloat(0.0)
                    self.view.layoutIfNeeded()
                }, completion: nil)
            }
            cell.secondarySwellHeightVLbl.text = "\(swell[indexPath.row])"
            cell.secondarySwellPeriodsLbl.text = "\(swellDura[indexPath.row])"
            let swellDirTxt = Get_Direction(Direction_in_Degree: swellDir[indexPath.row])
            let swellDirInt = Int(swellDir[indexPath.row].rounded())
            cell.secondarySwellDirLbl.text = "\(swellDirTxt) \(swellDirInt)°"
            let secondarySwellAngle = (CGFloat(swellDir[indexPath.row] - 180) / CGFloat(180.0) * CGFloat.pi)
            cell.secondarySwellDirectionImg.transform = CGAffineTransform(rotationAngle: secondarySwellAngle)
            
            // Wind
            let windSpeed = wind[indexPath.row]
            cell.windSpeedLbl.text = "\(windSpeed)"
            let winddir = Int(windDir[indexPath.row].rounded())
            let windDirTxt = Get_Direction(Direction_in_Degree: windDir[indexPath.row])
            cell.windDirectionDirLbl.text = "\(windDirTxt) \(winddir)°"
            let windDirAngle = (CGFloat(winddir - 180) / CGFloat(180.0) * CGFloat.pi)
            cell.windDirectionImg.transform=CGAffineTransform(rotationAngle:windDirAngle)
            
            //wind wave
            let maxwindWaveHt = (windWaveHt.max() ?? 0.0)
            let windWaveHtValue = windWaveHt[indexPath.row]
            let windWaveHtPercentage = (windWaveHtValue / maxwindWaveHt) * 60
            if(!(windWaveHtPercentage.isNaN)) {
                UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
                    cell.windWaveHeightConstant.constant = CGFloat(windWaveHtPercentage)
                    self.view.layoutIfNeeded()
                }, completion: nil)
            }else {
                UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
                    cell.windWaveHeightConstant.constant = CGFloat(0.0)
                    self.view.layoutIfNeeded()
                }, completion: nil)
            }
            cell.windWaveHeightVLbl.text = "\(windWaveHtValue)"
            cell.windWavePeriodsLbl.text = "\(windWavePer[indexPath.row])"
            let secondarySwellDirTxt = Get_Direction(Direction_in_Degree: windWaveDir[indexPath.row])
            let secondarySwellDirInt = Int(windWaveDir[indexPath.row].rounded())
            cell.windWaveDirLbl.text = "\(secondarySwellDirTxt) \(secondarySwellDirInt)°"
            let windWaveAngle = (CGFloat(windWaveDir[indexPath.row] - 180) / CGFloat(180.0) * CGFloat.pi)
            cell.windWaveDirectionImg.transform = CGAffineTransform(rotationAngle: windWaveAngle)
            // Tide
            let maxTide = (tide.max() ?? 0.0)
            let tideValue = tide[indexPath.row]
            let tideheightPercentage = (tideValue / maxTide) * 60
            if(!(tideheightPercentage.isNaN)) {
                UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
                    cell.tideHeightConstant.constant = CGFloat(tideheightPercentage)
                    self.view.layoutIfNeeded()
                }, completion: nil)
            } else {
                UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
                    cell.tideHeightConstant.constant = CGFloat(0.0)
                    self.view.layoutIfNeeded()
                }, completion: nil)
            }
            let tideHt = tide[indexPath.row]
            cell.tideHeightVLbl.text = "\(tideHt)"
            
            // Temprature
            cell.tempAirLbl.text = "\(weather[indexPath.row])"
            let temp = UNITS == "Metric" ? waterTemp[indexPath.row]: waterTemp[indexPath.row] > 32.0 ? waterTemp[indexPath.row] : 0
            cell.tempWaterLbl.text =  temp != 0 ? "\(temp)" : "―"
            
            // Weather
            cell.weatherImg.sd_setImage(with: URL(string:weatherImg[indexPath.row]), placeholderImage: UIImage(named:"weather"), options: .continueInBackground, completed: nil)
            cell.weatherLbl.text = weatherText[indexPath.row]
            // air pressure,humidity,visibility
            cell.humidityLbl.text = "\(humidity[indexPath.row])"
            if todayIndexPath == indexPath.row {
                cell.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
                let borderLayer  = dashedBorderLayerWithColor(color: UIColor.black.cgColor, view: cell)
                cell.layer.addSublayer(borderLayer)
            } else {
                cell.backgroundColor = .white
                cell.backgroundColor = .white//hexStringToUIColor(hex:  "#F8E9A1")//"#ccff66")
                for layer in cell.layer.sublayers! {
                    if layer.name == "borderLayer" {
                        layer.removeFromSuperlayer()
                    }
                }
            }
            return cell
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeCVCell", for: indexPath) as! HomeCVCell
            return cell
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
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView == forecastCollectionView{
            return CGSize(width: 42, height: 1309)
        }else if collectionView == MenuforecastCollectionView{
            if allAlertsDate.count != 0{
                return CGSize(width: 42, height: 95)
            }else{
                return CGSize(width: 42, height: 49)
            }
        }else{
           return CGSize(width: 0, height: 0)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
      //  self.infoViewforWaveSwell.isHidden = true
        if (collectionView == forecastCollectionView ) {
           collectDataForAlert(index: indexPath.row)
            // Set background color of cell
            let cell = collectionView.cellForItem(at: indexPath) as! ForecastTileCVCell
            cell.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
            selectedIndexapth = indexPath.row
            todayIndexPath = indexPath.row
            SetupDataOnTap(index:indexPath.row)
        }else if (collectionView == MenuforecastCollectionView){
            collectDataForAlert(index: indexPath.row)
            // Set background color of cell
            let cell = collectionView.cellForItem(at: indexPath) as! MenuForecastTileCVCell
            cell.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
            selectedIndexapth = indexPath.row
            todayIndexPath = indexPath.row
            SetupDataOnTap(index:indexPath.row)
        }
        forecastCollectionView.reloadData()
        MenuforecastCollectionView.reloadData()
        ScrollToItemForMenu()

    }
    
    func collectDataForAlert(index:Int) {
          // Primary swell
                     let surfHt = waveSG[index]
                     alertWithHistData.setValue(surfHt, forKey: "waveheight_max")
                     alertWithHistData.setValue(true, forKey: "is_waveheight")
                     let surfdir = surfDir[index]
                     alertWithHistData.setValue(surfdir, forKey: "wavedirection_max")
                     alertWithHistData.setValue(true, forKey: "is_wavedirection")
                     let surfdur = surfDura[index]
                     alertWithHistData.setValue(surfdur, forKey: "waveperiod_max")
                     alertWithHistData.setValue(true, forKey: "is_waveperiod")
                     // Secondary swell
                     let swellHt = swell[index]
                     alertWithHistData.setValue(swellHt, forKey: "swellheightmax")
                     alertWithHistData.setValue(true, forKey: "is_secondaryswell_height")
                     let swelldir = swellDir[index]
                     alertWithHistData.setValue(swelldir, forKey: "Swell_directionmax")
                     alertWithHistData.setValue(true, forKey: "is_secondaryswell_direction")
                     let swelldur = swellDura[index]
                     alertWithHistData.setValue(swelldur, forKey: "swellperiodmax")
                     alertWithHistData.setValue(true, forKey: "is_secondaryswell_period")
                     // Wind
                     let windSpeed = wind[index]
                     alertWithHistData.setValue(windSpeed, forKey: "windspeed_max")
                     alertWithHistData.setValue(true, forKey: "is_windspeed")
                     let winddir = windDir[index]
                     alertWithHistData.setValue(winddir, forKey: "winddirection_max")
                     alertWithHistData.setValue(true, forKey: "is_winddirection")
                     // Tide
                     let tideHt = tide[index]
                     alertWithHistData.setValue(tideHt, forKey: "tideheight_max")
                     alertWithHistData.setValue(true, forKey: "is_tide_height")
                     // Temprature
                     alertWithHistData.setValue((weather[index]).rounded(toPlaces: 1), forKey: "airtemp_max")
                     alertWithHistData.setValue(true, forKey: "is_air_temp")
                     alertWithHistData.setValue((waterTemp[index]).rounded(toPlaces: 1), forKey: "watertemp_max")
                     alertWithHistData.setValue(true, forKey: "is_water_temp")
                     //weather
                     alertWithHistData.setValue(weatherText[index], forKey: "Weather")
      }
}


