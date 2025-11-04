//
//  ForecastTileCVCell.swift
//  surfable
//
//  Created by Silstone on 09/09/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit

class ForecastTileCVCell: UICollectionViewCell {
    
    @IBOutlet weak var alertMatchImg: UIImageView!
    @IBOutlet weak var alertPercentage: UILabel!
    @IBOutlet weak var DateAndDay: UILabel!
    @IBOutlet weak var dayLbl: UILabel!
    @IBOutlet weak var timeLbl: UILabel!
    @IBOutlet weak var labelTopConst: NSLayoutConstraint!
    @IBOutlet weak var primarySwellHeightVLbl: UILabel!
    @IBOutlet weak var primarySwellHeightView: UIView!
    @IBOutlet weak var primarySwellHeightConstant: NSLayoutConstraint!
    @IBOutlet weak var primarySwellDirectionImg: UIImageView!
    @IBOutlet weak var primarySwellPeriodsLbl: UILabel!
    @IBOutlet weak var primarySwellDirLbl:UILabel!
    
    @IBOutlet weak var secondarySwellHeightVLbl: UILabel!
    @IBOutlet weak var secondarySwellHeightView: UIView!
    @IBOutlet weak var secondarySwellHeightConstant: NSLayoutConstraint!
    @IBOutlet weak var secondarySwellDirectionImg: UIImageView!
    @IBOutlet weak var secondarySwellPeriodsLbl: UILabel!
    @IBOutlet weak var secondarySwellDirLbl:UILabel!
    
    @IBOutlet weak var windWaveHeightVLbl: UILabel!
    @IBOutlet weak var windWaveView: UIView!
    @IBOutlet weak var windWaveHeightConstant: NSLayoutConstraint!
    @IBOutlet weak var windWaveDirectionImg: UIImageView!
    @IBOutlet weak var windWavePeriodsLbl: UILabel!
    @IBOutlet weak var windWaveDirLbl:UILabel!
    
    @IBOutlet weak var windDirectionImg: UIImageView!
    @IBOutlet weak var windSpeedLbl: UILabel!
    @IBOutlet weak var windDirectionDirLbl:UILabel!
    
    @IBOutlet weak var tideHeightVLbl: UILabel!
    @IBOutlet weak var tideHeightView: UIView!
    @IBOutlet weak var tideHeightConstant: NSLayoutConstraint!
    
    @IBOutlet weak var airPressureLbl:UILabel!
    @IBOutlet weak var humidityLbl:UILabel!
    @IBOutlet weak var visibilityLbl:UILabel!
    
    
    @IBOutlet weak var tempWaterLbl: UILabel!
    @IBOutlet weak var tempAirLbl: UILabel!
    
    @IBOutlet weak var weatherImg: UIImageView!
    @IBOutlet weak var weatherLbl: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.primarySwellHeightView.clipsToBounds = true
        self.primarySwellHeightView.layer.cornerRadius = 5
        self.primarySwellHeightView.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        self.windWaveView.clipsToBounds = true
        self.windWaveView.layer.cornerRadius = 5
        self.windWaveView.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        self.secondarySwellHeightView.clipsToBounds = true
        self.secondarySwellHeightView.layer.cornerRadius = 5
        self.secondarySwellHeightView.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
        self.tideHeightView.clipsToBounds = true
        self.tideHeightView.layer.cornerRadius = 5
        self.tideHeightView.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
    }
}
class MenuForecastTileCVCell: UICollectionViewCell {
    
    @IBOutlet weak var labelTopConst: NSLayoutConstraint!
    @IBOutlet weak var alertMatchImg: UIImageView!
    @IBOutlet weak var alertPercentage: UILabel!
    @IBOutlet weak var DateAndDay: UILabel!
    @IBOutlet weak var dayLbl: UILabel!
    @IBOutlet weak var timeLbl: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
}
