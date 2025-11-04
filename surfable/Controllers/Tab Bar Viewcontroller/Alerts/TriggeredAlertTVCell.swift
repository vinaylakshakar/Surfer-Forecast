//
//  TriggeredAlertTVCell.swift
//  surfable
//
//  Created by Silstone Group on 03/04/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit

class TriggeredAlertTVCell: UITableViewCell {
    
    @IBOutlet weak var ConditionStackView: UIStackView!
    @IBOutlet weak var BackgroundImg: UIImageView!
    @IBOutlet weak var dateLbl: UILabel!
    @IBOutlet weak var locationNameLbl: UILabel!
    @IBOutlet weak var regionLbl: UILabel!
    @IBOutlet weak var isalertMatch: UILabel!
    @IBOutlet weak var alertMatchPercentage: UILabel!
    @IBOutlet weak var priSwllHtImg: UIImageView!
    @IBOutlet weak var priSwllDirImg: UIImageView!
    @IBOutlet weak var priSwllPeriodImg: UIImageView!
    @IBOutlet weak var SecSwllHtImg: UIImageView!
    @IBOutlet weak var SecSwllDirImg: UIImageView!
    @IBOutlet weak var SecSwllPeriodImg: UIImageView!
    @IBOutlet weak var WindSpeedImg: UIImageView!
    @IBOutlet weak var WindDirImg: UIImageView!
    @IBOutlet weak var airTempImg: UIImageView!
    @IBOutlet weak var WaterTempImg: UIImageView!
    @IBOutlet weak var ConditionImg: UIImageView!
    @IBOutlet weak var TideHtImg: UIImageView!
    @IBOutlet weak var alertMatchColorView: UIView!
    override func awakeFromNib() {
        super.awakeFromNib()
        
        // Initialization code
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}
