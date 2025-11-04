//
//  DetailByLocationTVCell.swift
//  surfable
//
//  Created by Silstone Group on 17/05/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit
import WebKit

class DetailByLocationTVCell: UITableViewCell {
    
    
    @IBOutlet weak var graphForLbl: UILabel!
    @IBOutlet weak var web_view: WKWebView!
    
    @IBOutlet weak var rangeLbl: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}
class DetailByLocSurfTVCell: UITableViewCell {
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}


class DetailByLocSwellTVCell: UITableViewCell {
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
}
class DetailByLocWindTVCell: UITableViewCell {
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
}
class DetailByLocTideTVCell: UITableViewCell {
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
}
class DetailByLocWeatherTVCell: UITableViewCell,UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout {
    
    var dateData = [String]()
    var weather = [Double]()
    var waterTemp = [Double]()
    var weatherImg = [String]()
    var indexpathForWeather = 230
    var indexpathForWater = 230
    var TvIndexPath = Int()
    @IBOutlet weak var CellHeadingLbl: UILabel!
    @IBOutlet weak var weatherCollectionView: UICollectionView!
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dateData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "TVInsideCVCell", for: indexPath) as! TVInsideCVCell
        if TvIndexPath == 5{
            cell.ImgHeight.constant = 22
            cell.temperatureLbl.backgroundColor = .clear
            if UNITS == "Metric"{
                cell.temperatureLbl.text = "\((weather[indexPath.row]).rounded(toPlaces: 1))°C"
            }else{
                cell.temperatureLbl.text = "\((weather[indexPath.row]).rounded(toPlaces: 1))°F"
            }
            cell.timeLbl.text = dateData[indexPath.row]
            cell.weatherImg.sd_setImage(with: URL(string:weatherImg[indexPath.row]), placeholderImage: UIImage(named: "weather"), options: .continueInBackground, completed: nil)
            if indexPath.row == indexpathForWeather{
                cell.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
            }else{
                cell.backgroundColor = .white
            }
        }else{
            cell.timeLbl.text = dateData[indexPath.row]
            cell.ImgHeight.constant = 0
            cell.temperatureLbl.backgroundColor = hexStringToUIColor(hex: "#9FCFFF")
            if UNITS == "Metric"{
                cell.temperatureLbl.text = "\((waterTemp[indexPath.row]).rounded(toPlaces: 1))°C"
            }else{
                cell.temperatureLbl.text = "\((waterTemp[indexPath.row]).rounded(toPlaces: 1))°F"
            }
            if indexPath.row == indexpathForWater{
                cell.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
            }else{
                cell.backgroundColor = .white
            }
        }
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 60, height: 105)
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let cell = weatherCollectionView.cellForItem(at: indexPath) as! TVInsideCVCell
        if TvIndexPath == 5{
            indexpathForWeather = indexPath.row
            alertWithHistData.setValue((weather[indexPath.row]).rounded(toPlaces: 1), forKey: "airtemp_max")
            alertWithHistData.setValue(true, forKey: "is_air_temp")
            cell.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
            weatherCollectionView.reloadData()
        }else{
            indexpathForWater = indexPath.row
            alertWithHistData.setValue((waterTemp[indexPath.row]).rounded(toPlaces: 1), forKey: "watertemp_max")
            alertWithHistData.setValue(true, forKey: "is_water_temp")
            cell.backgroundColor = hexStringToUIColor(hex: "#F8E9A1")
            weatherCollectionView.reloadData()
        }
    }
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.weatherCollectionView.delegate = self
        self.weatherCollectionView.dataSource = self
        
        weatherCollectionView.contentInset = UIEdgeInsets(top: 0, left: 5, bottom: 0, right: 5)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
}
class DetailByLocWaterTempTVCell: UITableViewCell {
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
}
