//
//  IGpostCVCell.swift
//  surfable
//
//  Created by Silstone Group on 22/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit

class IGpostCVCell: UICollectionViewCell {
    @IBOutlet weak var BackGroundImg: UIImageView!
    @IBOutlet weak var ImgName: UILabel!
    @IBOutlet weak var likeImg: UIImageView!
    
}

class favouritesLocTVCell: UITableViewCell {
    @IBOutlet weak var tideimg: UIImageView!
    @IBOutlet weak var alertCreatedImg: UIImageView!
    @IBOutlet weak var BackGroundImg: UIImageView!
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
  
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
    }
//    override func layoutSubviews() {
//
//        super.layoutSubviews()
//
//        for subview in self.subviews {
//
//            for subview2 in subview.subviews {
//
//                if String(describing: subview2).range(of: "UITableViewCellActionButton") != nil {
//
//                    for view in subview2.subviews {
//
//                        if (String(describing: view).range(of: "UIButtonLabel") != nil) {
//
//                            if let label = view as? UILabel {
//
//                                label.textColor = hexStringToUIColor(hex: "#374785")
//                            }
//
//                        }
//                    }
//                }
//            }
//        }
//
//    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}
