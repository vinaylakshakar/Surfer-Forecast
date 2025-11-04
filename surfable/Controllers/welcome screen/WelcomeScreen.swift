//
//  WelcomeScreen.swift
//  surfable
//
//  Created by Silstone Group on 19/03/19.
//  Copyright © 2019 Silstone Group. All rights reserved.
//

import UIKit

class WelcomeScreen: UIViewController {

    var timer = Timer()
    var currentitem = 0
    
    @IBOutlet weak var starBtn: RoundedButtonWithShadow!
    @IBOutlet weak var collectionview: UICollectionView!
    @IBOutlet weak var pagecontrol: UIPageControl!
    var slidingText = ["EXPLORE SPOTS","USE SOCIAL AND HISTORICAL DATA TO FIND IDEAL CONDITIONS","SET ALERTS","SURF MORE"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
       // scheduledTimerWithTimeInterval()
        starBtn.isHidden = true
        starBtn.roundSpecificCorners([.topLeft, .bottomLeft], radius: 20)
        pagecontrol.addTarget(self, action: #selector(self.changePage(sender:)), for: UIControl.Event.valueChanged)
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
      dotspacingpagecontrol()
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    func scheduledTimerWithTimeInterval(){
        // Scheduling timer to Call the function "updateCounting" with the interval of 1 seconds
        timer = Timer.scheduledTimer(timeInterval: 2, target: self, selector: #selector(self.changePage), userInfo: nil, repeats: true)
    }
    
    // MARK : TO CHANGE WHILE CLICKING ON PAGE CONTROL
    @objc func changePage(sender: AnyObject) -> () {
        if currentitem < 3{
            starBtn.isHidden = true
            let myIndexPath = IndexPath(row:currentitem, section: 0)
            collectionview.scrollToItem(at: myIndexPath, at: .centeredHorizontally, animated: true)
            pagecontrol.currentPage = currentitem
            currentitem += 1
//            let myIndexPath = IndexPath(row:pagecontrol.currentPage, section: 0)
//            collectionview.scrollToItem(at: myIndexPath, at: .centeredHorizontally, animated: true)
//            pagecontrol.currentPage += 1
        }else {
           // timer.invalidate()
           starBtn.isHidden = false
            UserDefaults.standard.set(true, forKey:UserDefaultKeys._tutorialSeen.rawValue)
            UserDefaults.standard.synchronize()
        }
 
    }
    //MARK: scrollViewDidEndDecelerating
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let pageNumber = round(scrollView.contentOffset.x / scrollView.frame.size.width)
        pagecontrol.currentPage = Int(pageNumber)
        if pageNumber < 3{
            starBtn.isHidden = true
        }else{
            starBtn.isHidden = false
            UserDefaults.standard.set(true, forKey:UserDefaultKeys._tutorialSeen.rawValue)
            UserDefaults.standard.synchronize()
        }
    }

    //MARK: FOR PAGECONTROL DOT SPACING
    func dotspacingpagecontrol() {
        let scale:CGFloat = 1.57
        pagecontrol.transform = CGAffineTransform.init(scaleX: scale, y: scale)
        
        for dot in pagecontrol.subviews{
            dot.transform = CGAffineTransform.init(scaleX: 1/scale, y: 1/scale)
        }
    }
    
    
    @IBAction func startBtn(_ sender: Any) {
        UserDefaults.standard.set(true, forKey:UserDefaultKeys._tutorialSeen.rawValue)
        UserDefaults.standard.synchronize()
       AppLaunch.presentLogin()
    }
}
extension WelcomeScreen:UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return slidingText.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "welcomeCVCell", for: indexPath) as! welcomeCVCell
        cell.slidingLbl.text = slidingText[indexPath.item]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let height = collectionView.frame.height
        let width = collectionView.frame.width
        return CGSize(width: width, height: height)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
}

