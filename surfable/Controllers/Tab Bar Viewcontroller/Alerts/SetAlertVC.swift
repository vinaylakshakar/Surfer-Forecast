//
//  SetAlertVC.swift
//  surfable
//
//  Created by Silstone Group on 05/04/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import SwiftRangeSlider
import HGCircularSlider
import Alamofire
import PMAlertController

var selectedLocationForAlert = ""
var locationIDforAlert = ""
var alertID = ""
class SetAlertVC: UIViewController,UIAdaptivePresentationControllerDelegate {
    
    var alertFromDetail = NSDictionary()
    var alertToEditValue = NSDictionary()
    var call = HttpClientApi()
    var iswindspeed = false
    var windSpeedMin = "0"
    var windSpeedMax = "0"
    var iswinddirection = false
    var winddirectionMin = "0"
    var winddirectionMax = "0"
    var isprimaryswellheight = false
    var primaryswellheightMin = "0"
    var primaryswellheightMax = "0"
    var isprimaryswellperiod = false
    var primaryswellperiodMin = "0"
    var primaryswellperiodMax = "0"
    var isprimaryswelldirection = false
    var primaryswelldirectionMin = "0"
    var primaryswelldirectionMax = "0"
    var issecondaryswellheight = false
    var secondaryswellheightMin = "0"
    var secondaryswellheightMax = "0"
    var issecondaryswelldirection = false
    var secondaryswelldirectionMin = "0"
    var secondaryswelldirectionMax = "0"
    var issecondaryswellperiod = false
    var secondaryswellperiodMin = "0"
    var secondaryswellperiodMax = "0"
    var istideheight = false
    var tideheightMin = "-5"
    var tideheightMax = "-5"
    var isairtemp = false
    var airtempMin = "0"
    var airtempMax = "0"
    var issetalertrange = false
    var setalertrangeMin = "1"
    var setalertrangeMax = "1"
    var isalertmatch = false
    var alertmatchMin = "1"
    var alertmatchMax = "1"
    var iswatertemp = false
    var watertemptMin = "0"
    var watertempMax = "0"
    var selectedWeather = ""
    
    @IBOutlet weak var table_view:UITableView!
    @IBOutlet weak var selectWeatherBtn: RoundedButtonWithShadow!
    @IBOutlet weak var TVview: UIView!
    @IBOutlet weak var TVviewHt: NSLayoutConstraint!
    @IBOutlet weak var setLocationBtn: UIButton!
    @IBOutlet weak var windSpeedCheckBox: UIButton!
    @IBOutlet weak var windDirectionCheckBox: UIButton!
    @IBOutlet weak var primarySwellHeightCheckBox: UIButton!
    @IBOutlet weak var primarySwellPeriodCheckBox: UIButton!
    @IBOutlet weak var primarySwellDirectionCheckBox: UIButton!
    @IBOutlet weak var secondarySwellHeightCheckBox: UIButton!
    @IBOutlet weak var secondarySwellPeriodCheckBox: UIButton!
    @IBOutlet weak var secondarySwellDirectionCheckBox: UIButton!
    // Commented code is for TideHeight and waterTemperature
    // feature may be added in future.
   // @IBOutlet weak var TideHeightCheckBox: UIButton!
    @IBOutlet weak var selectWeatherCheckBox: UIButton!
    @IBOutlet weak var airTemperatureCheckBox: UIButton!
   // @IBOutlet weak var waterTemperatureCheckBox: UIButton!
    @IBOutlet weak var alertRangeCheckBox: UIButton!
    @IBOutlet weak var alertMatchCheckBox: UIButton!
    @IBOutlet weak var windDirectionLbl: UILabel!
    @IBOutlet weak var primarySwellDirectionLbl: UILabel!
    @IBOutlet weak var secondarySwellDirectionLbl: UILabel!
    @IBOutlet weak var windDirectionCircularSlider: RangeCircularSlider!
    @IBOutlet weak var PrimarySwellDirectionCircularSlider: RangeCircularSlider!
    @IBOutlet weak var SecondarySwellDirectionCircularSlider: RangeCircularSlider!
    @IBOutlet weak var windSpeedSlider: RangeSlider!
    @IBOutlet weak var PrimSwlHTSlider: RangeSlider!
    @IBOutlet weak var PrimSwlPerSlider: RangeSlider!
    @IBOutlet weak var SecSwlHTSlider: RangeSlider!
    @IBOutlet weak var SecSwlPerSlider: RangeSlider!
   // @IBOutlet weak var TideHtSlider: RangeSlider!
    @IBOutlet weak var AirTempSlider: RangeSlider!
   // @IBOutlet weak var waterTempSlider: RangeSlider!
    @IBOutlet weak var SetAlertRangeSlider: RangeSlider!
    @IBOutlet weak var AlertmatchSlider: RangeSlider!
    var weatherTypes = ["Select Weather","Clear", "Mostly Clear", "Partly Cloudy", "Mostly Cloudy", "Considerable Cloudiness", "Overcast" ,  "Light rain" ,  "Moderate rain" , "Heavy rain" , "Violent rain"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        sliderissueinIOS13()
        setupProgressHud(view: view)
        table_view.contentInset = UIEdgeInsets(top: 0, left: 0, bottom:100, right: 0)
        TVview.dropShadowSurfable()
        windDirectionCircularSlider.startThumbImage = UIImage(named: "Group 422")
        windDirectionCircularSlider.endThumbImage = UIImage(named: "Group 422")
        PrimarySwellDirectionCircularSlider.startThumbImage = UIImage(named: "Group 422")
        PrimarySwellDirectionCircularSlider.endThumbImage = UIImage(named: "Group 422")
        SecondarySwellDirectionCircularSlider.startThumbImage = UIImage(named: "Group 422")
        SecondarySwellDirectionCircularSlider.endThumbImage = UIImage(named: "Group 422")
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        
        TVviewHt.constant = 0
        if alertToEditValue.count != 0{
            self.editExistingAlert()
        }else{
            self.editDetailAlert()
        }
        if selectedLocationForAlert != "" {
            setLocationBtn.setTitle("\(selectedLocationForAlert)", for: .normal)
        }else{
            setLocationBtn.setTitle("Set Location", for: .normal)
        }
    }
    override func viewDidAppear(_ animated: Bool) {
        
    }
 
    override func viewDidLayoutSubviews() {
        windSpeedSlider.updateTrackLayerFrameAndKnobPositions()
        PrimSwlHTSlider.updateTrackLayerFrameAndKnobPositions()
        PrimSwlPerSlider.updateTrackLayerFrameAndKnobPositions()
        SecSwlHTSlider.updateTrackLayerFrameAndKnobPositions()
        SecSwlPerSlider.updateTrackLayerFrameAndKnobPositions()
      //  TideHtSlider.updateTrackLayerFrameAndKnobPositions()
        AirTempSlider.updateTrackLayerFrameAndKnobPositions()
      //  waterTempSlider.updateTrackLayerFrameAndKnobPositions()
        SetAlertRangeSlider.updateTrackLayerFrameAndKnobPositions()
        AlertmatchSlider.updateTrackLayerFrameAndKnobPositions()
    }
    //MARK:
    func updatingCircularKnobPostion() {
         windSpeedSlider.updateTrackLayerFrameAndKnobPositions()
               PrimSwlHTSlider.updateTrackLayerFrameAndKnobPositions()
               PrimSwlPerSlider.updateTrackLayerFrameAndKnobPositions()
               SecSwlHTSlider.updateTrackLayerFrameAndKnobPositions()
               SecSwlPerSlider.updateTrackLayerFrameAndKnobPositions()
           //    TideHtSlider.updateTrackLayerFrameAndKnobPositions()
               AirTempSlider.updateTrackLayerFrameAndKnobPositions()
            //   waterTempSlider.updateTrackLayerFrameAndKnobPositions()
               SetAlertRangeSlider.updateTrackLayerFrameAndKnobPositions()
               AlertmatchSlider.updateTrackLayerFrameAndKnobPositions()
    }
    //MARK:slider issue in IOS 13
    func sliderissueinIOS13() {
        if #available(iOS 13.0, *) {
              let panGesture = UIPanGestureRecognizer()
                  panGesture.cancelsTouchesInView = false
                  windDirectionCircularSlider.addGestureRecognizer(panGesture)
                  let panGesture1 = UIPanGestureRecognizer()
                  panGesture1.cancelsTouchesInView = false
                  PrimarySwellDirectionCircularSlider.addGestureRecognizer(panGesture1)
                  let panGesture2 = UIPanGestureRecognizer()
                  panGesture2.cancelsTouchesInView = false
                  SecondarySwellDirectionCircularSlider.addGestureRecognizer(panGesture2)
                  let panGesture3 = UIPanGestureRecognizer()
                  panGesture3.cancelsTouchesInView = false
                  windSpeedSlider.addGestureRecognizer(panGesture3)
                  let panGesture4 = UIPanGestureRecognizer()
                  panGesture4.cancelsTouchesInView = false
                  PrimSwlHTSlider.addGestureRecognizer(panGesture4)
                  let panGesture5 = UIPanGestureRecognizer()
                  panGesture5.cancelsTouchesInView = false
                  PrimSwlPerSlider.addGestureRecognizer(panGesture5)
                  let panGesture6 = UIPanGestureRecognizer()
                  panGesture6.cancelsTouchesInView = false
                  SecSwlHTSlider.addGestureRecognizer(panGesture6)
                  let panGesture7 = UIPanGestureRecognizer()
                  panGesture7.cancelsTouchesInView = false
                  SecSwlPerSlider.addGestureRecognizer(panGesture7)
                  let panGesture8 = UIPanGestureRecognizer()
                  panGesture8.cancelsTouchesInView = false
              //    TideHtSlider.addGestureRecognizer(panGesture8)
                  let panGesture9 = UIPanGestureRecognizer()
                  panGesture9.cancelsTouchesInView = false
                  AirTempSlider.addGestureRecognizer(panGesture9)
                  let panGesture10 = UIPanGestureRecognizer()
                  panGesture10.cancelsTouchesInView = false
                //  waterTempSlider.addGestureRecognizer(panGesture10)
                  let panGesture11 = UIPanGestureRecognizer()
                  panGesture11.cancelsTouchesInView = false
                  SetAlertRangeSlider.addGestureRecognizer(panGesture11)
                  let panGesture12 = UIPanGestureRecognizer()
                  panGesture12.cancelsTouchesInView = false
                  AlertmatchSlider.addGestureRecognizer(panGesture12)
        }
      
    }
    func clearValues() {
          selectedWeather = "Select Weather"
              selectWeatherCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
               
                selectWeatherBtn.setTitle(selectedWeather, for: .normal)
                iswindspeed = false
                iswinddirection = false
                isprimaryswellheight =  false
                isprimaryswellperiod =  false
                isprimaryswelldirection =  false
                issecondaryswellheight = false
                issecondaryswellperiod =  false
                issecondaryswelldirection =  false
                istideheight =  false
                isairtemp =  false
                iswatertemp =  false
                issetalertrange =  false
                isalertmatch =  false
                windSpeedCheckBox.isAlertActiveFor(value:iswindspeed)
                windDirectionCheckBox.isAlertActiveFor(value:iswinddirection)
                primarySwellHeightCheckBox.isAlertActiveFor(value: isprimaryswellheight)
                primarySwellPeriodCheckBox.isAlertActiveFor(value: isprimaryswellperiod)
                primarySwellDirectionCheckBox.isAlertActiveFor(value: isprimaryswelldirection)
                secondarySwellHeightCheckBox.isAlertActiveFor(value: issecondaryswellheight)
                secondarySwellPeriodCheckBox.isAlertActiveFor(value: issecondaryswellperiod)
                secondarySwellDirectionCheckBox.isAlertActiveFor(value: issecondaryswelldirection)
                airTemperatureCheckBox.isAlertActiveFor(value:isairtemp)
                alertRangeCheckBox.isAlertActiveFor(value:issetalertrange)
                alertMatchCheckBox.isAlertActiveFor(value:isalertmatch)
                let windspeedmini =  windSpeedSlider.lowerValue
                let windspeedmax =  windSpeedSlider.lowerValue
                let waveheightmini =  PrimSwlHTSlider.lowerValue
                let waveheightmax =  PrimSwlHTSlider.lowerValue
                let swellheightmini =  SecSwlHTSlider.lowerValue
                let swellheightmax = SecSwlHTSlider.lowerValue
                let airtemp_mini =  AirTempSlider.lowerValue
                let airtemp_max =  AirTempSlider.lowerValue
                windSpeedSlider.lowerValue = UNITS == "US" ? windspeedmini : windspeedmini
                windSpeedSlider.upperValue = UNITS == "US" ? windspeedmax : windspeedmax
                PrimSwlHTSlider.lowerValue = UNITS == "US" ? waveheightmini : waveheightmini
                PrimSwlHTSlider.upperValue = UNITS == "US" ? waveheightmax : waveheightmax
                PrimSwlPerSlider.lowerValue =  0
                PrimSwlPerSlider.upperValue =  0
                SecSwlHTSlider.lowerValue = UNITS == "US" ? swellheightmini : swellheightmini
                SecSwlHTSlider.upperValue = UNITS == "US" ? swellheightmax : swellheightmax
                SecSwlPerSlider.lowerValue = 0
                SecSwlPerSlider.upperValue = 0
                AirTempSlider.lowerValue = UNITS == "US" ? airtemp_mini : (airtemp_mini.roundedDecimalToFahrenheit(roundPlaces:1))
                AirTempSlider.upperValue = UNITS == "US" ? airtemp_max : (airtemp_max.roundedDecimalToFahrenheit(roundPlaces:1))
                SetAlertRangeSlider.lowerValue =  1
                SetAlertRangeSlider.upperValue =  1
                AlertmatchSlider.lowerValue =  1
                AlertmatchSlider.upperValue =  1
                let winDirMax = CGFloat(1)
                let windDirMin = CGFloat(0)
                let priswlhtmax = CGFloat(1)
                let priswlhtmin = CGFloat(0)
                let secswlMax = CGFloat(1)
                let secswlMin = CGFloat(0)
                windDirectionCircularSlider.startPointValue = winDirMax
                windDirectionCircularSlider.endPointValue = windDirMin
                windDirectionLbl.text = "Wind Direction (\(Int(windDirMin))° - \(Int(winDirMax))°)"
                primarySwellDirectionLbl.text = "Primary Swell Direction (\(Int(priswlhtmin))° - \(Int(priswlhtmax))°)"
                secondarySwellDirectionLbl.text = "Secondary Swell Direction (\(Int(secswlMin))° - \(Int(secswlMax))°)"
                SecondarySwellDirectionCircularSlider.startPointValue = secswlMax
                SecondarySwellDirectionCircularSlider.endPointValue = secswlMin
                PrimarySwellDirectionCircularSlider.startPointValue = priswlhtmax
                PrimarySwellDirectionCircularSlider.endPointValue = priswlhtmin
                primaryswelldirectionMin = String(Int(round(priswlhtmin)))
                primaryswelldirectionMax = String(Int(round(priswlhtmax)))
                secondaryswelldirectionMin = String(Int(round(secswlMin)))
                secondaryswelldirectionMax = String(Int(round(secswlMax)))
                winddirectionMin = String(Int(round(windDirMin)))
                winddirectionMax = String(Int(round(winDirMax)))
    }
    //MARK: EDIT EXISTING ALERT
    func editDetailAlert() {
        selectedWeather = alertFromDetail["Weather"] as? String ?? "Select Weather"
        
//        if selectedWeather == ""{
//            selectedWeather = "Select Weather"
//        }
        if selectedWeather == "" || selectedWeather == "Select Weather"{
            selectedWeather = "Select Weather"
            selectWeatherCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
        }else{
            selectWeatherCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
        }
        selectWeatherBtn.setTitle(selectedWeather, for: .normal)
        iswindspeed = alertFromDetail["is_windspeed"] as? Bool ?? false
        iswinddirection = alertFromDetail["is_winddirection"] as? Bool ?? false
        isprimaryswellheight = alertFromDetail["is_waveheight"] as? Bool ?? false
        isprimaryswellperiod = alertFromDetail["is_waveperiod"] as? Bool ?? false
        isprimaryswelldirection = alertFromDetail["is_wavedirection"] as? Bool ?? false
        issecondaryswellheight = alertFromDetail["is_secondaryswell_height"] as? Bool ?? false
        issecondaryswellperiod = alertFromDetail["is_secondaryswell_period"] as? Bool ?? false
        issecondaryswelldirection = alertFromDetail["is_secondaryswell_direction"] as? Bool ?? false
        istideheight = alertFromDetail["is_tide_height"] as? Bool ?? false
        isairtemp = alertFromDetail["is_air_temp"] as? Bool ?? false
        iswatertemp = alertFromDetail["is_water_temp"] as? Bool ?? false
        issetalertrange = alertFromDetail["is_setalert_range"] as? Bool ?? false
        isalertmatch = alertFromDetail["is_alert_match"] as? Bool ?? false
        windSpeedCheckBox.isAlertActiveFor(value:iswindspeed)
        windDirectionCheckBox.isAlertActiveFor(value:iswinddirection)
        primarySwellHeightCheckBox.isAlertActiveFor(value: isprimaryswellheight)
        primarySwellPeriodCheckBox.isAlertActiveFor(value: isprimaryswellperiod)
        primarySwellDirectionCheckBox.isAlertActiveFor(value: isprimaryswelldirection)
        secondarySwellHeightCheckBox.isAlertActiveFor(value: issecondaryswellheight)
        secondarySwellPeriodCheckBox.isAlertActiveFor(value: issecondaryswellperiod)
        secondarySwellDirectionCheckBox.isAlertActiveFor(value: issecondaryswelldirection)
       // TideHeightCheckBox.isAlertActiveFor(value:istideheight)
        airTemperatureCheckBox.isAlertActiveFor(value:isairtemp)
       // waterTemperatureCheckBox.isAlertActiveFor(value:iswatertemp)
        alertRangeCheckBox.isAlertActiveFor(value:issetalertrange)
        alertMatchCheckBox.isAlertActiveFor(value:isalertmatch)
        let windspeedmini = alertFromDetail["windspeed_mini"] as? Double ?? windSpeedSlider.lowerValue
        let windspeedmax = alertFromDetail["windspeed_max"] as? Double ?? windSpeedSlider.upperValue
        let waveheightmini = alertFromDetail["waveheight_mini"] as? Double ?? PrimSwlHTSlider.lowerValue
        let waveheightmax = alertFromDetail["waveheight_max"] as? Double ?? PrimSwlHTSlider.upperValue
        let swellheightmini = alertFromDetail["swellheightmin"] as? Double ?? SecSwlHTSlider.lowerValue
        let swellheightmax = alertFromDetail["swellheightmax"] as? Double ?? SecSwlHTSlider.upperValue
      //  let tideheight_Mini = alertFromDetail["tideheight_Mini"] as? Double ?? TideHtSlider.lowerValue
       // let tideheight_max = alertFromDetail["tideheight_max"] as? Double ?? TideHtSlider.upperValue
        let airtemp_mini = alertFromDetail["airtemp_mini"] as? Double ?? AirTempSlider.lowerValue
        let airtemp_max = alertFromDetail["airtemp_max"] as? Double ?? AirTempSlider.upperValue
      //  let watertemp_mini = alertFromDetail["watertemp_mini"] as? Double ?? waterTempSlider.lowerValue
       // let watertemp_max = alertFromDetail["watertemp_max"] as? Double ?? waterTempSlider.upperValue
        windSpeedSlider.lowerValue = UNITS == "US" ? windspeedmini : windspeedmini * 2.237
        windSpeedSlider.upperValue = UNITS == "US" ? windspeedmax : windspeedmax * 2.237
        PrimSwlHTSlider.lowerValue = UNITS == "US" ? waveheightmini : waveheightmini * 3.281
        PrimSwlHTSlider.upperValue = UNITS == "US" ? waveheightmax : waveheightmax * 3.281
        PrimSwlPerSlider.lowerValue = alertFromDetail["waveperiod_mini"] as? Double ?? 0
        PrimSwlPerSlider.upperValue = alertFromDetail["waveperiod_max"] as? Double ?? 0
        SecSwlHTSlider.lowerValue = UNITS == "US" ? swellheightmini : swellheightmini * 3.281
        SecSwlHTSlider.upperValue = UNITS == "US" ? swellheightmax : swellheightmax * 3.281
        SecSwlPerSlider.lowerValue = alertFromDetail["swellperiodmin"] as? Double ?? 0
        SecSwlPerSlider.upperValue = alertFromDetail["swellperiodmax"] as? Double ?? 0
//        if tideheight_Mini < 0{
//            TideHtSlider.lowerValue = -5
//        }else{
//            TideHtSlider.lowerValue = UNITS == "US" ? tideheight_Mini : tideheight_Mini * 3.281
//        }
//        if tideheight_max < 0{
//            TideHtSlider.upperValue = tideheight_max
//        }else{
//            TideHtSlider.upperValue = UNITS == "US" ? tideheight_max : tideheight_max * 3.281
//        }
        AirTempSlider.lowerValue = UNITS == "US" ? airtemp_mini : (airtemp_mini.roundedDecimalToFahrenheit(roundPlaces:1))
        AirTempSlider.upperValue = UNITS == "US" ? airtemp_max : (airtemp_max.roundedDecimalToFahrenheit(roundPlaces:1))
//        waterTempSlider.lowerValue = UNITS == "US" ? watertemp_mini : (watertemp_mini * 1.8) + 32
//        waterTempSlider.upperValue = UNITS == "US" ? watertemp_max : (watertemp_max * 1.8) + 32
        SetAlertRangeSlider.lowerValue = alertFromDetail["setalertrangemin"] as? Double ?? 1
        SetAlertRangeSlider.upperValue = alertFromDetail["setalertrangemax"] as? Double ?? 1
        AlertmatchSlider.lowerValue = alertFromDetail["alert_match_mini"] as? Double ?? 1
        AlertmatchSlider.upperValue = alertFromDetail["alert_match_max"] as? Double ?? 1
        let winDirMax = CGFloat(alertFromDetail["winddirection_max"] as? Double ?? 0)
        let windDirMin = CGFloat(alertFromDetail["winddirection_mini"] as? Double ?? 0)
        let priswlhtmax = CGFloat(alertFromDetail["wavedirection_max"] as? Double ?? 0)
        let priswlhtmin = CGFloat(alertFromDetail["wavedirection_mini"] as? Double ?? 0)
        let secswlMax = CGFloat(alertFromDetail["Swell_directionmax"] as? Double ?? 0)
        let secswlMin = CGFloat(alertFromDetail["Swell_directionmini"] as? Double ?? 0)
        windDirectionCircularSlider.startPointValue = winDirMax
        windDirectionCircularSlider.endPointValue = windDirMin
        windDirectionLbl.text = "Wind Direction (\(Int(windDirMin))° - \(Int(winDirMax))°)"
        primarySwellDirectionLbl.text = "Primary Swell Direction (\(Int(priswlhtmin))° - \(Int(priswlhtmax))°)"
        secondarySwellDirectionLbl.text = "Secondary Swell Direction (\(Int(secswlMin))° - \(Int(secswlMax))°)"
        SecondarySwellDirectionCircularSlider.startPointValue = secswlMax
        SecondarySwellDirectionCircularSlider.endPointValue = secswlMin
        PrimarySwellDirectionCircularSlider.startPointValue = priswlhtmax
        PrimarySwellDirectionCircularSlider.endPointValue = priswlhtmin
        primaryswelldirectionMin = String(Int(round(priswlhtmin)))
        primaryswelldirectionMax = String(Int(round(priswlhtmax)))
        secondaryswelldirectionMin = String(Int(round(secswlMin)))
        secondaryswelldirectionMax = String(Int(round(secswlMax)))
        winddirectionMin = String(Int(round(windDirMin)))
        winddirectionMax = String(Int(round(winDirMax)))
    }
    //MARK: EDIT EXISTING ALERT
    func editExistingAlert() {
        selectedWeather = alertToEditValue["Weather"] as? String ?? "Select Weather"
        if selectedWeather == "" || selectedWeather == "Select Weather"{
            selectedWeather = "Select Weather"
            selectWeatherCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
        }else{
            selectWeatherCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
        }
        selectWeatherBtn.setTitle(selectedWeather, for: .normal)
        iswindspeed = alertToEditValue["is_windspeed"] as? Bool ?? false
        iswinddirection = alertToEditValue["is_winddirection"] as? Bool ?? false
        isprimaryswellheight = alertToEditValue["is_primaryswell_height"] as? Bool ?? false
        isprimaryswellperiod = alertToEditValue["is_primaryswell_period"] as? Bool ?? false
        isprimaryswelldirection = alertToEditValue["is_primaryswell_direction"] as? Bool ?? false
        issecondaryswellheight = alertToEditValue["is_secondaryswell_height"] as? Bool ?? false
        issecondaryswellperiod = alertToEditValue["is_secondaryswell_period"] as? Bool ?? false
        issecondaryswelldirection = alertToEditValue["is_secondaryswell_direction"] as? Bool ?? false
        istideheight = alertToEditValue["is_tide_height"] as? Bool ?? false
        isairtemp = alertToEditValue["is_air_temp"] as? Bool ?? false
        iswatertemp = alertToEditValue["is_water_temp"] as? Bool ?? false
        issetalertrange = alertToEditValue["is_setalert_range"] as? Bool ?? false
        isalertmatch = alertToEditValue["is_alert_match"] as? Bool ?? false
        windSpeedCheckBox.isAlertActiveFor(value:iswindspeed)
        windDirectionCheckBox.isAlertActiveFor(value:iswinddirection)
        primarySwellHeightCheckBox.isAlertActiveFor(value: isprimaryswellheight)
        primarySwellPeriodCheckBox.isAlertActiveFor(value: isprimaryswellperiod)
        primarySwellDirectionCheckBox.isAlertActiveFor(value: isprimaryswelldirection)
        secondarySwellHeightCheckBox.isAlertActiveFor(value: issecondaryswellheight)
        secondarySwellPeriodCheckBox.isAlertActiveFor(value: issecondaryswellperiod)
        secondarySwellDirectionCheckBox.isAlertActiveFor(value: issecondaryswelldirection)
      //  TideHeightCheckBox.isAlertActiveFor(value:istideheight)
        airTemperatureCheckBox.isAlertActiveFor(value:isairtemp)
       // waterTemperatureCheckBox.isAlertActiveFor(value:iswatertemp)
        alertRangeCheckBox.isAlertActiveFor(value:issetalertrange)
        alertMatchCheckBox.isAlertActiveFor(value:isalertmatch)
        
        let windspeedmini = alertToEditValue["windspeed_mini"] as? Double ?? windSpeedSlider.lowerValue
        let windspeedmax = alertToEditValue["windspeed_max"] as? Double ?? windSpeedSlider.upperValue
        let waveheightmini = alertToEditValue["primaryswell_height_mini"] as? Double ?? PrimSwlHTSlider.lowerValue
        let waveheightmax = alertToEditValue["primaryswell_height_max"] as? Double ?? PrimSwlHTSlider.upperValue
        let swellheightmini = alertToEditValue["secondaryswell_height_mini"] as? Double ?? SecSwlHTSlider.lowerValue
        let swellheightmax = alertToEditValue["secondaryswell_height_max"] as? Double ?? SecSwlHTSlider.upperValue
//        let tideheight_Mini = alertToEditValue["tideheight_Mini"] as? Double ?? TideHtSlider.lowerValue
//        let tideheight_max = alertToEditValue["tideheight_max"] as? Double ?? TideHtSlider.upperValue
        let airtemp_mini = alertToEditValue["airtemp_mini"] as? Double ?? AirTempSlider.lowerValue
        let airtemp_max = alertToEditValue["airtemp_max"] as? Double ?? AirTempSlider.upperValue
//        let watertemp_mini = alertToEditValue["watertemp_mini"] as? Double ?? waterTempSlider.lowerValue
//        let watertemp_max = alertToEditValue["watertemp_max"] as? Double ?? waterTempSlider.upperValue
        windSpeedSlider.lowerValue = windspeedmini * 2.237
        windSpeedSlider.upperValue = windspeedmax * 2.237
        PrimSwlHTSlider.lowerValue = waveheightmini * 3.281
        PrimSwlHTSlider.upperValue = waveheightmax * 3.281
        PrimSwlPerSlider.lowerValue = alertToEditValue["primaryswell_period_mini"] as? Double ?? 0
        PrimSwlPerSlider.upperValue = alertToEditValue["primaryswell_period_max"] as? Double ?? 0
        SecSwlHTSlider.lowerValue = swellheightmini * 3.281
        SecSwlHTSlider.upperValue = swellheightmax * 3.281
        SecSwlPerSlider.lowerValue = alertToEditValue["secondaryswell_period_mini"] as? Double ?? 0
        SecSwlPerSlider.upperValue = alertToEditValue["secondaryswell_period_max"] as? Double ?? 0
//        TideHtSlider.lowerValue = tideheight_Mini * 3.281
//        TideHtSlider.upperValue = tideheight_max * 3.281
        AirTempSlider.lowerValue = (airtemp_mini.roundedDecimalToFahrenheit(roundPlaces: 1))
        AirTempSlider.upperValue = (airtemp_max.roundedDecimalToFahrenheit(roundPlaces: 1))
//        waterTempSlider.lowerValue = (watertemp_mini * 1.8) + 32
//        waterTempSlider.upperValue = (watertemp_max * 1.8) + 32
        SetAlertRangeSlider.lowerValue = alertToEditValue["setalertrangemin"] as? Double ?? 1
        SetAlertRangeSlider.upperValue = alertToEditValue["setalertrangemax"] as? Double ?? 1
        AlertmatchSlider.lowerValue = alertToEditValue["alert_match_mini"] as? Double ?? 1
        AlertmatchSlider.upperValue = alertToEditValue["alert_match_max"] as? Double ?? 1
        let winDirMax = CGFloat(alertToEditValue["winddirection_max"] as? Double ?? 0)
        let windDirMin = CGFloat(alertToEditValue["winddirection_mini"] as? Double ?? 0)
        let priswlhtmax = CGFloat(alertToEditValue["primaryswell_direction_max"] as? Double ?? 0)
        let priswlhtmin = CGFloat(alertToEditValue["primaryswell_direction_mini"] as? Double ?? 0)
        let secswlMax = CGFloat(alertToEditValue["secondaryswell_direction_max"] as? Double ?? 0)
        let secswlMin = CGFloat(alertToEditValue["secondaryswell_direction_mini"] as? Double ?? 0)
        windDirectionCircularSlider.startPointValue = winDirMax
        windDirectionCircularSlider.endPointValue = windDirMin
        windDirectionLbl.text = "Wind Direction (\(Int(windDirMin))° - \(Int(winDirMax))°)"
        primarySwellDirectionLbl.text = "Primary Swell Direction (\(Int(priswlhtmin))° - \(Int(priswlhtmax))°)"
        secondarySwellDirectionLbl.text = "Secondary Swell Direction (\(Int(secswlMin))° - \(Int(secswlMax))°)"
        SecondarySwellDirectionCircularSlider.startPointValue = secswlMax
        SecondarySwellDirectionCircularSlider.endPointValue = secswlMin
        PrimarySwellDirectionCircularSlider.startPointValue = priswlhtmax
        PrimarySwellDirectionCircularSlider.endPointValue = priswlhtmin
        primaryswelldirectionMin = String(Int(round(priswlhtmin)))
        primaryswelldirectionMax = String(Int(round(priswlhtmax)))
        secondaryswelldirectionMin = String(Int(round(secswlMin)))
        secondaryswelldirectionMax = String(Int(round(secswlMax)))
        winddirectionMin = String(Int(round(windDirMin)))
        winddirectionMax = String(Int(round(winDirMax)))
        }
    // MARK: - Action
    
    @IBAction func saveAlertBtnAction(_ sender: Any) {
        if issetalertrange == false || isalertmatch == false{
            PresentAlert(message:"Please set both alert days range and alert match percentage", title: "SURFER Forecast")
        }else{
        self.view.showProgress()
            if selectedWeather == "Select Weather"{
                selectedWeather = ""
            }
        let params = ["user_id":String(USER_ID),"location_id":locationIDforAlert,"alert_id":alertID,"is_windspeed":"\(iswindspeed)","windspeed_mini":"\(Int(round(windSpeedSlider.lowerValue)))","windspeed_max":"\(Int(round(windSpeedSlider.upperValue)))","is_winddirection":"\(iswinddirection)","winddirection_mini":winddirectionMin,"winddirection_max":winddirectionMax,"is_primaryswell_height":"\(isprimaryswellheight)","primaryswell_height_mini":"\(Int(round(PrimSwlHTSlider.lowerValue)))", "primaryswell_height_max":"\(Int(round(PrimSwlHTSlider.upperValue)))" ,"is_primaryswell_period":"\(isprimaryswellperiod)","primaryswell_period_mini":"\(Int(round(PrimSwlPerSlider.lowerValue)))","primaryswell_period_max":"\(Int(round(PrimSwlPerSlider.upperValue)))","is_primaryswell_direction":"\(isprimaryswelldirection)","primaryswell_direction_mini":primaryswelldirectionMin,"primaryswell_direction_max":primaryswelldirectionMax,"is_secondaryswell_height":"\(issecondaryswellheight)","secondaryswell_height_mini":"\(Int(round(SecSwlHTSlider.lowerValue)))","secondaryswell_height_max":"\(Int(round(SecSwlHTSlider.upperValue)))","is_secondaryswell_direction":"\(issecondaryswelldirection)","secondaryswell_direction_mini":secondaryswelldirectionMin,"secondaryswell_direction_max":secondaryswelldirectionMax,"is_secondaryswell_period":"\(issecondaryswellperiod)","secondaryswell_period_mini":"\(Int(round(SecSwlPerSlider.lowerValue)))","secondaryswell_period_max":"\(Int(round(SecSwlPerSlider.upperValue)))","is_tide_height":"\(istideheight)","tide_height_mini":"0","tide_height_max":"0","is_air_temp":"\(isairtemp)","air_temp_mini":"\(Int(round(AirTempSlider.lowerValue)))","air_temp_max":"\(Int(round(AirTempSlider.upperValue)))","is_water_temp":"\(iswatertemp)","water_temp_mini":"0","water_temp_max":"0","is_setalert_range":"\(issetalertrange)","setalert_range_mini":"\(Int(round(SetAlertRangeSlider.lowerValue)))","setalert_range_max":"\(Int(round(SetAlertRangeSlider.upperValue)))","is_alert_match":"\(isalertmatch)","alert_match_mini":"\(Int(round(AlertmatchSlider.lowerValue)))","alert_match_max":"\(Int(round(AlertmatchSlider.upperValue)))","Weather":selectedWeather] as [String : String]
        //,"Weather":selectedWeather
        let headers: HTTPHeaders = [
            "Content-Type": "application/x-www-form-urlencoded",
            "Accept": "application/json"
        ]
            print(params)
            guard let serviceUrl = URL(string: "\(baseUrl)/api/CreateAlert") else { return }
        Alamofire.request(serviceUrl,method: .post,parameters: params,encoding: URLEncoding.default,headers: headers).responseJSON { (response)  in
            print(response.request as AnyObject)
            print(response.request?.urlRequest)
            if response.result.value != nil{
                let value = response.result.value as! [String:AnyObject]
                // let status = value["status"] as! String
                let Message = value["Message"] as! String
                if Message == "Inserted successfully!" || Message == "Updated successfully!"{
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue:NotificationsKeys._triggeredalert.rawValue), object: nil)
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue:NotificationsKeys._managealert.rawValue), object: nil)
                    selectedLocationForAlert = ""
                    alertID = ""
                    locationIDforAlert = ""
                    // create the alert
                    self.view.dismissProgress()
//                    let alert = UIAlertController(title: "SURFER Forecast", message: "Alert saved successfully.", preferredStyle: UIAlertController.Style.alert)
//                    alert.setValue(NSAttributedString(string: "SURFER Forecast", attributes: [NSAttributedString.Key.font : UIFont(name:"Krub-Bold", size: 20) as Any, NSAttributedString.Key.foregroundColor :hexStringToUIColor(hex: "#374785")]), forKey: "attributedTitle")
//                    // add an action (button)
//                    alert.addAction(UIAlertAction(title: "Ok", style: UIAlertAction.Style.default, handler: { action in
//                        // do something like...
//                        self.dismiss(animated: true, completion: nil)
//                    }))
//                    // show the alert
//                    self.present(alert, animated: true, completion: nil)
                    
                    self.disableTabbar()
                    let alertVC = PMAlertController(title: "SURFER Forecast", description: "Alert saved successfully.", image: UIImage(named: ""), style: .alert)
                    alertVC.alertView.backgroundColor = hexStringToUIColor(hex: "#BBDEFB")
                    alertVC.alertTitle.textColor = hexStringToUIColor(hex: "#374785")
                    alertVC.alertTitle.textAlignment = NSTextAlignment.left
                    alertVC.alertTitle.font = UIFont(name:"Krub-Bold", size: 20)
                    alertVC.alertDescription.textColor = UIColor.gray
                    alertVC.alertDescription.textAlignment = NSTextAlignment.left
                    alertVC.alertDescription.font = UIFont(name:"SegoeUI-Regular", size: 16)
                    alertVC.addAction(PMAlertAction(title: "Ok", style: .cancel, action: { () in
                        self.dismiss(animated: true, completion: nil)
                        self.enableTabbar()
                    }))
                    self.present(alertVC, animated: true, completion: nil)
                }else{
                    self.PresentAlert(message: Message, title: "SURFER Forecast")
                    self.view.dismissProgress()
                }
            }else{
                self.PresentAlert(message: response.error?.localizedDescription ?? "could't connect to server", title: "SURFER Forecast")
                self.view.dismissProgress()
            }
        }
        }
    }
    
    @IBAction func WindSpeedCheckBtnAction(_ sender: Any) {
        
        if windSpeedCheckBox.backgroundImage(for: .normal) == UIImage(named: "checkboxchecked"){
            windSpeedCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            iswindspeed = false
        }else{
            windSpeedCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            iswindspeed = true
        }
    }
    @IBAction func WindDirectionCheckBtnAction(_ sender: Any) {
        
        if windDirectionCheckBox.backgroundImage(for: .normal) == UIImage(named: "checkboxchecked"){
            windDirectionCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            iswinddirection = false
        }else{
            windDirectionCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            iswinddirection = true
        }
    }
    @IBAction func primarySwellHeightCheckBtnAction(_ sender: Any) {
        
        if primarySwellHeightCheckBox.backgroundImage(for: .normal) == UIImage(named: "checkboxchecked"){
            primarySwellHeightCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            isprimaryswellheight = false
        }else{
            primarySwellHeightCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            isprimaryswellheight = true
        }
    }
    @IBAction func primarySwellPeriodCheckBtnAction(_ sender: Any) {
        
        if primarySwellPeriodCheckBox.backgroundImage(for: .normal) == UIImage(named: "checkboxchecked"){
            primarySwellPeriodCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            isprimaryswellperiod = false
        }else{
            primarySwellPeriodCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            isprimaryswellperiod = true
        }
    }
    @IBAction func primarySwellDirectionCheckBtnAction(_ sender: Any) {
        
        if primarySwellDirectionCheckBox.backgroundImage(for: .normal) == UIImage(named: "checkboxchecked"){
            primarySwellDirectionCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            isprimaryswelldirection = false
        }else{
            primarySwellDirectionCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            isprimaryswelldirection = true
        }
    }
    @IBAction func secondarySwellHeightCheckBtnAction(_ sender: Any) {
        
        if secondarySwellHeightCheckBox.backgroundImage(for: .normal) == UIImage(named: "checkboxchecked"){
            secondarySwellHeightCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            issecondaryswellheight = false
        }else{
            secondarySwellHeightCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            issecondaryswellheight = true
        }
    }
    @IBAction func secondarySwellPeriodCheckBtnAction(_ sender: Any) {
        
        if secondarySwellPeriodCheckBox.backgroundImage(for: .normal) == UIImage(named: "checkboxchecked"){
            secondarySwellPeriodCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            issecondaryswellperiod = false
        }else{
            secondarySwellPeriodCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            issecondaryswellperiod = true
        }
    }
    @IBAction func secondarySwellDirectionCheckBtnAction(_ sender: Any) {
        
        if secondarySwellDirectionCheckBox.backgroundImage(for: .normal) == UIImage(named: "checkboxchecked"){
            secondarySwellDirectionCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            issecondaryswelldirection = false
        }else{
            secondarySwellDirectionCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            issecondaryswelldirection = true
        }
    }
//    @IBAction func TideHeightCheckBtnAction(_ sender: Any) {
//
//        if TideHeightCheckBox.backgroundImage(for: .normal) == UIImage(named: "checkboxchecked"){
//            TideHeightCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
//            istideheight = false
//        }else{
//            TideHeightCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
//            istideheight = true
//        }
//    }
    @IBAction func selectWeatherCheckBtnAction(_ sender: Any) {
           UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
               if self.TVviewHt.constant == 190 {
                   self.TVviewHt.constant = 0
               }else{
                   self.TVviewHt.constant = 190
               }
               self.view.layoutIfNeeded()
           }, completion: nil)
       }
    @IBAction func AirTemperatureCheckBtnAction(_ sender: Any) {
        if airTemperatureCheckBox.backgroundImage(for: .normal) == UIImage(named: "checkboxchecked"){
            airTemperatureCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            isairtemp = false
        }else{
            airTemperatureCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            isairtemp = true
        }
    }
//    @IBAction func WaterTemperatureCheckBtnAction(_ sender: Any) {
//        if waterTemperatureCheckBox.backgroundImage(for: .normal) == UIImage(named: "checkboxchecked"){
//            waterTemperatureCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
//            iswatertemp = false
//        }else{
//            waterTemperatureCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
//            iswatertemp = true
//        }
//    }
    @IBAction func alertRangeCheckBtnAction(_ sender: Any) {
        if alertRangeCheckBox.backgroundImage(for: .normal) == UIImage(named: "checkboxchecked"){
            alertRangeCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            issetalertrange = false
        }else{
            alertRangeCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            issetalertrange = true
        }
    }
    @IBAction func alertMatchCheckBtnAction(_ sender: Any) {
        
        if alertMatchCheckBox.backgroundImage(for: .normal) == UIImage(named: "checkboxchecked"){
            alertMatchCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            isalertmatch = false
        }else{
            alertMatchCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            isalertmatch = true
        }
    }
    @IBAction func windSpeedValueChanged(_ sender: Any) {
        windSpeedMin = String(Int(round((sender as! RangeSlider).lowerValue)))
        windSpeedMax = String(Int(round((sender as! RangeSlider).upperValue)))
        if Int(round((sender as! RangeSlider).upperValue)) > 0{
            windSpeedCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            iswindspeed = true
        }else{
            windSpeedCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            iswindspeed = false
        }
    }
    
    @IBAction func WindDirectionValueChanged(_ sender: Any) {
        
        windDirectionLbl.text = "Wind Direction (\(Int(round((sender as! RangeCircularSlider).endPointValue)))° - \(Int(round((sender as! RangeCircularSlider).startPointValue)))°)"
        winddirectionMin = String(Int((sender as! RangeCircularSlider).endPointValue))//
        winddirectionMax = String(Int((sender as! RangeCircularSlider).startPointValue))//
        if windDirectionLbl.text == "Wind Direction (0° - 360°)"{
            windDirectionCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            iswinddirection = false
        }else{
            windDirectionCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            iswinddirection = true
        }
        
    }
    @IBAction func primarySwellHeightValueChanged(_ sender: Any) {
        primaryswellheightMin = String(Int(round((sender as! RangeSlider).lowerValue)))//
        primaryswellheightMax = String(Int(round((sender as! RangeSlider).upperValue)))//
        if Int(round((sender as! RangeSlider).upperValue)) > 0{
            primarySwellHeightCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            isprimaryswellheight = true
        }else{
            primarySwellHeightCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            isprimaryswellheight = false
        }
    }
    @IBAction func primarySwellPeriodValueChanged(_ sender: Any) {
        primaryswellperiodMin = String(Int(round((sender as! RangeSlider).lowerValue)))
        primaryswellperiodMax = String(Int(round((sender as! RangeSlider).upperValue)))
        if Int(round((sender as! RangeSlider).upperValue)) > 0{
            primarySwellPeriodCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            isprimaryswellperiod = true
        }else{
            primarySwellPeriodCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            isprimaryswellperiod = false
        }
    }
    
    
    @IBAction func PrimarySwellDirectionValueChanged(_ sender: Any) {
        
        primarySwellDirectionLbl.text = "Primary Swell Direction (\(Int(round((sender as! RangeCircularSlider).endPointValue)))° - \(Int(round((sender as! RangeCircularSlider).startPointValue)))°)"
        primaryswelldirectionMin = String(Int(round((sender as! RangeCircularSlider).endPointValue)))
        primaryswelldirectionMax = String(Int(round((sender as! RangeCircularSlider).startPointValue)))
        if primarySwellDirectionLbl.text == "Wind Direction (0° - 360°)"{
            primarySwellDirectionCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            isprimaryswelldirection = false
        }else{
            primarySwellDirectionCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            isprimaryswelldirection = true
        }
        
    }
    @IBAction func secondarySwellHeightValueChanged(_ sender: Any) {
        secondaryswellheightMin = String(Int(round((sender as! RangeSlider).lowerValue)))//
        secondaryswellheightMax = String(Int(round((sender as! RangeSlider).upperValue)))//
        if Int(round((sender as! RangeSlider).upperValue)) > 0{
            secondarySwellHeightCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            issecondaryswellheight = true
        }else{
            secondarySwellHeightCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            issecondaryswellheight = false
        }
    }
    @IBAction func secondarySwellPeriodValueChanged(_ sender: Any) {
        secondaryswellperiodMin = String(Int(round((sender as! RangeSlider).lowerValue)))
        secondaryswellperiodMax = String(Int(round((sender as! RangeSlider).upperValue)))
        if Int(round((sender as! RangeSlider).upperValue)) > 0{
            secondarySwellPeriodCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            issecondaryswellperiod = true
        }else{
            secondarySwellPeriodCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            issecondaryswellperiod = false
        }
    }
    
    
    @IBAction func secondarySwellDirectionValueChanged(_ sender: Any) {
        
        secondarySwellDirectionLbl.text = "Secondary Swell Direction (\(Int(round((sender as! RangeCircularSlider).endPointValue)))° - \(Int(round((sender as! RangeCircularSlider).startPointValue)))°)"
        
        secondaryswelldirectionMin = String(Int(round((sender as! RangeCircularSlider).endPointValue)))
        secondaryswelldirectionMax = String(Int(round((sender as! RangeCircularSlider).startPointValue)))
        
        if secondarySwellDirectionLbl.text == "Wind Direction (0° - 360°)"{
            secondarySwellDirectionCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            issecondaryswelldirection = false
        }else{
            secondarySwellDirectionCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            issecondaryswelldirection = true
        }
    }
//    @IBAction func TideHeightValueChanged(_ sender: Any) {
//        tideheightMin = String(Int(round((sender as! RangeSlider).lowerValue)))//
//        tideheightMax = String(Int(round((sender as! RangeSlider).upperValue)))//
//        if Int(round((sender as! RangeSlider).upperValue)) > -5{
//            TideHeightCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
//            istideheight = true
//        }else{
//            TideHeightCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
//            istideheight = false
//        }
//    }
    @IBAction func AirTemperatureValueChanged(_ sender: Any) {
        airtempMin = String(Int(round((sender as! RangeSlider).lowerValue)))//
        airtempMax = String(Int(round((sender as! RangeSlider).upperValue)))//
        if Int(round((sender as! RangeSlider).upperValue)) > 0{
            airTemperatureCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            isairtemp = true
        }else{
            airTemperatureCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            isairtemp = false
        }
    }
//    @IBAction func waterTemperatureValueChanged(_ sender: Any) {
//        watertemptMin = String(Int(round((sender as! RangeSlider).lowerValue)))//
//        watertempMax = String(Int(round((sender as! RangeSlider).upperValue)))//
//        if Int(round((sender as! RangeSlider).upperValue)) > 0{
//            waterTemperatureCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
//            iswatertemp = true
//        }else{
//            waterTemperatureCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
//            iswatertemp = false
//        }
//    }
    @IBAction func AlertRangeValueChanged(_ sender: Any) {
        setalertrangeMin = String(Int(round((sender as! RangeSlider).lowerValue)))
        setalertrangeMax = String(Int(round((sender as! RangeSlider).upperValue)))
        if Int(round((sender as! RangeSlider).upperValue)) > 1{
            alertRangeCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            issetalertrange = true
        }else{
            alertRangeCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            issetalertrange = false
        }
    }
    @IBAction func AlertMatchValueChanged(_ sender: Any) {
        alertmatchMin = String(Int(round((sender as! RangeSlider).lowerValue)))
        alertmatchMax = String(Int(round((sender as! RangeSlider).upperValue)))
        if Int(round((sender as! RangeSlider).upperValue)) > 1{
            alertMatchCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
            isalertmatch = true
        }else{
            alertMatchCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
            isalertmatch = false
        }
    }
    @IBAction func BackBtnActioon(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func setLocationBtnAction(_ sender: Any) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "SearchfromHomeVC") as! SearchfromHomeVC
        vc.searchFor = "Alert"
        vc.modalPresentationStyle = .fullScreen
        self.present(vc, animated: true, completion: nil)
    }
    @IBAction func clearBtnAction(_ sender: Any) {
        clearValues()
    }
    
    @IBAction func selectWeatherBtnAction(_ sender: Any) {
        UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
            if self.TVviewHt.constant == 190 {
                self.TVviewHt.constant = 0
            }else{
                self.TVviewHt.constant = 190
            }
            self.view.layoutIfNeeded()
        }, completion: nil)
    }
    
}
extension SetAlertVC:UITableViewDataSource,UITableViewDelegate{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return weatherTypes.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CountryRegionSearchTVCell", for: indexPath) as! CountryRegionSearchTVCell
        cell.country_region_lbl.text = weatherTypes[indexPath.row]
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let weather = weatherTypes[indexPath.row]
        if weather == "Select Weather"{
            selectedWeather = ""
            selectWeatherCheckBox.setBackgroundImage(UIImage(named: "checkboxempty"), for: .normal)
        }else{
            selectedWeather = weather
            selectWeatherCheckBox.setBackgroundImage(UIImage(named: "checkboxchecked"), for: .normal)
        }
        selectWeatherBtn.setTitle(weather, for: .normal)
        UIView.animate(withDuration: 0.4, delay: 0, options: .curveEaseInOut, animations: {
            
            self.TVviewHt.constant = 0
            self.view.layoutIfNeeded()
        }, completion: nil)
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
}
