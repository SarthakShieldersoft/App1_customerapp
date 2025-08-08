//
//  MRReferralCollectionView.swift
//  Stashfin
//
//  Created by Mac New on 03/03/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol MRRCViewDelegate {
    func refreshReferralData()
}

class MRReferralCollectionView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var collectionView: UICollectionView!
    
    private var delegate: MRRCViewDelegate?
    private var dataArr = [MyRewardsVC.RewardModel.PointTableModel]()
    private var iconBaseURL: String?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("MRReferralCollectionView", owner: self, options: nil)
        containerView.fixInView(self)
        
        collectionView.register(UINib(nibName: String(describing: ReferralCVCell.self), bundle: Bundle.main), forCellWithReuseIdentifier: "ReferralCVCell")
    }
    
    func setProperties(delegate: MRRCViewDelegate, array: [MyRewardsVC.RewardModel.PointTableModel]?, iconBaseURL: String?) {
        self.delegate = delegate
        self.dataArr = array ?? []
        self.iconBaseURL = iconBaseURL
        reloadData()
    }
    
    func reloadData() {
        collectionView.reloadData()
    }
}

extension MRReferralCollectionView: UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataArr.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ReferralCVCell", for: indexPath) as! ReferralCVCell
        
        let model = dataArr[indexPath.row]
        cell.setData(model: model, iconBaseURL:iconBaseURL)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.bounds.width-50)/2
        return CGSize(width: width, height: width)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 15, left: 15, bottom: 15, right: 15)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let model = dataArr[indexPath.row]
        
        if let redeem = model.redeem, redeem == "0" {
            if model.lock_status != "1" {
                let scratchView: ScratchCardPopup = .fromNib()
                AppDelegate.instance.window?.addSubview(scratchView)
                scratchView.setProperties(width: AppDelegate.instance.window!.frame.size.width, height: AppDelegate.instance.window!.frame.size.height, delegate: self, model: model, iconBaseURL: iconBaseURL)
                scratchView.showPopup()
            }
        }
    }
}

extension MRReferralCollectionView: ScratchCardPopupDelegate {
    
    func refreshGridOnCardScratch(pointID: String) {
        
        let param: [String: Any] = ["mode"      : "redeem_referral_point",
                                    "point_id"  : pointID]
        
        Webservices.shared().POST(urlString: ServiceUrl.BASE_ROUTE_V2_API_URL, paramaters: param, success: { (header, responseObj) in
            
        }, failure: { (error, responseObj) in
            
        }, noNetwork: { (noNetwork) in
            
        })
        
        self.delegate?.refreshReferralData()
    }
}
