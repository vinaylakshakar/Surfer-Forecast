//
//  Events.swift
//  surfable
//
//  Created by Silstone on 07/04/20.
//  Copyright © 2020 Silstone Group. All rights reserved.
//

import Foundation
import Segment_MoEngage

//Segment Events
class Events: NSObject{
    //SIGN UP , LOGIN , LOGOUT
    func setUserProfileAttributes(Event_Name:String,name:String,email:String,userID:Int) {
        SEGAnalytics.shared()?.track(Event_Name, properties: ["USER NAME" : name,"EMAIL":email,"UNIQUE_ID":userID])
        SEGAnalytics.shared()?.identify("\(userID)", traits: ["USER NAME" : name,"EMAIL":email,"UNIQUE_ID":userID])
       
    }
    //ADD_TO_FAVOURITES
    func ADD_TO_FAVOURITES(CITY_NAME:String,COUNTRY_NAME:String)  {
        SEGAnalytics.shared()?.track("ADD_TO_FAVOURITES", properties: ["CITY_NAME" : CITY_NAME,"COUNTRY_NAME":COUNTRY_NAME])
    }
    //DELETE CITY
    func DELETE_FAVOURITES(CITY_NAME:String,COUNTRY_NAME:String)  {
        SEGAnalytics.shared()?.track("DELETE CITY", properties: ["CITY_NAME" : CITY_NAME,"COUNTRY_NAME":COUNTRY_NAME])
    }
    //DETAILS_PAGE_VISITED
    func DETAILS_PAGE_VISITED(CITY_NAME:String,COUNTRY_NAME:String)  {
        SEGAnalytics.shared()?.track("DETAILS_PAGE_VISITED", properties: ["CITY_NAME" : CITY_NAME,"COUNTRY_NAME":COUNTRY_NAME])
    }
    //SEARCH ATTEMPT
    func SEARCH_ATTEMPT(is_result_found:Bool,RESULT_CLICKED:String)  {
           SEGAnalytics.shared()?.track("SEARCH ATTEMPT", properties: ["is_result_found" : is_result_found,"RESULT_CLICKED":RESULT_CLICKED])
       }
    //APP_EXIT
    func APP_EXIT(LAST_EXIT_TIME:Date)  {
        SEGAnalytics.shared()?.track("APP_EXIT", properties: ["LAST_EXIT_TIME" : LAST_EXIT_TIME])
    }
    //NOTIFICATION
    func NOTIFICATION(NOTIFICATION_PREFERENCE:Bool)  {
        SEGAnalytics.shared()?.track("NOTIFICATION", properties: ["NOTIFICATION_PREFERENCE" : NOTIFICATION_PREFERENCE])
        
    }
    //SET_ALERT
    func SET_ALERT(ALERT_DETAILS:String)  {
        SEGAnalytics.shared()?.track("SET_ALERT", properties: ["ALERT_DETAILS" : ALERT_DETAILS])
    }
    //FORECAST_PAGE_VISITED
    func FORECAST_PAGE_VISITED(FORECAST_TYPE:String)  {
           SEGAnalytics.shared()?.track("FORECAST_PAGE_VISITED", properties: ["FORECAST_TYPE" : FORECAST_TYPE])
    }
}
