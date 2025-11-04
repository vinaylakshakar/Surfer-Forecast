//
//  FavouritesByPostsVC.swift
//  surfable
//
//  Created by Silstone Group on 22/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit

class FavouritesByPostsVC: UIViewController {
    
    var loc_data = [NSDictionary]()
    var call = HttpClientApi()
    
    @IBOutlet weak var addBtn: UIButton!
    @IBOutlet weak var Igpost_lbl: UILabel!
    @IBOutlet weak var location_lbl: UILabel!
    @IBOutlet weak var locationBtn: UIButton!
    @IBOutlet weak var igpostBtn: UIButton!
    @IBOutlet weak var IGpostsView: UIView!
    @IBOutlet weak var BlueThickLine: UIView!
    @IBOutlet weak var BlueThickLine2: UIView!
    @IBOutlet weak var collection_view: UICollectionView!
    let images = ["1","2","3","4","5","6","7","8","9","10","1","2","3","4","5","6","7","8","9","10"]
    override func viewDidLoad() {
        super.viewDidLoad()
        //  navigationController?.addCustomTransitioning()
        self.navigationController?.navigationBar.isHidden = true
        setupProgressHud(view: collection_view)
        IGpostsView.isHidden = true
        BlueThickLine2.isHidden = true
        locationBtn.isUserInteractionEnabled = false
        collection_view.contentInset = UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        addBtn.isHidden = IGpostsView.isHidden == true ? false : true
        getUserFavourite()
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        self.tabBarItem.imageInsets.bottom = -5
        self.tabBarItem.imageInsets.top = 5
        self.tabBarItem.image = UIImage(named: "tabbar_favourite_unselected")?.withRenderingMode(.alwaysOriginal)
        self.tabBarItem.selectedImage = UIImage(named: "tabbar_favourite_selected")?.withRenderingMode(.alwaysOriginal)
        
    }
    func getUserFavourite()  {
        self.loc_data.removeAll()
        self.collection_view.showProgress()
        call.callGetApi(apiFor: "Userfavorite", parameters: "user_id=\(USER_ID)") { (response) in
            if response.result.value != nil{
                
                let value = response.result.value as! [String:AnyObject]
                let status = value["status"] as! String
                if status == "fail"{
                    self.collection_view.dismissProgress()
                    self.PresentAlert(message: "No Record Found !", title: "SURFER Forecast")
                }else{
                    let data = value["IG"] as! [NSDictionary]
                    
                    for i in data{
                        self.loc_data.append(i)
                    }
                    self.collection_view.delegate = self
                    self.collection_view.dataSource = self
                    self.collection_view.reloadData()
                    self.collection_view.dismissProgress()
                }
            }else{
                self.PresentAlert(message: "Could't connect to server", title: "SURFER Forecast")
                self.collection_view.dismissProgress()
            }
        }
    }
    // MARK: - Navigation
    
    @IBAction func addFavoriteBtnPressed(_ sender: Any) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "SearchfromHomeVC") as! SearchfromHomeVC
        vc.searchFor = "Favourite"
        vc.modalPresentationStyle = .fullScreen
        self.present(vc, animated: true, completion: nil)
    }
    @IBAction func LocationbtnTapped(_ sender: Any) {
        IGpostsView.isHidden = true
        locationBtn.isUserInteractionEnabled = false
        igpostBtn.isUserInteractionEnabled = true
        location_lbl.textColor = hexStringToUIColor(hex: "#374785")
        location_lbl.font = UIFont(name:"OpenSans-Bold", size: 13)
        Igpost_lbl.textColor = hexStringToUIColor(hex: "#9FCFFF")
        Igpost_lbl.font = UIFont(name:"OpenSans-Bold", size: 12)
        BlueThickLine2.isHidden = true
        BlueThickLine.isHidden = false
        addBtn.isHidden = false
    }
    @IBAction func IgPostbtnTapped(_ sender: Any) {
        IGpostsView.isHidden = false
        Igpost_lbl.textColor = hexStringToUIColor(hex: "#374785")
        Igpost_lbl.font = UIFont(name:"OpenSans-Bold", size: 13)
        location_lbl.textColor = hexStringToUIColor(hex: "#9FCFFF")
        location_lbl.font = UIFont(name:"OpenSans-Bold", size: 12)
        igpostBtn.isUserInteractionEnabled = false
        locationBtn.isUserInteractionEnabled = true
        BlueThickLine2.isHidden = false
        BlueThickLine.isHidden = true
        addBtn.isHidden = true
    }
}
extension FavouritesByPostsVC:UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    //MARK: COLLECTIONVIEW DATASOURCE
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return loc_data.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "IGpostCVCell", for: indexPath) as! IGpostCVCell
        let data = loc_data[indexPath.item]
        let urlStr = data["ImageUrl"] as! String
        cell.BackGroundImg.sd_setImage(with: URL(string:urlStr), placeholderImage: UIImage(named: "1"), options: .continueInBackground, completed: nil)
        cell.ImgName.text = data["locationname"] as? String
        let isFav = data["favimage"] as? Int
        cell.likeImg.image = isFav == 1 ? UIImage(named: "like") : UIImage(named: "like_grey")
        return cell
    }
    //MARK: COLLECTIONVIEW DELEGATE
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.frame.width - 15) / 2
        return CGSize(width: width, height: 129)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        let data = loc_data[indexPath.item]
        let locationID = data["locationid"] as! String
        let ImgId = data["Imageid"] as! String
        let vc = storyboard?.instantiateViewController(withIdentifier: "DetailByIgPostVC") as! DetailByIgPostVC
        vc.index = indexPath.row
        vc.Image_Detail = data["ImageUrl"] as? String ?? ""
        vc.Loc_ID = locationID
        vc.Img_ID = ImgId
        vc.allIGData = loc_data
        self.navigationController?.pushViewController(vc, animated: false)
    }
}
