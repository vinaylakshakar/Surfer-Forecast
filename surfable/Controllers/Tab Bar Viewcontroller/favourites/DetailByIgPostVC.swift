//
//  DetailByIgPostVC.swift
//  surfable
//
//  Created by Silstone Group on 02/04/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import SDWebImage

class DetailByIgPostVC: UIViewController {
    
    var images = [String]()
    var titles = [String]()
    var selectedIndexapth = 12900
    var todayIndexPath = Int()
    var dateFromCalendar = ""
    var index = Int()
    var Image_Detail = ""
    var Image_Desc:String?
    var Img_ID = ""
    var Loc_ID = ""
    var latitude:String?
    var longitude:String?
    var call = HttpClientApi()
    var allIGData = [NSDictionary]()
    var imageData = NSDictionary()
    // current weather
    var windWaveDir  = [Double]()
    var windWaveHt   = [Double]()
    var windWavePer  = [Double]()
    var visibility = [Double]()
    var pressure   = [Double]()
    var humidity    = [Double]()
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
    var timeData = [String]()
    var weatherText = [String]()
    var date = [String]()
    var dateAndDayData = [String]()
//    let aaChartView1 = AAChartView()
//    let aaChartView2 = AAChartView()
//    let aaChartView3 = AAChartView()
//    let aaChartView4 = AAChartView()
//    var aaChartModel1 = AAChartModel()
//    var  aaChartModel2 = AAChartModel()
//    var  aaChartModel3 = AAChartModel()
//    var  aaChartModel4 = AAChartModel()
     @IBOutlet weak var viewContainedLabels: UIView!
     @IBOutlet weak var forecastCollectionView: UICollectionView!
    @IBOutlet weak var table_view: UITableView!
    @IBOutlet weak var fav_Img: UIImageView!
    @IBOutlet weak var share_Img: UIImageView!
    @IBOutlet weak var like_Img: UIImageView!
    @IBOutlet weak var loc_name: UILabel!
    @IBOutlet weak var loc_region: UILabel!
    @IBOutlet weak var ImgUser_name: UILabel!
    @IBOutlet weak var IGlikecounts: UILabel!
    @IBOutlet weak var IGDate: UILabel!
    @IBOutlet weak var IGtime: UILabel!
    @IBOutlet weak var Img_Description: UITextView!
    @IBOutlet weak var imageDetail: UIImageView!
    @IBOutlet weak var LeftArrowBtn: UIButton!
    @IBOutlet weak var rightArrowBtn: UIButton!
    @IBOutlet weak var eyeImg: UIImageView!
    @IBOutlet weak var TagView: UIView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupProgressHud(view: forecastCollectionView)
        setupProgressHud(view: view)
        viewContainedLabels.dropShadow(scale: true)
//        forecastCollectionView.contentInset = UIEdgeInsets(top:0, left: 0, bottom: 0, right: 5)
        Img_Description.isScrollEnabled = false
        
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        // setup_imageDetail()
        alertWithHistData.removeAllObjects()
        setup_imageData(index:index)
        HandleSwipeGesture()
    }
    override func viewDidAppear(_ animated: Bool) {
        Img_Description.isScrollEnabled = true
    }
    
    func setup_imageDetail() {
        self.view.showProgress()
        
        imageDetail.sd_setImage(with: URL(string:Image_Detail), placeholderImage: UIImage(named: "1"), options: .continueInBackground, completed: nil)
        //        call.callGetApi(apiFor:"GetImagedetails", parameters: "user_id=\(USER_ID)&location_id=\(Loc_ID)&Ig_imageid=\(Img_ID)") { (response) in
        //            if response.result.value != nil{
        //                let responsevalue = response.result.value as! [String:AnyObject]
        //                let status = responsevalue["status"] as! String
        if allIGData.count != 0{
            
            self.imageData = self.allIGData[index]
            self.Img_Description.text = self.imageData["Imagediscription"] as? String
            let likecount = self.imageData["IGlikecounts"] as? Int
            self.IGlikecounts.text = "\(likecount ?? 0)"
            self.loc_name.text = self.imageData["locationname"] as? String
            self.loc_region.text = self.imageData["region"] as? String
            self.ImgUser_name.text = self.imageData["userName"] as? String
            let myString = self.imageData["datetime"] as? String
            let myStringArr = myString?.components(separatedBy: "-")
            self.IGDate.text = myStringArr?[0]
            self.IGtime.text = myStringArr?[1]
            let FavImg = self.imageData["favimage"] as? Bool
            let Favloc = self.imageData["favlocation"] as? Bool
            self.fav_Img.image = Favloc == true ? UIImage(named: "favourite_selected") : UIImage(named: "favourite_unselected")
            self.like_Img.image = FavImg == true ? UIImage(named: "like") : UIImage(named: "like_grey")
            self.view.dismissProgress()
        }else{
            self.PresentAlert(message: "No record found.", title: "SURFER Forecast")
            self.view.dismissProgress()
        }
    }
    
    //MARK:-
    func setup_imageData(index:Int) {
        self.view.showProgress()
        needToRefresh = false
        if allIGData.count != 0{
            let Imgdetail = self.allIGData[index]
            let image = Imgdetail["ImageUrl"] as? String
            UIView.transition(with: imageDetail,
                              duration: 0.75,
                              options: .transitionCrossDissolve,
                              animations: { self.imageDetail.sd_setImage(with: URL(string:image ?? "1" ), placeholderImage: UIImage(named: "1"), options: .continueInBackground, completed: nil) },
                              completion: nil)
            
            self.Img_Description.text = Imgdetail["Imagediscription"] as? String
            self.Loc_ID = Imgdetail["locationid"] as? String ?? ""
            self.Img_ID = Imgdetail["Imageid"] as! String
            let likecount = Imgdetail["IGlikecounts"] as? Int
            self.IGlikecounts.text = "\(likecount ?? 0)"
            self.loc_name.text = Imgdetail["locationname"] as? String
            self.loc_region.text = Imgdetail["region"] as? String
            self.ImgUser_name.text = Imgdetail["user_name"] as? String
            if Imgdetail["post_time"] is NSNull{
                self.IGDate.text = ""
                self.IGtime.text = ""
            }else{
                if  Imgdetail["post_time"] as? String != ""{
                    let myString = Imgdetail["post_time"] as? String
                    let myStringArr = myString?.components(separatedBy: "-")
                    self.IGDate.text = myStringArr?[0]
                    self.IGtime.text = myStringArr?[1]
                    let dateFormatter = DateFormatter()
                    dateFormatter.dateFormat = "d MMM yyyy"
                    let date = dateFormatter.date(from: (myStringArr?[0])!)
                    dateFormatter.dateFormat = "yyyy"
                    let year: String = dateFormatter.string(from:date!)
                    dateFormatter.dateFormat = "MM"
                    let month: String = dateFormatter.string(from:date!)
                    dateFormatter.dateFormat = "dd"
                    let day: String = dateFormatter.string(from:date!)
                    dateFromCalendar = "\(year)-\(month)-\(day)"
                }
            }
           
            let FavImg = Imgdetail["favimage"] as? Bool
            let Favloc = Imgdetail["favlocation"] as? Bool
            self.fav_Img.image = Favloc == true ? UIImage(named: "favourite_selected") : UIImage(named: "favourite_unselected")
            self.like_Img.image = FavImg == true ? UIImage(named: "like") : UIImage(named: "like_grey")
            //getHistoricalData
            getHistoricalData(index:index)
            self.view.dismissProgress()
        }else{
            // self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
            self.view.dismissProgress()
            let imgurl = images[index]
            UIView.transition(with: imageDetail,
                              duration: 0.75,
                              options: .transitionCrossDissolve,
                              animations: { self.imageDetail.sd_setImage(with: URL(string:imgurl), placeholderImage: UIImage(named: "1"), options: .continueInBackground, completed: nil) },
                              completion: nil)
            self.Img_Description.text = titles[index]
        }
    }
    //MARK: Current Weather data
    func removeArrData() {
        self.surf.removeAll()
        self.swell.removeAll()
        self.wind.removeAll()
        self.tide.removeAll()
        self.waterTemp.removeAll()
        self.weather.removeAll()
        self.weatherImg.removeAll()
        self.dateData.removeAll()
        self.timeData.removeAll()
        self.dateAndDayData.removeAll()
    }
    
    func getHistoricalData(index:Int) {
        self.forecastCollectionView.showProgress()
        if self.allIGData.count != 0{
            let Imgdetail = self.allIGData[index]
            self.latitude = Imgdetail["lattitude"] as? String
            self.longitude = Imgdetail["longittude"] as? String
            
            let params = "userid=\(USER_ID)&lat=\(self.latitude ?? "")&lon=\(self.longitude ?? "")&datetime=\(dateFromCalendar)&data_for=week"
            call.callGetApi(apiFor: "GetForecast_historicalData", parameters: params) { (response) in
                if response.result.value != nil{
                    self.removeArrData()
                    let value = response.result.value as! NSDictionary
                    let status = value["status"] as! String
                    if status == "success"{
                        let data = value["Data"] as! [NSDictionary]
                        for i in data{
                            let windWaveDir = i["windWaveDirection"] as? Double
                            self.windWaveDir.append(windWaveDir?.rounded(toPlaces: 2) ?? 0)
                            let windWaveHt = i["windWaveHeight"] as? Double
                            self.windWaveHt.append(windWaveHt?.rounded(toPlaces: 2) ?? 0)
                            let windWavePer = i["windWavePeriod"] as? Double
                            self.windWavePer.append(windWavePer?.rounded(toPlaces: 2) ?? 0)
                            let humidity = i["humidity"] as? Double
                            self.humidity.append(humidity?.rounded(toPlaces: 2) ?? 0)
                            let visibility = i["visibility"] as? Double
                            self.visibility.append(visibility?.rounded(toPlaces: 2) ?? 0)
                            let press   = i["pressure"] as? Double
                            let pressureInBar = press != nil ? ((press ?? 0.0) / 1000) : 0.0
                            self.pressure.append(pressureInBar.rounded(toPlaces: 2))
                            let surfDir = i["surfdirection"] as? Double
                            self.surfDir.append(surfDir?.rounded(toPlaces: 2) ?? 0)
                            let surfheight = i["surfheight"] as? Double ?? 0
                            if UNITS == "Metric"{
                                self.surf.append(surfheight.rounded(toPlaces: 2))
                            }else{
                                let ht = surfheight.roundedHeightMeterToFeet(roundPlaces: 2)
                                self.surf.append(Double(ht) )
                            }
                            let surfDur = i["surfduration"] as? Double ?? 0
                            self.surfDura.append(surfDur.rounded(toPlaces: 2))
                            let swellheight = i["swellheight"] as? Double ?? 0
                            if UNITS == "Metric"{
                                self.swell.append(swellheight.rounded(toPlaces: 2))
                            }else{
                                let ht = swellheight.roundedHeightMeterToFeet(roundPlaces: 2)
                                self.swell.append(Double(ht) )
                            }
                            let swellDir = i["swelldirection"] as? Double
                            self.swellDir.append(swellDir?.rounded(toPlaces: 2) ?? 0)
                            let swellDur = i["swellduration"] as? Double
                            self.swellDura.append(swellDur?.rounded(toPlaces: 2) ?? 0)
                            let windSpeed = i["windSpeed"] as? Double ?? 0
                            if UNITS == "Metric"{
                                self.wind.append(windSpeed.rounded(toPlaces: 2))
                            }else{
                                let speed = windSpeed.roundedSpeedMpsToMph(roundPlaces: 2)
                                self.wind.append(Double(speed) )
                            }
                            let windDir = i["windDirection"] as? Double
                            self.windDir.append(windDir?.rounded(toPlaces: 2) ?? 0)
                            let tide = i["tide"] as? Double ?? 0
                            if UNITS == "Metric"{
                                self.tide.append(tide.rounded(toPlaces: 2))
                            }else{
                                let ht = tide.roundedHeightMeterToFeet(roundPlaces: 2)
                                self.tide.append(Double(ht) )
                            }
                            let watertemprature = i["watertemprature"] as? Double ?? 0
                            if UNITS == "Metric"{
                                self.waterTemp.append(watertemprature.rounded(toPlaces: 2) )
                            }else{
                                let wtrtemp = watertemprature.roundedDecimalToFahrenheit(roundPlaces: 2)
                                self.waterTemp.append(Double(wtrtemp) )
                            }
                            let airTemperature = i["airTemperature"] as? Double ?? 0
                            if UNITS == "Metric"{
                                self.weather.append(airTemperature.rounded(toPlaces: 2))
                            }else{
                                let airtemp = airTemperature.roundedDecimalToFahrenheit(roundPlaces: 2)
                                self.weather.append(Double(airtemp) )
                            }
                            let ImgUrl = i["WeatherImage"] as? String
                            self.weatherImg.append(ImgUrl ?? "")
                            let date = i["date"] as! String
                            let myStringArr = date.components(separatedBy: "T")
                            let dat = myStringArr[0]
                            self.date.append(dat)
                            let dateFormatterGet = DateFormatter()
                            dateFormatterGet.dateFormat = "yyyy-MM-dd"
                            let todayformatter = DateFormatter()
                            todayformatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
                            let today = todayformatter.string(from: Date())
                            if today.prefix(13) == date.prefix(13){
                                self.todayIndexPath = index
                            }
                            let dateFormatterPrint = DateFormatter()
                            dateFormatterPrint.dateFormat = "dd"
                            let dateFormatterP = DateFormatter()
                            dateFormatterP.dateFormat = "E"
                            if let date = dateFormatterGet.date(from: dat) {
                                let strDate = dateFormatterPrint.string(from: date)
                                let strDay = dateFormatterP.string(from: date)
                                let string = "\(strDate) \(strDay)"
                                self.dateAndDayData.append(string)
                            }else{
                                print("There was an error decoding the string")
                                self.dateAndDayData.append("")
                            }
                            if date.contains("T"){
                                let myStringArr = date.components(separatedBy: "T")
                                let dat = myStringArr[1]
                                let index = dat.index(dat.startIndex, offsetBy: 5)
                                let time = dat.prefix(upTo: index)
                                self.timeData.append(String(time))
                            }else{
                                self.timeData.append("")
                            }
//                            // handle date format
//                            var myStringArr = date.components(separatedBy: "T")
//                            let dat = myStringArr[0]
//                            let dateFormatterGet = DateFormatter()
//                            dateFormatterGet.dateFormat = "yyyy-MM-dd"
//                            let dateFormatterPrint = DateFormatter()
//                            dateFormatterPrint.dateFormat = "dd"
//                            let dateFormatterP = DateFormatter()
//                            dateFormatterP.dateFormat = "E"
//                            if let date = dateFormatterGet.date(from: dat) {
//                                let strDate = dateFormatterPrint.string(from: date)
//                                let strDay = dateFormatterP.string(from: date)
//                                let string = "\(strDate) \(strDay)"
//                                self.dateData.append(string)
//                            }else{
//                                printAnyObject(object:"could't convert date")
//                            }
                        }
                        self.forecastCollectionView.reloadData()
                        if self.todayIndexPath <= self.timeData.count - 1{
                            let indexpath = NSIndexPath(item: self.todayIndexPath, section: 0)
                            self.forecastCollectionView.scrollToItem(at: indexpath as IndexPath, at: .centeredHorizontally, animated: true)
                        }
                        self.forecastCollectionView.dismissProgress()
                    }else{
                        self.forecastCollectionView.dismissProgress()
                    }
                }else{
                    self.forecastCollectionView.reloadData()
                    self.PresentAlert(message: "Could't not get historical data.", title: "SURFER Forecast")
                    self.forecastCollectionView.dismissProgress()
                }
            }
        }else{
            self.forecastCollectionView.dismissProgress()
            self.forecastCollectionView.reloadData()
        }
    }
    //MARK:-Handle Swipe
    func HandleSwipeGesture() {
        let swipeUp = UISwipeGestureRecognizer(target: self, action: #selector(respondToSwipeGesture(gesture:)))
        swipeUp.direction = UISwipeGestureRecognizer.Direction.right
        self.view.addGestureRecognizer(swipeUp)
        
        let swipeDown = UISwipeGestureRecognizer(target: self, action: #selector(respondToSwipeGesture(gesture:)))
        swipeDown.direction = UISwipeGestureRecognizer.Direction.left
        self.view.addGestureRecognizer(swipeDown)
    }
    @objc func respondToSwipeGesture(gesture: UIGestureRecognizer) {
        if let swipeGesture = gesture as? UISwipeGestureRecognizer {
            switch swipeGesture.direction {
            case UISwipeGestureRecognizer.Direction.right:
                index = index - 1
                if index >= 0{
                    setup_imageData(index: index)
                }else{
                    index = 0
                }
            case UISwipeGestureRecognizer.Direction.left:
                index = index + 1
                //                 if index <= images.count - 1{
                //                    setup_imageData(index: index)
                //                 }else{
                //                    index = images.count - 1
                //                }
                if index <= allIGData.count - 1{
                    setup_imageData(index: index)
                }else{
                    index = allIGData.count - 1
                }
            default:
                break
            }
        }
    }
    // MARK: - Actions
    
    @IBAction func rightArrowAction(_ sender: Any) {
        index = index + 1
        if index <= allIGData.count - 1{
            setup_imageData(index: index)
        }else{
            index = allIGData.count - 1
        }
    }
    @IBAction func leftArrowAction(_ sender: Any) {
        index = index - 1
        if index >= 0{
            setup_imageData(index: index)
        }else{
            index = 0
        }
    }
    @IBAction func BackBtnActioon(_ sender: Any) {
        needToRefresh = false
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func eyeBtnActioon(_ sender: Any) {
        if eyeImg.image == UIImage(named: "eye"){
            eyeImg.image = UIImage(named: "flip")
            TagView.isHidden = false
            rightArrowBtn.isHidden = true
            LeftArrowBtn.isHidden = true
        }else{
            eyeImg.image = UIImage(named: "eye")
            TagView.isHidden = true
            rightArrowBtn.isHidden = false
            LeftArrowBtn.isHidden = false
        }
    }
    @IBAction func alertBtnActioon(_ sender: Any) {
        locationIDforAlert = "\(Loc_ID)"
        selectedLocationForAlert = self.loc_name.text ?? ""
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "SetAlertVC") as! SetAlertVC
        //        vc.alertToEditValue = NSDictionary()
        vc.alertFromDetail = alertWithHistData
        vc.modalPresentationStyle = .fullScreen
        self.present(vc, animated: true, completion: nil)
    }
    @IBAction func likeBtnActioon(_ sender: Any) {
        if self.like_Img.image == UIImage(named: "like_grey"){
            self.call.callPostApi(apiFor: "makefavorite", parameters: ["user_id" : USER_ID,"location_id":self.Loc_ID,"image_id":Img_ID,"Isimage":1]) { (response) in
                if response.result.value != nil{
                    let value = response.result.value as! [String:Any]
                    let status = value["status"] as! String
                    if status == "success"{
                        self.like_Img.image = UIImage(named: "like")
                         self.GetUserFavourite()
                    }else{
                        print("location_id:",self.Loc_ID)
                        print("image_id:",self.Img_ID)
                    }
                }else{
                    self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
            }
        }else{
            self.call.callPostApi(apiFor: "UnFavorite", parameters: ["user_id" : USER_ID,"location_id":self.Loc_ID,"image_id":Img_ID,"Isimage":1]) { (response) in
                if response.result.value != nil{
                    let value = response.result.value as! [String:Any]
                    let status = value["status"] as! String
                    if status == "success"{
                        self.like_Img.image = UIImage(named: "like_grey")
                         self.GetUserFavourite()
                    }else{
                        //UnFavorite
                        self.PresentAlert(message: "Image is removed from your liked list now.", title: "SURFER Forecast")
                    }
                }else{
                    self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
            }
        }
    }
    @IBAction func shareBtnActioon(_ sender: Any) {
        let firstActivityItem: NSURL = NSURL(string: "https://images.alphacoders.com/179/179663.jpg")!
        let secondActivityItem : NSURL = NSURL(string: "https://www.google.com/")!
        // If you want to put an image
        let image : UIImage = UIImage(named: "icon")!
        
        let activityViewController : UIActivityViewController = UIActivityViewController(
            activityItems: [image,firstActivityItem,secondActivityItem], applicationActivities: nil)
        
        // This lines is for the popover you need to show in iPad
        activityViewController.popoverPresentationController?.sourceView = (sender as! UIButton)
        
        // This line remove the arrow of the popover to show in iPad
        activityViewController.popoverPresentationController?.permittedArrowDirections = UIPopoverArrowDirection.up
        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: 150, y: 150, width: 0, height: 0)
        
        // Anything you want to exclude
        activityViewController.excludedActivityTypes = [
            UIActivity.ActivityType.assignToContact,
            
        ]
        
        self.present(activityViewController, animated: true, completion: nil)
    }
    @IBAction func favBtnActioon(_ sender: Any) {
        
        if self.fav_Img.image == UIImage(named: "favourite_unselected"){
            
            self.call.callPostApi(apiFor: "makefavorite", parameters: ["user_id" : USER_ID,"location_id":self.Loc_ID,"image_id":Img_ID,"Isimage":0]) { (response) in
                if response.result.value != nil{
                    let value = response.result.value as! [String:Any]
                    let status = value["status"] as! String
                    if status == "success"{
                        self.fav_Img.image = UIImage(named: "favourite_selected")
                         self.GetUserFavourite()
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: NotificationsKeys._favouriteAdded.rawValue), object: nil)
                    }else{
                        //UnFavorite
                    }
                }else{
                    self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
            }
        }else{
            self.call.callPostApi(apiFor: "UnFavorite", parameters: ["user_id" : USER_ID,"location_id":self.Loc_ID,"image_id":Img_ID,"Isimage":0]) { (response) in
                if response.result.value != nil{
                    let value = response.result.value as! [String:Any]
                    let status = value["status"] as! String
                    if status == "success"{
                        self.fav_Img.image = UIImage(named: "favourite_unselected")
                        self.GetUserFavourite()
                        // self.PresentAlert(message: "Location is unfavourite now.", title: "SURFER Forecast")
                    }else{
                        
                        self.PresentAlert(message: "Image is removed from your liked list now.", title: "SURFER Forecast")
                    }
                }else{
                    self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
            }
        }
    }
}
extension DetailByIgPostVC:UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            return timeData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ForecastTileCVCell", for: indexPath) as! ForecastTileCVCell
            cell.timeLbl.text = timeData[indexPath.row]
            cell.DateAndDay.text = dateAndDayData[indexPath.row]
            
            // Primary swell
            let maxPrimarySwell = (surf.max() ?? 0.0)
            let primarySwellValue = surf[indexPath.row]
            let primarySwellHeightPercentage = (primarySwellValue / maxPrimarySwell) * 60
            if(!(primarySwellHeightPercentage.isNaN)) {
                cell.primarySwellHeightConstant.constant = CGFloat(primarySwellHeightPercentage)
            } else {
                cell.primarySwellHeightConstant.constant = CGFloat(0.0)
            }
            cell.primarySwellHeightVLbl.text = "\(surf[indexPath.row])"
            cell.primarySwellPeriodsLbl.text = "\(surfDura[indexPath.row])"
            let primarySwellAngle = (CGFloat(surfDir[indexPath.row] + 180) / CGFloat(180.0) * CGFloat.pi)
            cell.primarySwellDirectionImg.transform = CGAffineTransform(rotationAngle:primarySwellAngle )
            
            // Secondary swell
            let maxSecondarySwell = (swell.max() ?? 0.0)
            let secondarySwellValue = swell[indexPath.row]
            let secondarySwellheightPercentage = (secondarySwellValue / maxSecondarySwell) * 60
            if(!(secondarySwellheightPercentage.isNaN)) {
                cell.secondarySwellHeightConstant.constant = CGFloat(secondarySwellheightPercentage)
            }else{
                cell.secondarySwellHeightConstant.constant = CGFloat(0.0)
            }
            cell.secondarySwellHeightVLbl.text = "\(swell[indexPath.row])"
            cell.secondarySwellPeriodsLbl.text = "\(swellDura[indexPath.row])"
            let secondarySwellAngle = (CGFloat(swellDir[indexPath.row] + 180) / CGFloat(180.0) * CGFloat.pi)
            cell.secondarySwellDirectionImg.transform = CGAffineTransform(rotationAngle: secondarySwellAngle)
            
            // Wind
            let windSpeed = wind[indexPath.row]
            cell.windSpeedLbl.text = "\(windSpeed)"
            let winddir = windDir[indexPath.row]
            let windDirAngle = (CGFloat(winddir + 180) / CGFloat(180.0) * CGFloat.pi)
            cell.windDirectionImg.transform=CGAffineTransform(rotationAngle:windDirAngle)
        
        //wind wave
        let maxwindWaveHt = (windWaveHt.max() ?? 0.0)
        let windWaveHtValue = windWaveHt[indexPath.row]
        let windWaveHtPercentage = (windWaveHtValue / maxwindWaveHt) * 60
        if(!(windWaveHtPercentage.isNaN)) {
            cell.windWaveHeightConstant.constant = CGFloat(windWaveHtPercentage)
        }else {
            cell.windWaveHeightConstant.constant = CGFloat(0.0)
        }
        cell.windWaveHeightVLbl.text = "\(windWaveHt[indexPath.row])"
        cell.windWavePeriodsLbl.text = "\(windWavePer[indexPath.row])"
        let windWaveAngle = (CGFloat(windWaveDir[indexPath.row] + 180) / CGFloat(180.0) * CGFloat.pi)
        cell.windWaveDirectionImg.transform = CGAffineTransform(rotationAngle: windWaveAngle)
        // air pressure,humidity,visibility
        cell.airPressureLbl.text = "\(pressure[indexPath.row])"
        cell.humidityLbl.text = "\(humidity[indexPath.row])"
        cell.visibilityLbl.text = "\(visibility[indexPath.row])"
            // Tide
            let maxTide = (tide.max() ?? 0.0)
            let tideValue = tide[indexPath.row]
            let tideheightPercentage = (tideValue / maxTide) * 60
            if(!(tideheightPercentage.isNaN)) {
                cell.tideHeightConstant.constant = CGFloat(tideheightPercentage)
            } else {
                cell.tideHeightConstant.constant = CGFloat(0.0)
            }
            let tideHt = tide[indexPath.row]
            cell.tideHeightVLbl.text = "\(tideHt)"
            
            // Temprature
            cell.tempAirLbl.text = "\(weather[indexPath.row])"
            cell.tempWaterLbl.text = "\(waterTemp[indexPath.row])"
            
            // Weather
            cell.weatherImg.sd_setImage(with: URL(string:weatherImg[indexPath.row]), placeholderImage: UIImage(named: "weather"), options: .continueInBackground, completed: nil)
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
//            }else{
//                if selectedIndexapth == indexPath.row {
//                    cell.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
//                    let borderLayer  = dashedBorderLayerWithColor(color: UIColor.black.cgColor, view: cell)
//                    cell.layer.addSublayer(borderLayer)
//                } else {
//                    cell.backgroundColor = .white
//                    for layer in cell.layer.sublayers! {
//                        if layer.name == "borderLayer" {
//                            layer.removeFromSuperlayer()
//                        }
//                    }
//                }
//            }
            
            return cell
        
        
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
            return CGSize(width: 35, height: 1107)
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
        return 0
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if (collectionView == forecastCollectionView) {
            // Primary swell
            let surfHt = surf[indexPath.row]
            alertWithHistData.setValue(surfHt, forKey: "waveheight_max")
            alertWithHistData.setValue(true, forKey: "is_waveheight")
            let surfdir = surfDir[indexPath.row]
            alertWithHistData.setValue(surfdir, forKey: "wavedirection_max")
            alertWithHistData.setValue(true, forKey: "is_wavedirection")
            let surfdur = surfDura[indexPath.row]
            alertWithHistData.setValue(surfdur, forKey: "waveperiod_max")
            alertWithHistData.setValue(true, forKey: "is_waveperiod")
            // Secondary swell
            let swellHt = swell[indexPath.row]
            alertWithHistData.setValue(swellHt, forKey: "swellheightmax")
            alertWithHistData.setValue(true, forKey: "is_secondaryswell_height")
            let swelldir = swellDir[indexPath.row]
            alertWithHistData.setValue(swelldir, forKey: "Swell_directionmax")
            alertWithHistData.setValue(true, forKey: "is_secondaryswell_direction")
            let swelldur = swellDura[indexPath.row]
            alertWithHistData.setValue(swelldur, forKey: "swellperiodmax")
            alertWithHistData.setValue(true, forKey: "is_secondaryswell_period")
            // Wind
            let windSpeed = wind[indexPath.row]
            alertWithHistData.setValue(windSpeed, forKey: "windspeed_max")
            alertWithHistData.setValue(true, forKey: "is_windspeed")
            let winddir = windDir[indexPath.row]
            alertWithHistData.setValue(winddir, forKey: "winddirection_max")
            alertWithHistData.setValue(true, forKey: "is_winddirection")
            // Tide
            let tideHt = tide[indexPath.row]
            alertWithHistData.setValue(tideHt, forKey: "tideheight_max")
            alertWithHistData.setValue(true, forKey: "is_tide_height")
            // Temprature
            alertWithHistData.setValue((weather[indexPath.row]).rounded(toPlaces: 1), forKey: "airtemp_max")
            alertWithHistData.setValue(true, forKey: "is_air_temp")
            alertWithHistData.setValue((waterTemp[indexPath.row]).rounded(toPlaces: 1), forKey: "watertemp_max")
            alertWithHistData.setValue(true, forKey: "is_water_temp")
            // Set background color of cell
            let cell = forecastCollectionView.cellForItem(at: indexPath) as! ForecastTileCVCell
            cell.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
            selectedIndexapth = indexPath.row
            todayIndexPath=indexPath.row
            forecastCollectionView.reloadData()
        }
    }
}
//extension DetailByIgPostVC:AAChartViewDelegate{
//    //MARK: CLICK EVENT ON CHART
//    public func aaChartView(_ aaChartView: AAChartView, moveOverEventMessage: AAMoveOverEventMessageModel) {
//        let indexpath = aaChartView.tag
//        let index = moveOverEventMessage.index!
//        let IndexPath = NSIndexPath(row: indexpath, section: 0)
//        let cell = forecastCollectionView.cellForRow(at: IndexPath as IndexPath) as! DetailByLocationTVCell
//        // aaChartView(AAChartView, moveOverEventMessage: AAMoveOverEventMessageModel)
//        if indexpath == 1{
//            aaChartModel2.tooltipEnabled(true)
//            let surfHt = surf[index]
//            alertWithHistData.setValue(surfHt, forKey: "waveheight_max")
//            alertWithHistData.setValue(true, forKey: "is_waveheight")
//            let surfdir = surfDir[index]
//            alertWithHistData.setValue(surfdir, forKey: "wavedirection_max")
//            alertWithHistData.setValue(true, forKey: "is_wavedirection")
//            let dirStr = Get_Direction(Direction_in_Degree: surfdir)
//            let surfdur = surfDura[index]
//            alertWithHistData.setValue(surfdur, forKey: "waveperiod_max")
//            alertWithHistData.setValue(true, forKey: "is_waveperiod")
//            if UNITS == "Metric"{
//                cell.rangeLbl.text = "\(surfHt)Mt at \(surfdur)s \(dirStr) \(surfdir)°"
//            }else{
//                cell.rangeLbl.text = "\(surfHt)ft at \(surfdur)s \(dirStr) \(surfdir)°"
//            }
//        }else if indexpath == 2{
//
//            let swellHt = swell[index]
//            alertWithHistData.setValue(swellHt, forKey: "swellheightmax")
//            alertWithHistData.setValue(true, forKey: "is_secondaryswell_height")
//            let swelldir = swellDir[index]
//            alertWithHistData.setValue(swelldir, forKey: "Swell_directionmax")
//            alertWithHistData.setValue(true, forKey: "is_secondaryswell_direction")
//            let dirStr = Get_Direction(Direction_in_Degree: swelldir)
//            let swelldur = swellDura[index]
//            alertWithHistData.setValue(swelldur, forKey: "swellperiodmax")
//            alertWithHistData.setValue(true, forKey: "is_secondaryswell_period")
//            if UNITS == "Metric"{
//                cell.rangeLbl.text = "\(swellHt)Mt at \(swelldur)s \(dirStr) \(swelldir)°"
//            }else{
//                cell.rangeLbl.text = "\(swellHt)ft at \(swelldur)s \(dirStr) \(swelldir)°"
//            }
//        }else if indexpath == 3{
//            let windSpeed = wind[index]
//            alertWithHistData.setValue(windSpeed, forKey: "windspeed_max")
//            alertWithHistData.setValue(true, forKey: "is_windspeed")
//            let winddir = windDir[index]
//            alertWithHistData.setValue(winddir, forKey: "winddirection_max")
//            alertWithHistData.setValue(true, forKey: "is_winddirection")
//            let dirStr = Get_Direction(Direction_in_Degree: winddir)
//            if UNITS == "Metric"{
//                cell.rangeLbl.text = "\(windSpeed)mps \(dirStr) \(winddir)°"
//            }else{
//                cell.rangeLbl.text = "\(windSpeed)mi/h \(dirStr) \(winddir)°"
//            }
//        }else if indexpath == 4{
//            let tideHt = tide[index]
//            alertWithHistData.setValue(tideHt, forKey: "tideheight_max")
//            alertWithHistData.setValue(true, forKey: "is_tide_height")
//            if UNITS == "Metric"{
//                cell.rangeLbl.text = "\(tideHt)Mt"
//            }else{
//                cell.rangeLbl.text = "\(tideHt)ft"
//            }
//        }
//    }
//}
//extension DetailByIgPostVC:UITableViewDelegate{
//    //MARK: TABLEVIEW DELEGATE
//    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        if indexPath.row == 0{
//            return 0
//        }else{
//            return 220
//        }
//    }
//}
//extension DetailByIgPostVC:UITableViewDataSource{
//    //MARK: TABLEVIEW DATASOURCE
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        return 7
//    }
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        if indexPath.row == 0 || indexPath.row == 1 || indexPath.row == 2 || indexPath.row == 3 || indexPath.row == 4 {
//            let cell = tableView.dequeueReusableCell(withIdentifier: "DetailByLocationTVCell", for: indexPath) as! DetailByLocationTVCell
//            cell.dropShadowSurfable()
//            if indexPath.row == 0{
//                cell.graphForLbl .text = ""
//                return cell
//            }else if indexPath.row == 1{
//                cell.graphForLbl.isHidden = false
//                cell.rangeLbl.isHidden = false
//                if UNITS == "Metric"{
//                    cell.graphForLbl .text = "Surf (Mt)"
//                }else{
//                    cell.graphForLbl .text = "Surf (ft)"
//                }
//                //let aaChartView = AAChartView()
//                aaChartView1.frame = CGRect(x: 0, y:35, width: cell.frame.width , height: cell.frame.height - 35)
//                aaChartView1.delegate = self as AAChartViewDelegate
//                aaChartView1.tag = indexPath.row
//                //                var  aaChartModel = AAChartModel()
//                aaChartModel1 = aaChartModel1.touchEventEnabled(true)
//                aaChartModel1.chartType(.line)
//                    .title("")
//                    .colorsTheme(["#FF6363"])//,"#C8E5F5","#D163FF","#E6EB59"])
//                    .axisColor("#374785")
//                    .legendEnabled(false)
//                    .categories(self.dateData)
//                    .dataLabelEnabled(false)
//                    .inverted(false)
//                    .series([AASeriesElement()
//                        .name("Surf height")
//                        .allowPointSelect(false)
//                        .data(self.surf)
//                        .toDic()!,
//                        ])
//                aaChartView1.aa_drawChartWithChartModel(aaChartModel1)
//                cell.addSubview(aaChartView1)
//                return cell
//            }else if indexPath.row == 2{
//                cell.graphForLbl.isHidden = false
//                cell.rangeLbl.isHidden = false
//                if UNITS == "Metric"{
//                    cell.graphForLbl .text = "Swell (Mt)"
//                }else{
//                    cell.graphForLbl .text = "Swell (ft)"
//                }
//                // let  ChartView = AAChartView()
//                aaChartView2.frame = CGRect(x: 0, y:35, width: cell.frame.width , height: cell.frame.height - 35 )
//                aaChartView2.delegate = self as AAChartViewDelegate
//                aaChartView2.tag = indexPath.row
//                // var  aaChartModel = AAChartModel()
//                aaChartModel2 = aaChartModel2.touchEventEnabled(true)
//                aaChartModel2.chartType(.line)
//                    .title("")
//                    .colorsTheme(["#FF6363"])
//                    .axisColor("#374785")
//                    .legendEnabled(false)
//                    .categories(self.dateData)
//                    .dataLabelEnabled(false)
//                    .touchEventEnabled(true)
//                    .inverted(false)
//                    .series([AASeriesElement()
//                        .name("Swell height")
//                        .allowPointSelect(false)
//                        .data(self.swell)
//                        .toDic()!,])
//                aaChartView2.aa_drawChartWithChartModel(aaChartModel2)
//                cell.addSubview(aaChartView2)
//                return cell
//            }else if indexPath.row == 3{
//                cell.graphForLbl.isHidden = false
//                cell.rangeLbl.isHidden = false
//                if UNITS == "Metric"{
//                    cell.graphForLbl .text = "Wind (mt/s)"
//                }else{
//                    cell.graphForLbl .text = "Wind (mi/h)"
//                }
//                let  ChartView = AAChartView()
//                ChartView.frame = CGRect(x: 0, y:35, width: cell.frame.width , height: cell.frame.height - 35)
//                ChartView.delegate = self as AAChartViewDelegate
//                ChartView.tag = indexPath.row
//                var  aaChartModel = AAChartModel()
//                aaChartModel = aaChartModel.touchEventEnabled(true)
//                aaChartModel.chartType(.line)
//                    .title("")
//                    .colorsTheme(["#FF6363"])
//                    .axisColor("#374785")
//                    .legendEnabled(false)
//                    .categories(self.dateData)
//                    .dataLabelEnabled(false)
//                    .touchEventEnabled(true)
//                    .inverted(false)
//                    .series([ AASeriesElement()
//                        .name("Wind speed")
//                        .allowPointSelect(false)
//                        .data(self.wind)
//                        .toDic()!,])
//                ChartView.aa_drawChartWithChartModel(aaChartModel)
//                cell.addSubview(ChartView)
//                return cell
//            }else{
//                cell.graphForLbl.isHidden = false
//                cell.rangeLbl.isHidden = false
//                if UNITS == "Metric"{
//                    cell.graphForLbl .text = "Tide (Mt)"
//                }else{
//                    cell.graphForLbl .text = "Tide (ft)"
//                }
//                let  ChartView = AAChartView()
//                ChartView.frame = CGRect(x: 0, y:35, width: cell.frame.width , height: cell.frame.height - 35 )
//                ChartView.delegate = self as AAChartViewDelegate
//                ChartView.tag = indexPath.row
//                var  aaChartModel = AAChartModel()
//                aaChartModel = aaChartModel.touchEventEnabled(true)
//                aaChartModel.chartType(.line)
//                    .title("")
//                    .colorsTheme(["#FF6363"])
//                    .axisColor("#374785")
//                    .legendEnabled(false)
//                    .categories(self.dateData)
//                    .dataLabelEnabled(false)
//                    .touchEventEnabled(true)
//                    .inverted(false)
//                    .series([
//                        AASeriesElement()
//                            .name("Tide height")
//                            .allowPointSelect(false)
//                            .data(self.tide)
//                            .toDic()!,])
//                ChartView.aa_drawChartWithChartModel(aaChartModel)
//                cell.addSubview(ChartView)
//                return cell
//            }
//        }else{
//            let cell = tableView.dequeueReusableCell(withIdentifier: "DetailByLocWeatherTVCell", for: indexPath) as! DetailByLocWeatherTVCell
//            if indexPath.row == 5{
//                cell.dateData = dateData
//                cell.weather = weather
//                cell.weatherImg = weatherImg
//                if UNITS == "Metric"{
//                    cell.CellHeadingLbl.text = "Weather (°C)"
//                }else{
//                    cell.CellHeadingLbl.text = "Weather (°F)"
//                }
//                cell.TvIndexPath = indexPath.row
//                cell.weatherCollectionView.reloadData()
//                return cell
//            }else{
//                cell.dateData = dateData
//                cell.waterTemp = waterTemp
//                cell.TvIndexPath = indexPath.row
//                if UNITS == "Metric"{
//                    cell.CellHeadingLbl.text = "Water Temp (°C)"
//                }else{
//                    cell.CellHeadingLbl.text = "Water Temp (°F)"
//                }
//                cell.weatherCollectionView.reloadData()
//                return cell
//            }
//        }
//    }
//}
