//
//  File.swift
//  surfable
//
//  Created by Silstone Group on 09/04/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import Foundation
import Alamofire

//MARK: BASE URL
var baseUrl = "http://52.14.98.136"      //production
////var baseUrl = "http://3.133.122.230"    // development
//var baseUrl = "http://3.21.27.86"    // development
//var baseUrl = "http://52.14.98.136:8085"//"http://18.190.24.216"  //development created on 22 april 20
class HttpClientApi: NSObject{
    
    //MARK: POST API
    func callPostApi(apiFor:String,parameters:[String:Any],completionHandler: @escaping (_ response: DataResponse<Any>) -> Void)  {
        
        let headers: HTTPHeaders = [
            "Content-Type": "application/x-www-form-urlencoded",
           "Accept": "application/json"
            ]
        guard let serviceUrl = URL(string: "\(baseUrl)/api/\(apiFor)") else { return }
        Alamofire.request(serviceUrl,method: .post,parameters: parameters,encoding: URLEncoding.default,headers: headers).responseJSON { (response)  in
            completionHandler(response)
        }
    }
    //MARK: GET API
    func callGetApi(apiFor:String,parameters:String,completionHandler: @escaping (_ response: DataResponse<Any>) -> Void)  {

        let originalString = "\(baseUrl)/api/\(apiFor)?\(parameters)"
        let urlString = originalString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
        guard let serviceUrl = URL(string:urlString!) else { return }
        Alamofire.request(serviceUrl, method: .get, encoding: JSONEncoding.default).responseJSON { (response) in
           completionHandler(response)
        }
    }
    //MARK: STORM GET API
    func callStormGlassGetApi(latitude:Double,longitude:Double,completionHandler: @escaping (_ response: DataResponse<Any>) -> Void)  {
        let headers: HTTPHeaders = [
            "Authorization":"86fbbd12-372c-11e9-a7d7-0242ac130004-86fbbe48-372c-11e9-a7d7-0242ac130004",
            //"0e5633ee-3676-11e9-89e7-0242ac130004-0e563510-3676-11e9-89e7-0242ac130004"
            //"1cf23b14-4eea-11e9-9518-0242ac130004-1cf23c54-4eea-11e9-9518-0242ac130004"
            //"70c9414c-5791-11e9-869f-0242ac130004-70c9423c-5791-11e9-869f-0242ac130004",
            //paid 1000 calls api //"86fbbd12-372c-11e9-a7d7-0242ac130004-86fbbe48-372c-11e9-a7d7-0242ac130004",
            "Accept": "application/json",
            ]
        
        guard let serviceUrl = URL(string: "https://api.stormglass.io/point?lat=\(latitude)&lng=\(longitude)&source=sg&params=airTemperature,cloudCover,precipitation,swellDirection,swellHeight,swellPeriod,waterTemperature,waveDirection,waveHeight,wavePeriod,seaLevel,windDirection,windSpeed") else { return }
        Alamofire.request(serviceUrl, method: .get, encoding: JSONEncoding.default,headers: headers).responseJSON { (response) in
            completionHandler(response)
        }
    }
    //MARK: POST API FOR MAKE FAVOURITE
    func Make_FavouritApi(USERID:String,Location_ID:String,completionHandler: @escaping (_ response: DataResponse<Any>) -> Void)  {
        
        let headers: HTTPHeaders = [
            "Content-Type": "application/x-www-form-urlencoded",
            "Accept": "application/json"
        ]
        
        guard let serviceUrl = URL(string: "\(baseUrl)/api/makefavorite") else { return }
        let parameters = ["user_id" : USERID,"location_id":Location_ID,"image_id":"","Isimage":0] as [String : Any]
        Alamofire.request(serviceUrl,method: .post,parameters: parameters,encoding: URLEncoding.default,headers: headers).responseJSON { (response)  in
            completionHandler(response)
           
        }
    }
    //MARK: POST API FOR MAKE UNFAVOURITE
    func Make_UnfavouritApi(USERID:Int,Location_ID:Int,completionHandler: @escaping (_ response: DataResponse<Any>) -> Void)  {
        
        let headers: HTTPHeaders = [
            "Content-Type": "application/x-www-form-urlencoded",
            "Accept": "application/json"
        ]
        
        guard let serviceUrl = URL(string: "\(baseUrl)/api/UnFavorite") else { return }
        let parameters = ["user_id" : USERID,"location_id":Location_ID,"image_id":"","Isimage":0] as [String : Any]
        Alamofire.request(serviceUrl,method: .post,parameters: parameters,encoding: URLEncoding.default,headers: headers).responseJSON { (response)  in
            completionHandler(response)
        }
    }
}
