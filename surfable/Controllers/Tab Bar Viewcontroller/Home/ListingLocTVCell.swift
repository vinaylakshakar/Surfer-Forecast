//
//  ListingLocTVCell.swift
//  surfable
//
//  Created by Silstone Group on 22/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit

class ListingLocTVCell: UITableViewCell {
    
    @IBOutlet weak var beachLocation: UILabel!
    @IBOutlet weak var beachStateLocation: UILabel!
    @IBOutlet weak var swellDescriptionLbl: UILabel!
    @IBOutlet weak var waveDescriptionLbl: UILabel!
    @IBOutlet weak var windDescriptionLbl: UILabel!
    @IBOutlet weak var sealevelMLLW: UILabel!
    @IBOutlet weak var tideimg: UIImageView!
    @IBOutlet weak var surfImage: UIImageView!
    
    @IBOutlet weak var favouriteBtn: UIButton!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}
