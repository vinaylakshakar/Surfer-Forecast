//
//  SearchResultVC.swift
//  surfable
//
//  Created by Silstone Group on 26/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit

class SearchResultVC: UIViewController {

    let images = ["1","2","3","4","5","6","7","8","9","10","1","2","3","4","5","6","7","8","9","10"]
    override func viewDidLoad() {
        super.viewDidLoad()
     
        // Do any additional setup after loading the view.
    }
    
 
    @IBAction func BackBtnTapped(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
}
extension SearchResultVC:UITableViewDataSource,UITableViewDelegate{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return images.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ListingLocTVCell", for: indexPath) as! ListingLocTVCell
        cell.surfImage.image = UIImage(named: images[indexPath.row])
        return cell
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 250
    }
    
}
