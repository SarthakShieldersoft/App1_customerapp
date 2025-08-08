//
//  Elv8ChooseRepayFeePopup.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 31/03/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

class Elv8ChooseRepayFeePopup: UIView {
    
    @IBOutlet var bgButton: UIButton!
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var stackView: UIStackView!
    
    private var arrList = [KeyValueInfoCheckModel]()
    private var customObjDic = [ChargeType: KeyValueInfoCheckCustomView]()
    
    func setProperties(width: CGFloat, height: CGFloat, arrList: [KeyValueInfoCheckModel]) {
        
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        self.arrList = arrList
                
        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        setupRows()
    }
    
    func reloadData(arrList: [KeyValueInfoCheckModel]) {
        self.arrList = arrList

        for view in stackView.subviews {
            if view.isKind(of: KeyValueInfoCheckCustomView.self) {
                view.removeFromSuperview()
            }
        }
        
        setupRows()
    }
    
    private func setupRows() {
        for data in arrList {
            let view = KeyValueInfoCheckCustomView()
            view.setProperties(leadingText: data.leadingText, trailingText: data.trailingText, type: data.chargeType ?? ChargeType.Default, isAmountBold: data.isAmountBold, showInfoBtn: data.showInfoBtn, delegate: data.delegate, showCheckBox: data.showCheckBox, isCheckBoxSelected: data.isCheckBoxSelected, infoTag: data.infoTag, checkBoxTag: data.checkBoxTag, separatorHide: data.separatorHide)
            customObjDic[data.chargeType ?? ChargeType.Default] = view
            stackView.addArrangedSubview(view)
        }
    }
    
    func getObject(type: ChargeType) -> KeyValueInfoCheckCustomView? {
        if customObjDic[type] == nil {
            return nil
        }
        return customObjDic[type]
    }
    
    @IBAction func bgButtonClicked(_ sender: Any) {
        self.alpha = 0
    }
    
    func showPopup() {
        
        self.alpha = 1
        self.popupView.alpha = 0
        self.popupView.frame.origin.y += 100
        
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }

}


