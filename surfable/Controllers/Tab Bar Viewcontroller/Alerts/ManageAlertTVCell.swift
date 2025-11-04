//
//  ManageAlertTVCell.swift
//  surfable
//
//  Created by Silstone Group on 03/04/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit

class ManageAlertTVCell: UITableViewCell {
    
    @IBOutlet weak var BackgroundImg: UIImageView!
    @IBOutlet weak var weatherImg: UIImageView!
    @IBOutlet weak var locationNameLbl: UILabel!
    @IBOutlet weak var regionLbl: UILabel!
    @IBOutlet weak var swellHtLbl: UILabel!
    @IBOutlet weak var swellDirLbl: UILabel!
    @IBOutlet weak var swellperiodLbl: UILabel!
    @IBOutlet weak var waveHtLbl: UILabel!
    @IBOutlet weak var waveDirLbl: UILabel!
    @IBOutlet weak var waveperiodLbl: UILabel!
    @IBOutlet weak var windSpeedLbl: UILabel!
    @IBOutlet weak var windDirLbl: UILabel!
    @IBOutlet weak var airTempRangeLbl: UILabel!
    @IBOutlet weak var waterTempRangeLbl: UILabel!
    @IBOutlet weak var tideHtRangeLbl: UILabel!
    @IBOutlet weak var alertMatchRangeLbl: UILabel!
    @IBOutlet weak var alertDaysRangeLbl: UILabel!
    @IBOutlet weak var weatherCondition: UILabel!
    @IBOutlet weak var switchBtn: UISwitch!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    //    override func layoutSubviews() {
    //        super.layoutSubviews()
    //        //set the values for top,left,bottom,right margins
    //        let margins = UIEdgeInsets(top: 10, left: 0, bottom: 0, right: 0)
    //        contentView.frame = contentView.frame.inset(by: margins)
    //    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}
