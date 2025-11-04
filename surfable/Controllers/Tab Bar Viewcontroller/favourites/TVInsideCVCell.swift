//
//  TVInsideCVCell.swift
//  surfable
//
//  Created by Silstone Group on 27/05/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit

class TVInsideCVCell: UICollectionViewCell {
    
    @IBOutlet weak var ImgHeight: NSLayoutConstraint!
    @IBOutlet weak var temperatureLbl: UILabel!
    @IBOutlet weak var timeLbl: UILabel!
    @IBOutlet weak var weatherImg: UIImageView!
    var weather = [Double]()
    var waterTemp = [Double]()
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
}
