//
//  DetailByLocationVC.swift
//  surfable
//
//  Created by Silstone Group on 02/04/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import WebKit

//var alertWithHistData = NSMutableDictionary()
class DetailByLocationVC: UIViewController,WKNavigationDelegate {
    
    var currentTime = ""
    var currentHour = ""
    var locationname = ""
    var latitude:String?
    var longitude:String?
    var call = HttpClientApi()
    var Location_ID = ""
    var dateFromCalendar = ""
    var dataFor = "day"
    var PickerIsActiveFor = "day"
    //aaChartView And Model
//    let aaChartView1 = AAChartView()
//    let aaChartView2 = AAChartView()
//    let aaChartView3 = AAChartView()
//    let aaChartView4 = AAChartView()
//    var  aaChartModel1 = AAChartModel()
//    var  aaChartModel2 = AAChartModel()
//    var  aaChartModel3 = AAChartModel()
//    var  aaChartModel4 = AAChartModel()
    @IBOutlet weak var DateLbl: UILabel!
    @IBOutlet weak var yearBtn: UIButton!
    @IBOutlet weak var monthBtn: UIButton!
    @IBOutlet weak var weekBtn: UIButton!
    @IBOutlet weak var dayBtn: UIButton!
    @IBOutlet weak var todayBtn: UIButton!
    @IBOutlet weak var rightArrowBtn: UIButton!
    @IBOutlet weak var leftArrowBtn: UIButton!
    @IBOutlet weak var myDatepicker: UIDatePicker!
    @IBOutlet weak var mainViewHt: NSLayoutConstraint!
    @IBOutlet weak var table_View_Ht: NSLayoutConstraint!
    @IBOutlet weak var pickerViewHeight: NSLayoutConstraint!
    @IBOutlet weak var table_view: UITableView!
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
    var alertToEditValue = NSDictionary()
    var loc_data = NSDictionary()
    var HistoricalData = [NSDictionary]()
    var surf = [Double]()
    var surfDir = [Double]()
    var surfDura = [Double]()
    var swell = [Double]()
    var swellDir = [Double]()
    var swellDura = [Double]()
    var wind = [Double]()
    var windDir = [Double]()
    var tide = [Double]()
    var weather = [Double]()
    var waterTemp = [Double]()
    var weatherImg = [String]()
    var dateData = [String]()
    @IBOutlet weak var HistoricalBtn: UIButton!
    @IBOutlet weak var IGpostBtn: UIButton!
    @IBOutlet weak var BlueThickLine1: UIView!
    @IBOutlet weak var BlueThickLine2: UIView!
    @IBOutlet weak var HistoricalLbl: UILabel!
    @IBOutlet weak var IGpostLbl: UILabel!
    @IBOutlet weak var myCollectionView: UICollectionView!
    
    @IBOutlet weak var collectionview_Ht: NSLayoutConstraint!
    var remaindercell = 0
    var numberOfCell = 0
    var images = ["1","2","3","4","8","9","10","11","12","13","14","15","16","17","18","19","20"]
    var titles = ["Ghost street","Brooks street","17th street","Fort point","Gualala rivermouth","poiint saint george","Saint george reef","garth's Reef","Gold Coast","D Street","Doheny State beach","Doheny Rivermouth","Sands","El Capitan","Devereux","Corona del mar","El Porto"]
    override func viewDidLoad() {
        super.viewDidLoad()
        setupProgressHud(view: view)
        addTapToImages()
        BlueThickLine2.isHidden = true
        HistoricalBtn.isUserInteractionEnabled = false
         setUpPicker()
        
        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        needToRefresh = false
       
        remaindercell = images.count % 6
        GetCurrentWeather()
        setupCollection()
        alertWithHistData.removeAllObjects()
        DispatchQueue.main.async(execute: {
            // This code will run in the main thread:
            let tableViewContent = self.table_view.contentSize.height
            self.table_View_Ht.constant = tableViewContent + 23
            self.mainViewHt.constant = tableViewContent + 360
        })
    }
    func setUpPicker() {
        pickerViewHeight.constant = 0
        myDatepicker.datePickerMode = .date
        myDatepicker.backgroundColor = hexStringToUIColor(hex: "#FFFFFF")
        dayBtn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        dayBtn.isUserInteractionEnabled = false
        // minimum date of picker
        let calendar = Calendar.current
        var minDateComponent = calendar.dateComponents([.day,.month,.year], from: Date())
        minDateComponent.day = 01
        minDateComponent.month = 01
        minDateComponent.year = 2017
        let minDate = calendar.date(from: minDateComponent)
        myDatepicker.minimumDate = minDate
        myDatepicker.maximumDate = Calendar.current.date(byAdding: .day, value:10, to: Date())
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy"
        let year: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFormatter.dateFormat = "MM"
        let month: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFormatter.dateFormat = "dd"
        let day: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFromCalendar = "\(year)-\(month)-\(day)"
        dateFormatter.dateFormat = "MMM"
        let mon: String = dateFormatter.string(from: self.myDatepicker.date)
        DateLbl.text = "\(mon) \(day) \(year)"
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
    //MARK:- SETUP TAPPING
    func addTapToImages() {
        let tap :UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(favouriteImgTapped))
        favouriteImg.isUserInteractionEnabled = true
        favouriteImg.addGestureRecognizer(tap)
    }
    @objc func favouriteImgTapped(){
        
        if favouriteImg.image == UIImage(named: "favourite_unselected"){
            if let userID = UserDefaults.standard.value(forKey: "userID"){
                call.callPostApi(apiFor: "makefavorite", parameters: ["user_id" : userID,"location_id":Location_ID,"image_id":"","Isimage":0]) { (response) in
                    if response.result.value != nil{
                        let value = response.result.value as! [String:Any]
                        let status = value["status"] as! String
                        if status == "success"{
                            self.favouriteImg.image = UIImage(named: "favourite_selected")
                            self.PresentAlert(message: "Location is in Favorites list now.", title: "SURFER Forecast")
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
                            self.favouriteImg.image = UIImage(named: "favorite_unselected")
                            self.PresentAlert(message: "Location is unfavorite now.", title: "SURFER Forecast")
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
        self.surf.removeAll()
        self.swell.removeAll()
        self.wind.removeAll()
        self.tide.removeAll()
        self.waterTemp.removeAll()
        self.weather.removeAll()
        self.weatherImg.removeAll()
        self.dateData.removeAll()
    }
    
    func getHistoricalData(date:String,data_for:String)  {
        self.view.showProgress()
        if self.loc_data.count != 0{
            self.latitude = self.loc_data["lattitude"] as? String
            self.longitude = self.loc_data["longittude"] as? String
            let params = "userid=\(USER_ID)&lat=\(self.latitude ?? "")&lon=\(self.longitude ?? "")&datetime=\(date)&data_for=\(data_for)"
            call.callGetApi(apiFor: "GetForecast_historicalData", parameters: params) { (response) in
                if response.result.value != nil{
                    self.removeArrData()
                    let value = response.result.value as! NSDictionary
                    let status = value["status"] as! String
                    if status == "success"{
                        let data = value["Data"] as! [NSDictionary]
                        for i in data{
                            let surfDir = i["surfdirection"] as? Double
                            
                            self.surfDir.append(surfDir?.rounded(toPlaces: 2) ?? 0)
                            let surfheight = i["surfheight"] as? Double
                            if UNITS == "Metric"{
                                self.surf.append(surfheight?.rounded(toPlaces: 2) ?? 0)
                            }else{
                                let ht = (surfheight ?? 0.0) * 3.281
                                self.surf.append(ht.rounded(toPlaces: 2))
                            }
                            let surfDur = i["surfduration"] as? Double
                            self.surfDura.append(surfDur?.rounded(toPlaces: 2) ?? 0)
                            let swellheight = i["swellheight"] as? Double
                            if UNITS == "Metric"{
                                self.swell.append(swellheight?.rounded(toPlaces: 2) ?? 0)
                            }else{
                                let ht = (swellheight ?? 0.0) * 3.281
                                self.swell.append(ht.rounded(toPlaces: 2))
                            }
                            let swellDir = i["swelldirection"] as? Double
                            self.swellDir.append(swellDir?.rounded(toPlaces: 2) ?? 0)
                            let swellDur = i["swellduration"] as? Double
                            self.swellDura.append(swellDur?.rounded(toPlaces: 2) ?? 0)
                            let windSpeed = i["windspeed"] as? Double
                            if UNITS == "Metric"{
                                self.wind.append(windSpeed?.rounded(toPlaces: 2) ?? 0)
                            }else{
                                let speed = (windSpeed ?? 0.0) * 2.237
                                self.wind.append(speed.rounded(toPlaces: 2))
                            }
                            let windDir = i["windDirection"] as? Double
                            self.windDir.append(windDir?.rounded(toPlaces: 2) ?? 0)
                            let tide = i["tide"] as? Double
                            if UNITS == "Metric"{
                                self.tide.append(tide?.rounded(toPlaces: 2) ?? 0)
                            }else{
                                let ht = (tide ?? 0.0) * 3.281
                                self.tide.append(ht.rounded(toPlaces: 2))
                            }
                            let watertemprature = i["watertemprature"] as? Double
                            if UNITS == "Metric"{
                                self.waterTemp.append(watertemprature?.rounded(toPlaces: 2) ?? 0)
                            }else{
                                let wtrtemp = (((watertemprature ?? 0.0) * 1.8) + 32).rounded(toPlaces: 1)
                                self.waterTemp.append(wtrtemp.rounded(toPlaces: 2))
                            }
                            let airTemperature = i["airTemperature"] as? Double
                            if UNITS == "Metric"{
                                self.weather.append(airTemperature?.rounded(toPlaces: 2) ?? 0)
                            }else{
                                let airtemp = (((airTemperature ?? 0.0) * 1.8) + 32).rounded(toPlaces: 1)
                                self.weather.append(airtemp.rounded(toPlaces: 2))
                            }
                            let ImgUrl = i["WeatherImage"] as? String
                            self.weatherImg.append(ImgUrl ?? "")
                            let date = i["date"] as? String ?? ""
                            if self.dataFor == "year"{
                                let index = date.index(date.startIndex, offsetBy: 3)
                                let month = date.prefix(upTo: index)
                                self.dateData.append(String(month) )
                            }else if self.dataFor == "month"{
                                let myStringArr = date.components(separatedBy: "T")
                                let dat = myStringArr[0]
                                let dateFormatterGet = DateFormatter()
                                dateFormatterGet.dateFormat = "yyyy-MM-dd"
                                let dateFormatterPrint = DateFormatter()
                                dateFormatterPrint.dateFormat = "dd"
                                if let date = dateFormatterGet.date(from: dat) {
                                    let strDate = dateFormatterPrint.string(from: date)
                                    self.dateData.append(strDate)
                                } else {
                                    print("There was an error decoding the string")
                                }
                            }else if self.dataFor == "week"{
                                let myStringArr = date.components(separatedBy: "T")
                                let dat = myStringArr[0]
                                let dateFormatterGet = DateFormatter()
                                dateFormatterGet.dateFormat = "yyyy-MM-dd"
                                let dateFormatterPrint = DateFormatter()
                                dateFormatterPrint.dateFormat = "dd"
                                let dateFormatterP = DateFormatter()
                                dateFormatterP.dateFormat = "E"
                                if let date = dateFormatterGet.date(from: dat) {
                                    let strDate = dateFormatterPrint.string(from: date)
                                    let strDay = dateFormatterP.string(from: date)
                                    let string = "\(strDate) \(strDay)"
                                    self.dateData.append(string)
                                }else{
                                    print("There was an error decoding the string")
                                }
                            }else{
                                if date.contains("T"){
                                    let myStringArr = date.components(separatedBy: "T")
                                    let dat = myStringArr[1]
                                    let index = dat.index(dat.startIndex, offsetBy: 5)
                                    let time = dat.prefix(upTo: index)
                                    self.dateData.append(String(time))
                                }else{
                                    self.dateData.append("")
                                }
                            }
                        }
                        self.table_view.reloadData()
                        self.view.dismissProgress()
                    }else{
                        self.view.dismissProgress()
                        self.PresentAlert(message: "No record found.", title: "SURFER Forecast")
                    }
                }else{
                    self.table_view.reloadData()
                    self.PresentAlert(message: "Could not connect.", title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
            }
        }else{
            view.dismissProgress()
            self.table_view.reloadData()
        }
    }
    //MARK:- SETUP LOCATION DETAIL
    func GetCurrentWeather() {
        self.view.showProgress()
        if self.loc_data.count != 0{
            self.latitude = self.loc_data["lattitude"] as? String
            self.longitude = self.loc_data["longittude"] as? String
        }else{
            view.dismissProgress()
            self.table_view.reloadData()
        }
        getHistoricalData(date: dateFromCalendar, data_for: dataFor)
        let param = "userid=\(USER_ID)&lat=\(self.latitude ?? "33.420000000000002")&lon=\(self.longitude ?? "-117.62")"
        call.callGetApi(apiFor:"GetForecast_CurrentWeather", parameters: param) { (response) in
            if response.result.value != nil{
                print("GetForecast_CurrentWeather:", response.request?.url as Any)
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
            let air:String = i["airTemperature"] as? String ?? "0"
            let aitTemp = Double(air)
            if UNITS == "Metric"{
                self.airTemperatureLbl.text = "\(aitTemp?.rounded(toPlaces: 1) ?? 0.0)°C"
            }else{
                self.airTemperatureLbl.text = "\(((aitTemp ?? 0.0 * 1.8) + 32).rounded(toPlaces: 1))°F"
            }
            let water = i["watertemprature"] as? String ?? "0"
            let waterTemp = Double(water)
            if UNITS == "Metric"{
                self.waterTemperatureLbl.text = "\(waterTemp?.rounded(toPlaces: 1) ?? 0.0)°C"
            }else{
                self.waterTemperatureLbl.text = "\(((waterTemp ?? 0.0 * 1.8) + 32).rounded(toPlaces: 1))°F"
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
                self.waveDescriptionLbl.text = "\((waveHt * 3.281).rounded(toPlaces: 1))FT \(waveD) \(waveper)s"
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
                self.swellDescriptionLbl.text = "\((swlHt * 3.281).rounded(toPlaces: 1))FT \(swlDir) \(swlper.rounded(toPlaces: 1))s"
            }
            let windDirection = i["windDirection"] as? String ?? "0"
            let windDir = Double(windDirection)
            let windD = Get_Direction(Direction_in_Degree: windDir ?? 0)
            let windSpeed = i["windSpeed"] as? String ?? "0"
            let windSp = Double(windSpeed) ?? 0
            if UNITS == "Metric"{
                self.windDescriptionLbl.text = "\(windSp.rounded(toPlaces: 1))mt/s \(windD)"
            }else{
                self.windDescriptionLbl.text = "\((windSp * 2.237).rounded(toPlaces: 1))mi/h \(windD)"
            }
            let seaLevel = i["seaLevel"] as? String ?? "0"
            let seaLev = Double(seaLevel) ?? 0
            if seaLev < 0.0{
                if UNITS == "Metric"{
                    self.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Falling"
                }else{
                    self.sealevelMLLW.text = "\((seaLev * 3.281).rounded(toPlaces: 2))FT Falling"
                }
            }else{
                if UNITS == "Metric"{
                    self.sealevelMLLW.text = "\(seaLev.rounded(toPlaces: 2))Mt Rising"
                }else{
                    self.sealevelMLLW.text = "\((seaLev * 3.281).rounded(toPlaces: 2))FT Rising"
                }
            }
            let Weather = i["Weather"] as? String ?? ""
            self.currentweatherLbl.text = Weather
            let Weatherimage = i["Weatherimage"] as? String ?? ""
            self.currentWeatherImg.sd_setImage(with: URL(string:Weatherimage), placeholderImage: UIImage(named: "weather"), options: .continueInBackground, completed: nil)
        }
    }
    // MARK: - ACTIONS
    
    @IBAction func datePickerValueChanged(_ sender: Any) {
        if PickerIsActiveFor == "year"{
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy"
            let year: String = dateFormatter.string(from: self.myDatepicker.date)
            dateFormatter.dateFormat = "MM"
            let month: String = dateFormatter.string(from: self.myDatepicker.date)
            dateFormatter.dateFormat = "dd"
            let day: String = dateFormatter.string(from: self.myDatepicker.date)
            dateFromCalendar = "\(year)-\(month)-\(day)"
            DateLbl.text = year
            
        }else if PickerIsActiveFor == "month"{
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy"
            let year: String = dateFormatter.string(from: self.myDatepicker.date)
            dateFormatter.dateFormat = "MM"
            let month: String = dateFormatter.string(from: self.myDatepicker.date)
            dateFormatter.dateFormat = "dd"
            let day: String = dateFormatter.string(from: self.myDatepicker.date)
            dateFromCalendar = "\(year)-\(month)-\(day)"
            dateFormatter.dateFormat = "MMM"
            let mon: String = dateFormatter.string(from: self.myDatepicker.date)
            DateLbl.text = "\(mon) \(year)"
        }else if PickerIsActiveFor == "week"{
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy"
            let year: String = dateFormatter.string(from: self.myDatepicker.date)
            dateFormatter.dateFormat = "MM"
            let month: String = dateFormatter.string(from: self.myDatepicker.date)
            dateFormatter.dateFormat = "dd"
            let day: String = dateFormatter.string(from: self.myDatepicker.date)
            dateFromCalendar = "\(year)-\(month)-\(day)"
            dateFormatter.dateFormat = "MMM"
            let mon: String = dateFormatter.string(from: self.myDatepicker.date)
            //last date
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.subtract(years: 0, months: 0, days: 6, hours: 0, minutes: 0, seconds: 0)
            
            
            dateFormatter.dateFormat = "dd"
            let day1: String = dateFormatter.string(from: date!)
            dateFromCalendar = "\(year)-\(month)-\(day)"
            dateFormatter.dateFormat = "MMM"
            let mon1: String = dateFormatter.string(from: date!)
            DateLbl.text = "\(mon1) \(day1) \(year) - \(mon) \(day) \(year)"
        }else{
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "yyyy"
            let year: String = dateFormatter.string(from: self.myDatepicker.date)
            dateFormatter.dateFormat = "MM"
            let month: String = dateFormatter.string(from: self.myDatepicker.date)
            dateFormatter.dateFormat = "dd"
            let day: String = dateFormatter.string(from: self.myDatepicker.date)
            dateFromCalendar = "\(year)-\(month)-\(day)"
            dateFormatter.dateFormat = "MMM"
            let mon: String = dateFormatter.string(from: self.myDatepicker.date)
            DateLbl.text = "\(mon) \(day) \(year)"
        }
        
    }
    @IBAction func YearBtnAction(_ sender: Any) {
        PickerIsActiveFor = "year"
        myDatepicker.datePickerMode = .date
        rightArrowBtn.isUserInteractionEnabled = true
        leftArrowBtn.isUserInteractionEnabled = true
        rightArrowBtn.backgroundColor = .clear
        leftArrowBtn.backgroundColor = .clear
        yearBtn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        yearBtn.isUserInteractionEnabled = false
        monthBtn.isUserInteractionEnabled = true
        weekBtn.isUserInteractionEnabled = true
        dayBtn.isUserInteractionEnabled = true
        todayBtn.isUserInteractionEnabled = true
        monthBtn.backgroundColor = .clear
        weekBtn.backgroundColor = .clear
        dayBtn.backgroundColor = .clear
        todayBtn.backgroundColor = .clear
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy"
        let year: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFormatter.dateFormat = "MM"
        let month: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFormatter.dateFormat = "dd"
        let day: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFromCalendar = "\(year)-\(month)-\(day)"
        DateLbl.text = year
        dataFor = "year"
        getHistoricalData(date: dateFromCalendar, data_for: "year")
        
    }
    @IBAction func MonthBtnAction(_ sender: Any) {
        PickerIsActiveFor = "month"
        myDatepicker.datePickerMode = .date
        rightArrowBtn.isUserInteractionEnabled = true
        leftArrowBtn.isUserInteractionEnabled = true
        rightArrowBtn.backgroundColor = .clear
        leftArrowBtn.backgroundColor = .clear
        yearBtn.backgroundColor = .clear
        monthBtn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        weekBtn.backgroundColor = .clear
        dayBtn.backgroundColor = .clear
        todayBtn.backgroundColor = .clear
        yearBtn.isUserInteractionEnabled = true
        monthBtn.isUserInteractionEnabled = false
        weekBtn.isUserInteractionEnabled = true
        dayBtn.isUserInteractionEnabled = true
        todayBtn.isUserInteractionEnabled = true
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy"
        let year: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFormatter.dateFormat = "MM"
        let month: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFormatter.dateFormat = "dd"
        let day: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFromCalendar = "\(year)-\(month)-\(day)"
        dateFormatter.dateFormat = "MMM"
        let mon: String = dateFormatter.string(from: self.myDatepicker.date)
        DateLbl.text = "\(mon) \(year)"
        dataFor = "month"
        getHistoricalData(date: dateFromCalendar, data_for: "month")
        
    }
    @IBAction func WeekBtnAction(_ sender: Any) {
        PickerIsActiveFor = "week"
        myDatepicker.datePickerMode = .date
        rightArrowBtn.isUserInteractionEnabled = true
        leftArrowBtn.isUserInteractionEnabled = true
        rightArrowBtn.backgroundColor = .clear
        leftArrowBtn.backgroundColor = .clear
        yearBtn.backgroundColor = .clear
        monthBtn.backgroundColor = .clear
        weekBtn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        dayBtn.backgroundColor = .clear
        todayBtn.backgroundColor = .clear
        yearBtn.isUserInteractionEnabled = true
        monthBtn.isUserInteractionEnabled = true
        weekBtn.isUserInteractionEnabled = false
        dayBtn.isUserInteractionEnabled = true
        todayBtn.isUserInteractionEnabled = true
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy"
        let year: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFormatter.dateFormat = "MM"
        let month: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFormatter.dateFormat = "dd"
        let day: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFromCalendar = "\(year)-\(month)-\(day)"
        dateFormatter.dateFormat = "MMM"
        let mon: String = dateFormatter.string(from: self.myDatepicker.date)
        //last date
        let pickerdate = self.myDatepicker.date
        let date = pickerdate.subtract(years: 0, months: 0, days: 6, hours: 0, minutes: 0, seconds: 0)
        
        
        dateFormatter.dateFormat = "dd"
        let day1: String = dateFormatter.string(from: date!)
        dateFromCalendar = "\(year)-\(month)-\(day)"
        dateFormatter.dateFormat = "MMM"
        let mon1: String = dateFormatter.string(from: date!)
        DateLbl.text = "\(mon1) \(day1) \(year) - \(mon) \(day) \(year)"
        dataFor = "week"
        getHistoricalData(date: dateFromCalendar, data_for: "week")
        
    }
    @IBAction func DayBtnAction(_ sender: Any) {
        PickerIsActiveFor = "day"
        myDatepicker.datePickerMode = .date
        rightArrowBtn.isUserInteractionEnabled = true
        leftArrowBtn.isUserInteractionEnabled = true
        rightArrowBtn.backgroundColor = .clear
        leftArrowBtn.backgroundColor = .clear
        yearBtn.backgroundColor = .clear
        monthBtn.backgroundColor = .clear
        weekBtn.backgroundColor = .clear
        dayBtn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        todayBtn.backgroundColor = .clear
        yearBtn.isUserInteractionEnabled = true
        monthBtn.isUserInteractionEnabled = true
        weekBtn.isUserInteractionEnabled = true
        dayBtn.isUserInteractionEnabled = false
        todayBtn.isUserInteractionEnabled = true
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy"
        let year: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFormatter.dateFormat = "MM"
        let month: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFormatter.dateFormat = "dd"
        let day: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFromCalendar = "\(year)-\(month)-\(day)"
        dateFormatter.dateFormat = "MMM"
        let mon: String = dateFormatter.string(from: self.myDatepicker.date)
        DateLbl.text = "\(mon) \(day) \(year)"
        dataFor = "day"
        getHistoricalData(date: dateFromCalendar, data_for: "day")
        
    }
    @IBAction func todayBtnAction(_ sender: Any) {
        PickerIsActiveFor = "day"
        myDatepicker.datePickerMode = .date
        rightArrowBtn.isUserInteractionEnabled = false
        leftArrowBtn.isUserInteractionEnabled = false
        rightArrowBtn.backgroundColor = .white
        leftArrowBtn.backgroundColor = .white
        yearBtn.backgroundColor = .clear
        monthBtn.backgroundColor = .clear
        weekBtn.backgroundColor = .clear
        dayBtn.backgroundColor = .clear
        todayBtn.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
        yearBtn.isUserInteractionEnabled = true
        monthBtn.isUserInteractionEnabled = true
        weekBtn.isUserInteractionEnabled = true
        dayBtn.isUserInteractionEnabled = true
        todayBtn.isUserInteractionEnabled = false
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy"
        let year: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFormatter.dateFormat = "MM"
        let month: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFormatter.dateFormat = "dd"
        let day: String = dateFormatter.string(from: self.myDatepicker.date)
        dateFromCalendar = "\(year)-\(month)-\(day)"
        dateFormatter.dateFormat = "MMM"
        let mon: String = dateFormatter.string(from: self.myDatepicker.date)
        DateLbl.text = "\(mon) \(day) \(year)"
        dataFor = "day"
        getHistoricalData(date: dateFromCalendar, data_for: "day")
    }
    
    @IBAction func datePickerDone(_ sender: Any) {
        getHistoricalData(date: dateFromCalendar, data_for: dataFor)
        UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
            self.pickerViewHeight.constant = 0
            self.view.layoutIfNeeded()
        }, completion: nil)
    }
    
    @IBAction func rightArrowDate(_ sender: Any) {
        if PickerIsActiveFor == "year"{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.add(years: 1, months: 0, days: 0, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! < self.myDatepicker.maximumDate!{
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "yyyy"
                let year: String = dateFormatter.string(from:date!)
                dateFormatter.dateFormat = "MM"
                let month: String = dateFormatter.string(from:date!)
                dateFormatter.dateFormat = "dd"
                let day: String = dateFormatter.string(from:date!)
                dateFromCalendar = "\(year)-\(month)-\(day)"
                getHistoricalData(date: dateFromCalendar, data_for: "year")
                DateLbl.text = year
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
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "yyyy"
                let year: String = dateFormatter.string(from: date!)
                dateFormatter.dateFormat = "MM"
                let month: String = dateFormatter.string(from: date!)
                dateFormatter.dateFormat = "dd"
                let day: String = dateFormatter.string(from: date!)
                dateFromCalendar = "\(year)-\(month)-\(day)"
                dateFormatter.dateFormat = "MMM"
                let mon: String = dateFormatter.string(from:date!)
                DateLbl.text = "\(mon) \(year)"
                getHistoricalData(date: dateFromCalendar, data_for: "month")
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.subtract(years: 0, months: 1, days: 0, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
        }else if PickerIsActiveFor == "week"{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.add(years: 0, months: 0, days: 6, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! < self.myDatepicker.maximumDate! {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "yyyy"
                let year: String = dateFormatter.string(from: date!)
                dateFormatter.dateFormat = "MM"
                let month: String = dateFormatter.string(from: date!)
                dateFormatter.dateFormat = "dd"
                let day: String = dateFormatter.string(from: date!)
                dateFromCalendar = "\(year)-\(month)-\(day)"
                dateFormatter.dateFormat = "MMM"
                let mon: String = dateFormatter.string(from:date!)
                //last date
                let seventhpickerdate = self.myDatepicker.date
                let date1 = seventhpickerdate.subtract(years: 0, months: 0, days:6, hours: 0, minutes: 0, seconds: 0)
                
                dateFormatter.dateFormat = "dd"
                let day1: String = dateFormatter.string(from: date1!)
                dateFormatter.dateFormat = "MMM"
                let mon1: String = dateFormatter.string(from: date1!)
                DateLbl.text = "\(mon1) \(day1) \(year) - \(mon) \(day) \(year)"
                getHistoricalData(date: dateFromCalendar, data_for: "week")
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.subtract(years: 0, months: 0, days: 6, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
        }else{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.add(years: 0, months: 0, days: 1, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! < self.myDatepicker.maximumDate! {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "yyyy"
                let year: String = dateFormatter.string(from: date!)
                dateFormatter.dateFormat = "MM"
                let month: String = dateFormatter.string(from: date!)
                dateFormatter.dateFormat = "dd"
                let day: String = dateFormatter.string(from: date!)
                dateFromCalendar = "\(year)-\(month)-\(day)"
                dateFormatter.dateFormat = "MMM"
                let mon: String = dateFormatter.string(from:date!)
                DateLbl.text = "\(mon) \(day) \(year)"
                getHistoricalData(date: dateFromCalendar, data_for: "day")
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
            if date! < self.myDatepicker.maximumDate! {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "yyyy"
                let year: String = dateFormatter.string(from:date!)
                dateFormatter.dateFormat = "MM"
                let month: String = dateFormatter.string(from:date!)
                dateFormatter.dateFormat = "dd"
                let day: String = dateFormatter.string(from:date!)
                dateFromCalendar = "\(year)-\(month)-\(day)"
                DateLbl.text = year
                getHistoricalData(date: dateFromCalendar, data_for: "year")
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.add(years: 1, months: 0, days: 0, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
        }else if PickerIsActiveFor == "month"{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.subtract(years: 0, months: 1, days: 0, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! < self.myDatepicker.maximumDate! {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "yyyy"
                let year: String = dateFormatter.string(from: date!)
                dateFormatter.dateFormat = "MM"
                let month: String = dateFormatter.string(from: date!)
                dateFormatter.dateFormat = "dd"
                let day: String = dateFormatter.string(from: date!)
                dateFromCalendar = "\(year)-\(month)-\(day)"
                dateFormatter.dateFormat = "MMM"
                let mon: String = dateFormatter.string(from:date!)
                DateLbl.text = "\(mon) \(year)"
                getHistoricalData(date: dateFromCalendar, data_for: "month")
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.add(years: 0, months: 1, days: 0, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
        }else if PickerIsActiveFor == "week"{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.subtract(years: 0, months: 0, days: 6, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! < self.myDatepicker.maximumDate! {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "yyyy"
                let year: String = dateFormatter.string(from:date!)
                dateFormatter.dateFormat = "MM"
                let month: String = dateFormatter.string(from: date!)
                dateFormatter.dateFormat = "dd"
                let day: String = dateFormatter.string(from: date!)
                dateFromCalendar = "\(year)-\(month)-\(day)"
                dateFormatter.dateFormat = "MMM"
                let mon: String = dateFormatter.string(from:date!)
                //last date
                let seventhpickerdate = self.myDatepicker.date
                let date1 = seventhpickerdate.subtract(years: 0, months: 0, days: 6, hours: 0, minutes: 0, seconds: 0)
                dateFormatter.dateFormat = "dd"
                let day1: String = dateFormatter.string(from: date1!)
                dateFromCalendar = "\(year)-\(month)-\(day)"
                dateFormatter.dateFormat = "MMM"
                let mon1: String = dateFormatter.string(from: date1!)
                DateLbl.text = "\(mon1) \(day1) \(year) - \(mon) \(day) \(year)"
                getHistoricalData(date: dateFromCalendar, data_for: "week")
            }else{
                let pickerdate = self.myDatepicker.date
                let date = pickerdate.add(years: 0, months: 0, days: 6, hours: 0, minutes: 0, seconds: 0)
                self.myDatepicker.date = date!
            }
        }else{
            let pickerdate = self.myDatepicker.date
            let date = pickerdate.subtract(years: 0, months: 0, days: 1, hours: 0, minutes: 0, seconds: 0)
            self.myDatepicker.date = date!
            if date! < self.myDatepicker.maximumDate! {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "yyyy"
                let year: String = dateFormatter.string(from: date!)
                dateFormatter.dateFormat = "MM"
                let month: String = dateFormatter.string(from:date!)
                dateFormatter.dateFormat = "dd"
                let day: String = dateFormatter.string(from: date!)
                dateFromCalendar = "\(year)-\(month)-\(day)"
                dateFormatter.dateFormat = "MMM"
                let mon: String = dateFormatter.string(from:date!)
                DateLbl.text = "\(mon) \(day) \(year)"
                getHistoricalData(date: dateFromCalendar, data_for: "day")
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
                self.pickerViewHeight.constant = 260
            }else{
                self.pickerViewHeight.constant = 0
            }
            self.view.layoutIfNeeded()
        }, completion: nil)
    }
    
    @IBAction func BackBtnActioon(_ sender: Any) {
        needToRefreshLocationList = false
        needToRefresh = false
        
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func HistoricalBtnAction(_ sender: Any) {
        DispatchQueue.main.async(execute: {
            //This code will run in the main thread:
            let tableViewContent = self.table_view.contentSize.height
            self.table_View_Ht.constant = tableViewContent + 23
            self.mainViewHt.constant = tableViewContent + 360
        })
        
        myCollectionView.isHidden = true
        table_view.isHidden = false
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
        
        
        // self.view.setNeedsLayout()
        
        myCollectionView.reloadData()
        table_view.isHidden = true
        myCollectionView.isHidden = false
        let CollectionViewheight = self.myCollectionView.collectionViewLayout.collectionViewContentSize.height
        self.collectionview_Ht.constant = CollectionViewheight
        self.mainViewHt.constant = CollectionViewheight + 220
        
        IGpostBtn.isUserInteractionEnabled = false
        HistoricalBtn.isUserInteractionEnabled = true
        IGpostLbl.textColor = hexStringToUIColor(hex: "#374785")
        IGpostLbl.font = UIFont(name:"OpenSans-Bold", size: 13)
        HistoricalLbl.textColor = hexStringToUIColor(hex: "#9FCFFF")
        HistoricalLbl.font = UIFont(name:"OpenSans-Bold", size: 12)
        BlueThickLine1.isHidden = true
        BlueThickLine2.isHidden = false
        
    }
    
    @IBAction func alertBellBtn(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "SetAlertVC") as! SetAlertVC
        vc.alertToEditValue = NSDictionary()
        vc.alertFromDetail = alertWithHistData
        selectedLocationForAlert = locationname
        locationIDforAlert = "\(Location_ID)"
        self.present(vc, animated: true, completion: nil)
        
    }
}
extension DetailByLocationVC:UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout
{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
        numberOfCell = images.count / 6
        let cellnum = images.count % 6 != 0 ? 1:0
        return numberOfCell + cellnum
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeCVCell", for: indexPath) as! HomeCVCell
        return  cell
//        if indexPath.row % 2 == 0 && indexPath.row != 0 && indexPath.row != numberOfCell{
//            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeCVCell1", for: indexPath) as! HomeCVCell1
//            cell.smallImgHeight.constant = collectionView.frame.width/3 - 0.666
//            cell.largeImgHeight.constant = collectionView.frame.width/1.5 - 0.5
//            cell.ImgView0.isHidden = false
//            cell.ImgView1.isHidden = false
//            cell.ImgView2.isHidden = false
//            cell.ImgView3.isHidden = false
//            cell.ImgView4.isHidden = false
//            cell.ImgView5.isHidden = false
//            cell.gradImgView0.isHidden = false
//            cell.gradImgView1.isHidden = false
//            cell.gradImgView2.isHidden = false
//            cell.gradImgView3.isHidden = false
//            cell.gradImgView4.isHidden = false
//            cell.gradImgView5.isHidden = false
//            cell.titleOfImg0.isHidden = false
//            cell.titleOfImg1.isHidden = false
//            cell.titleOfImg2.isHidden = false
//            cell.titleOfImg3.isHidden = false
//            cell.titleOfImg4.isHidden = false
//            cell.titleOfImg5.isHidden = false
//            cell.titleOfImg0.text = titles[indexPath.row * 6]
//            cell.titleOfImg1.text = titles[indexPath.row * 6 + 1]
//            cell.titleOfImg2.text = titles[indexPath.row * 6 + 2]
//            cell.titleOfImg3.text = titles[indexPath.row * 6 + 3]
//            cell.titleOfImg4.text = titles[indexPath.row * 6 + 4]
//            cell.titleOfImg5.text = titles[indexPath.row * 6 + 5]
//            cell.ImgView0.image = UIImage(named:  images[indexPath.row * 6])
//            cell.ImgView1.image = UIImage(named:  images[indexPath.row * 6 + 1])
//            cell.ImgView2.image = UIImage(named:  images[indexPath.row * 6 + 2])
//            cell.ImgView3.image = UIImage(named:  images[indexPath.row * 6 + 3])
//            cell.ImgView4.image = UIImage(named:  images[indexPath.row * 6 + 4])
//            cell.ImgView5.image = UIImage(named:  images[indexPath.row * 6 + 5])
//            return cell
//
//        }else if indexPath.row == numberOfCell {
//            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeCVCell1", for: indexPath) as! HomeCVCell1
//            cell.smallImgHeight.constant = collectionView.frame.width/3 - 0.666
//            cell.largeImgHeight.constant = collectionView.frame.width/1.5 - 0.5
//            switch remaindercell {
//            case 0:cell.ImgView0.image = UIImage(named:  images[indexPath.row * 6])
//            cell.ImgView1.image = UIImage(named:  images[indexPath.row * 6 + 1])
//            cell.ImgView2.image = UIImage(named:  images[indexPath.row * 6 + 2])
//            cell.ImgView3.image = UIImage(named:  images[indexPath.row * 6 + 3])
//            cell.ImgView4.image = UIImage(named:  images[indexPath.row * 6 + 4])
//            cell.ImgView5.image = UIImage(named:  images[indexPath.row * 6 + 5])
//            cell.titleOfImg0.text = titles[indexPath.row * 6]
//            cell.titleOfImg1.text = titles[indexPath.row * 6 + 1]
//            cell.titleOfImg2.text = titles[indexPath.row * 6 + 2]
//            cell.titleOfImg3.text = titles[indexPath.row * 6 + 3]
//            cell.titleOfImg4.text = titles[indexPath.row * 6 + 4]
//            cell.titleOfImg5.text = titles[indexPath.row * 6 + 5]
//            case 1:cell.ImgView0.image = UIImage(named:  images[indexPath.row * 6])
//            cell.titleOfImg0.text = titles[indexPath.row * 6]
//            cell.titleOfImg1.isHidden = true
//            cell.titleOfImg2.isHidden = true
//            cell.titleOfImg3.isHidden = true
//            cell.titleOfImg4.isHidden = true
//            cell.titleOfImg5.isHidden = true
//            cell.gradImgView1.isHidden = true
//            cell.gradImgView2.isHidden = true
//            cell.gradImgView3.isHidden = true
//            cell.gradImgView4.isHidden = true
//            cell.gradImgView5.isHidden = true
//            cell.ImgView1.isHidden = true
//            cell.ImgView2.isHidden = true
//            cell.ImgView3.isHidden = true
//            cell.ImgView4.isHidden = true
//            cell.ImgView5.isHidden = true
//            case 2:cell.ImgView0.image = UIImage(named:  images[indexPath.row * 6])
//            cell.ImgView1.image = UIImage(named:  images[indexPath.row * 6 + 1])
//            cell.titleOfImg0.text = titles[indexPath.row * 6]
//            cell.titleOfImg1.text = titles[indexPath.row * 6 + 1]
//            cell.titleOfImg2.isHidden = true
//            cell.titleOfImg3.isHidden = true
//            cell.titleOfImg4.isHidden = true
//            cell.titleOfImg5.isHidden = true
//            cell.ImgView2.isHidden = true
//            cell.ImgView3.isHidden = true
//            cell.ImgView4.isHidden = true
//            cell.ImgView5.isHidden = true
//            cell.gradImgView2.isHidden = true
//            cell.gradImgView3.isHidden = true
//            cell.gradImgView4.isHidden = true
//            cell.gradImgView5.isHidden = true
//            case 3:cell.ImgView0.image = UIImage(named:  images[indexPath.row * 6])
//            cell.ImgView1.image = UIImage(named:  images[indexPath.row * 6 + 1])
//            cell.ImgView2.image = UIImage(named:  images[indexPath.row * 6 + 2])
//            cell.titleOfImg0.text = titles[indexPath.row * 6]
//            cell.titleOfImg1.text = titles[indexPath.row * 6 + 1]
//            cell.titleOfImg2.text = titles[indexPath.row * 6 + 2]
//            cell.titleOfImg3.isHidden = true
//            cell.titleOfImg4.isHidden = true
//            cell.titleOfImg5.isHidden = true
//            cell.gradImgView3.isHidden = true
//            cell.gradImgView4.isHidden = true
//            cell.gradImgView5.isHidden = true
//            cell.ImgView3.isHidden = true
//            cell.ImgView4.isHidden = true
//            cell.ImgView5.isHidden = true
//            case 4:cell.ImgView0.image = UIImage(named:  images[indexPath.row * 6])
//            cell.ImgView1.image = UIImage(named:  images[indexPath.row * 6 + 1])
//            cell.ImgView2.image = UIImage(named:  images[indexPath.row * 6 + 2])
//            cell.ImgView3.image = UIImage(named:  images[indexPath.row * 6 + 3])
//            cell.titleOfImg0.text = titles[indexPath.row * 6]
//            cell.titleOfImg1.text = titles[indexPath.row * 6 + 1]
//            cell.titleOfImg2.text = titles[indexPath.row * 6 + 2]
//            cell.titleOfImg3.text = titles[indexPath.row * 6 + 3]
//            cell.titleOfImg4.isHidden = true
//            cell.titleOfImg5.isHidden = true
//            cell.gradImgView4.isHidden = true
//            cell.gradImgView5.isHidden = true
//            cell.ImgView4.isHidden = true
//            cell.ImgView5.isHidden = true
//            case 5:cell.ImgView0.image = UIImage(named:  images[indexPath.row * 6])
//            cell.ImgView1.image = UIImage(named:  images[indexPath.row * 6 + 1])
//            cell.ImgView2.image = UIImage(named:  images[indexPath.row * 6 + 2])
//            cell.ImgView3.image = UIImage(named:  images[indexPath.row * 6 + 3])
//            cell.ImgView4.image = UIImage(named:  images[indexPath.row * 6 + 4])
//            cell.titleOfImg0.text = titles[indexPath.row * 6]
//            cell.titleOfImg1.text = titles[indexPath.row * 6 + 1]
//            cell.titleOfImg2.text = titles[indexPath.row * 6 + 2]
//            cell.titleOfImg3.text = titles[indexPath.row * 6 + 3]
//            cell.titleOfImg4.text = titles[indexPath.row * 6 + 4]
//            cell.titleOfImg5.isHidden = true
//            cell.ImgView5.isHidden = true
//            cell.gradImgView5.isHidden = true
//            default:
//                break
//            }
//            return cell
//        }else if  indexPath.row != numberOfCell && indexPath.row != 0{
//            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeCVCell2", for: indexPath) as! HomeCVCell2
//            cell.smallImgHeight.constant = collectionView.frame.width/3 - 0.666
//            cell.largeImgHeight.constant = collectionView.frame.width/1.5 - 0.5
//            cell.ImgView0.isHidden = false
//            cell.ImgView1.isHidden = false
//            cell.ImgView2.isHidden = false
//            cell.ImgView3.isHidden = false
//            cell.ImgView4.isHidden = false
//            cell.ImgView5.isHidden = false
//            cell.gradImgView0.isHidden = false
//            cell.gradImgView1.isHidden = false
//            cell.gradImgView2.isHidden = false
//            cell.gradImgView3.isHidden = false
//            cell.gradImgView4.isHidden = false
//            cell.gradImgView5.isHidden = false
//            cell.titleOfImg0.isHidden = false
//            cell.titleOfImg1.isHidden = false
//            cell.titleOfImg2.isHidden = false
//            cell.titleOfImg3.isHidden = false
//            cell.titleOfImg4.isHidden = false
//            cell.titleOfImg5.isHidden = false
//            cell.titleOfImg0.text = titles[indexPath.row * 6]
//            cell.titleOfImg1.text = titles[indexPath.row * 6 + 1]
//            cell.titleOfImg2.text = titles[indexPath.row * 6 + 2]
//            cell.titleOfImg3.text = titles[indexPath.row * 6 + 3]
//            cell.titleOfImg4.text = titles[indexPath.row * 6 + 4]
//            cell.titleOfImg5.text = titles[indexPath.row * 6 + 5]
//            cell.ImgView0.image = UIImage(named: images[indexPath.row * 6])
//            cell.ImgView1.image = UIImage(named: images[indexPath.row * 6 + 1])
//            cell.ImgView2.image = UIImage(named: images[indexPath.row * 6 + 2])
//            cell.ImgView3.image = UIImage(named: images[indexPath.row * 6 + 3])
//            cell.ImgView4.image = UIImage(named: images[indexPath.row * 6 + 4])
//            cell.ImgView5.image = UIImage(named: images[indexPath.row * 6 + 5])
//            return cell
//        }else{
//            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "HomeCVCell1", for: indexPath) as! HomeCVCell1
//            cell.smallImgHeight.constant = collectionView.frame.width/3 - 0.666
//            cell.largeImgHeight.constant = collectionView.frame.width/1.5 - 0.5
//            cell.ImgView0.isHidden = false
//            cell.ImgView1.isHidden = false
//            cell.ImgView2.isHidden = false
//            cell.ImgView3.isHidden = false
//            cell.ImgView4.isHidden = false
//            cell.ImgView5.isHidden = false
//            cell.gradImgView0.isHidden = false
//            cell.gradImgView1.isHidden = false
//            cell.gradImgView2.isHidden = false
//            cell.gradImgView3.isHidden = false
//            cell.gradImgView4.isHidden = false
//            cell.gradImgView5.isHidden = false
//            cell.titleOfImg0.isHidden = false
//            cell.titleOfImg1.isHidden = false
//            cell.titleOfImg2.isHidden = false
//            cell.titleOfImg3.isHidden = false
//            cell.titleOfImg4.isHidden = false
//            cell.titleOfImg5.isHidden = false
//            cell.titleOfImg0.text = titles[indexPath.row ]
//            cell.titleOfImg1.text = titles[indexPath.row + 1]
//            cell.titleOfImg2.text = titles[indexPath.row + 2]
//            cell.titleOfImg3.text = titles[indexPath.row + 3]
//            cell.titleOfImg4.text = titles[indexPath.row + 4]
//            cell.titleOfImg5.text = titles[indexPath.row + 5]
//            cell.ImgView0.image = UIImage(named: images[indexPath.row])
//            cell.ImgView1.image = UIImage(named: images[indexPath.row + 1])
//            cell.ImgView2.image = UIImage(named: images[indexPath.row + 2])
//            cell.ImgView3.image = UIImage(named: images[indexPath.row + 3])
//            cell.ImgView4.image = UIImage(named: images[indexPath.row + 4])
//            cell.ImgView5.image = UIImage(named: images[indexPath.row + 5])
//            return cell
//        }
        
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if indexPath.row == numberOfCell{
            if remaindercell < 4{
                return CGSize(width:collectionView.frame.width, height: collectionView.frame.width/3)
            }else{
                return CGSize(width:collectionView.frame.width, height: collectionView.frame.width)
            }
        }else{
            return CGSize(width:collectionView.frame.width, height: collectionView.frame.width)
        }
    }
    //    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
    //        if indexPath.row == 0 || indexPath.row == 7 || indexPath.row == 19 || indexPath.row == 12 {
    //            let width = collectionView.frame.width/1.5
    //            return CGSize(width: width, height: width)
    //
    //        }else{
    //            let width = collectionView.frame.width/3
    //            return CGSize(width: width, height: width)
    //        }
    //    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 1
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        print(indexPath.row)
    }
}

//extension DetailByLocationVC:UITableViewDelegate,UITableViewDataSource{
//
//    //MARK: CLICK EVENT ON CHART
////    public func aaChartView(_ aaChartView: AAChartView, moveOverEventMessage: AAMoveOverEventMessageModel) {
////        let indexpath = aaChartView.tag
////        let index = moveOverEventMessage.index!
////        let IndexPath = NSIndexPath(row: indexpath, section: 0)
////        let cell = table_view.cellForRow(at: IndexPath as IndexPath) as! DetailByLocationTVCell
////        // aaChartView(AAChartView, moveOverEventMessage: AAMoveOverEventMessageModel)
////        if indexpath == 1{
////            aaChartModel2.tooltipEnabled(true)
////            let surfHt = surf[index]
////            alertWithHistData.setValue(surfHt, forKey: "waveheight_max")
////            alertWithHistData.setValue(true, forKey: "is_waveheight")
////            let surfdir = surfDir[index]
////            alertWithHistData.setValue(surfdir, forKey: "wavedirection_max")
////            alertWithHistData.setValue(true, forKey: "is_wavedirection")
////            let dirStr = Get_Direction(Direction_in_Degree: surfdir)
////            let surfdur = surfDura[index]
////            alertWithHistData.setValue(surfdur, forKey: "waveperiod_max")
////            alertWithHistData.setValue(true, forKey: "is_waveperiod")
////            if UNITS == "Metric"{
////                cell.rangeLbl.text = "\(surfHt)Mt at \(surfdur)s \(dirStr) \(surfdir)°"
////            }else{
////                cell.rangeLbl.text = "\(surfHt)ft at \(surfdur)s \(dirStr) \(surfdir)°"
////            }
////        }else if indexpath == 2{
////
////            let swellHt = swell[index]
////            alertWithHistData.setValue(swellHt, forKey: "swellheightmax")
////            alertWithHistData.setValue(true, forKey: "is_secondaryswell_height")
////            let swelldir = swellDir[index]
////            alertWithHistData.setValue(swelldir, forKey: "Swell_directionmax")
////            alertWithHistData.setValue(true, forKey: "is_secondaryswell_direction")
////            let dirStr = Get_Direction(Direction_in_Degree: swelldir)
////            let swelldur = swellDura[index]
////            alertWithHistData.setValue(swelldur, forKey: "swellperiodmax")
////            alertWithHistData.setValue(true, forKey: "is_secondaryswell_period")
////            if UNITS == "Metric"{
////                cell.rangeLbl.text = "\(swellHt)Mt at \(swelldur)s \(dirStr) \(swelldir)°"
////            }else{
////                cell.rangeLbl.text = "\(swellHt)ft at \(swelldur)s \(dirStr) \(swelldir)°"
////            }
////        }else if indexpath == 3{
////            let windSpeed = wind[index]
////            alertWithHistData.setValue(windSpeed, forKey: "windspeed_max")
////            alertWithHistData.setValue(true, forKey: "is_windspeed")
////            let winddir = windDir[index]
////            alertWithHistData.setValue(winddir, forKey: "winddirection_max")
////            alertWithHistData.setValue(true, forKey: "is_winddirection")
////            let dirStr = Get_Direction(Direction_in_Degree: winddir)
////            if UNITS == "Metric"{
////                cell.rangeLbl.text = "\(windSpeed)mps \(dirStr) \(winddir)°"
////            }else{
////                cell.rangeLbl.text = "\(windSpeed)mi/h \(dirStr) \(winddir)°"
////            }
////        }else if indexpath == 4{
////            let tideHt = tide[index]
////            alertWithHistData.setValue(tideHt, forKey: "tideheight_max")
////            alertWithHistData.setValue(true, forKey: "is_tide_height")
////            if UNITS == "Metric"{
////                cell.rangeLbl.text = "\(tideHt)Mt"
////            }else{
////                cell.rangeLbl.text = "\(tideHt)ft"
////            }
////        }
////    }
//
//    //MARK: TABLEVIEW DATASOURCE
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        return 7
//    }
//
////    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
////
////        if indexPath.row == 0 || indexPath.row == 1 || indexPath.row == 2 || indexPath.row == 3 || indexPath.row == 4{
////            let cell = tableView.dequeueReusableCell(withIdentifier: "DetailByLocationTVCell", for: indexPath) as! DetailByLocationTVCell
////            cell.dropShadowSurfable()
////            if indexPath.row == 0{
////                cell.web_view.isHidden = false
////                cell.graphForLbl.isHidden = true
////                cell.rangeLbl.isHidden = true
////                let Url = URL(string: "https://embed.windy.com/embed2.html?lat=\(self.latitude ?? "-38.753")&lon=\(self.longitude ?? "143.371")&zoom=8&level=surface&overlay=gust&menu=remove&message=true&marker=&calendar=&pressure=&type=map&location=coordinates&detail=&detailLat=\(self.latitude ?? "-38.753")&detailLon=\(self.longitude ?? "143.371")&metricWind=default&metricTemp=default&radarRange=-1")
////                cell.web_view.navigationDelegate = self
////                let urlRequest = URLRequest.init(url:Url!)
////                cell.web_view.load(urlRequest)
////                return cell
////
////            }else if indexPath.row == 1{
////
////                cell.web_view.isHidden = true
////                cell.graphForLbl.isHidden = false
////                cell.rangeLbl.isHidden = false
////                if UNITS == "Metric"{
////                    cell.graphForLbl .text = "Surf (Mt)"
////                }else{
////                    cell.graphForLbl .text = "Surf (ft)"
////                }
////                //let aaChartView = AAChartView()
////                aaChartView1.frame = CGRect(x: 0, y:35, width: cell.frame.width , height: cell.frame.height - 35)
////                aaChartView1.delegate = self as AAChartViewDelegate
////                aaChartView1.tag = indexPath.row
////                //                var  aaChartModel = AAChartModel()
////                aaChartModel1 = aaChartModel1.touchEventEnabled(true)
////                aaChartModel1.chartType(.line)
////                    .title("")
////                    .colorsTheme(["#FF6363"])//,"#C8E5F5","#D163FF","#E6EB59"])
////                    .axisColor("#374785")
////                    .legendEnabled(false)
////                    .categories(self.dateData)
////                    .dataLabelEnabled(false)
////                    .inverted(false)
////                    .series([AASeriesElement()
////                        .name("Surf height")
////                        .allowPointSelect(false)
////                        .data(self.surf)
////                        .toDic()!,
////                        ])
////                aaChartView1.aa_drawChartWithChartModel(aaChartModel1)
////                cell.addSubview(aaChartView1)
////                return cell
////            }else if indexPath.row == 2{
////                cell.web_view.isHidden = true
////                cell.graphForLbl.isHidden = false
////                cell.rangeLbl.isHidden = false
////                if UNITS == "Metric"{
////                    cell.graphForLbl .text = "Swell (Mt)"
////                }else{
////                    cell.graphForLbl .text = "Swell (ft)"
////                }
////                // let  ChartView = AAChartView()
////                aaChartView2.frame = CGRect(x: 0, y:35, width: cell.frame.width , height: cell.frame.height - 35 )
////                aaChartView2.delegate = self as AAChartViewDelegate
////                aaChartView2.tag = indexPath.row
////                // var  aaChartModel = AAChartModel()
////                aaChartModel2 = aaChartModel2.touchEventEnabled(true)
////                aaChartModel2.chartType(.line)
////                    .title("")
////                    .colorsTheme(["#FF6363"])
////                    .axisColor("#374785")
////                    .legendEnabled(false)
////                    .categories(self.dateData)
////                    .dataLabelEnabled(false)
////                    .touchEventEnabled(true)
////                    .inverted(false)
////                    .series([AASeriesElement()
////                        .name("Swell height")
////                        .allowPointSelect(false)
////                        .data(self.swell)
////                        .toDic()!,
////                        ])
////                aaChartView2.aa_drawChartWithChartModel(aaChartModel2)
////                cell.addSubview(aaChartView2)
////                return cell
////            }else if indexPath.row == 3{
////                cell.web_view.isHidden = true
////                cell.graphForLbl.isHidden = false
////                cell.rangeLbl.isHidden = false
////                if UNITS == "Metric"{
////                    cell.graphForLbl .text = "Wind (mt/s)"
////                }else{
////                    cell.graphForLbl .text = "Wind (mi/h)"
////                }
////                let  ChartView = AAChartView()
////                ChartView.frame = CGRect(x: 0, y:35, width: cell.frame.width , height: cell.frame.height - 35)
////                ChartView.delegate = self as AAChartViewDelegate
////                ChartView.tag = indexPath.row
////                var  aaChartModel = AAChartModel()
////                aaChartModel = aaChartModel.touchEventEnabled(true)
////                aaChartModel.chartType(.line)
////                    .title("")
////                    .colorsTheme(["#FF6363"])
////                    .axisColor("#374785")
////                    .legendEnabled(false)
////                    .categories(self.dateData)
////                    .dataLabelEnabled(false)
////                    .touchEventEnabled(true)
////                    .inverted(false)
////                    .series([ AASeriesElement()
////                        .name("Wind speed")
////                        .allowPointSelect(false)
////                        .data(self.wind)
////                        .toDic()!,
////                        ])
////                ChartView.aa_drawChartWithChartModel(aaChartModel)
////                cell.addSubview(ChartView)
////                return cell
////            }else{
////                cell.web_view.isHidden = true
////                cell.graphForLbl.isHidden = false
////                cell.rangeLbl.isHidden = false
////                if UNITS == "Metric"{
////                    cell.graphForLbl .text = "Tide (Mt)"
////                }else{
////                    cell.graphForLbl .text = "Tide (ft)"
////                }
////                let  ChartView = AAChartView()
////                ChartView.frame = CGRect(x: 0, y:35, width: cell.frame.width , height: cell.frame.height - 35 )
////                ChartView.delegate = self as AAChartViewDelegate
////                ChartView.tag = indexPath.row
////                var  aaChartModel = AAChartModel()
////                aaChartModel = aaChartModel.touchEventEnabled(true)
////                aaChartModel.chartType(.line)
////                    .title("")
////                    .colorsTheme(["#FF6363"])
////                    .axisColor("#374785")
////                    .legendEnabled(false)
////                    .categories(self.dateData)
////                    .dataLabelEnabled(false)
////                    .touchEventEnabled(true)
////                    .inverted(false)
////                    .series([
////                        AASeriesElement()
////                            .name("Tide height")
////                            .allowPointSelect(false)
////                            .data(self.tide)
////                            .toDic()!,
////                        ])
////                ChartView.aa_drawChartWithChartModel(aaChartModel)
////                cell.addSubview(ChartView)
////                return cell
////            }
////        }else{
////            let cell = tableView.dequeueReusableCell(withIdentifier: "DetailByLocWeatherTVCell", for: indexPath) as! DetailByLocWeatherTVCell
////
////            if indexPath.row == 5{
////                cell.dateData = dateData
////                cell.weather = weather
////                cell.weatherImg = weatherImg
////                if UNITS == "Metric"{
////                    cell.CellHeadingLbl.text = "Weather (°C)"
////                }else{
////                    cell.CellHeadingLbl.text = "Weather (°F)"
////                }
////                cell.TvIndexPath = indexPath.row
////                cell.weatherCollectionView.reloadData()
////                return cell
////            }else{
////                cell.dateData = dateData
////                cell.waterTemp = waterTemp
////                cell.TvIndexPath = indexPath.row
////                if UNITS == "Metric"{
////                    cell.CellHeadingLbl.text = "Water Temp (°C)"
////                }else{
////                    cell.CellHeadingLbl.text = "Water Temp (°F)"
////                }
////                cell.weatherCollectionView.reloadData()
////                return cell
////            }
////        }
////    }
//    //MARK: TABLEVIEW DELEGATE
//    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        return 220
//    }
//
//}

