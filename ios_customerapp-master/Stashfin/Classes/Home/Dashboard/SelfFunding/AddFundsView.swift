//
//  AddFundsView.swift
//  Stashfin
//
//  Created by Mac New on 28/06/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class AddFundsView: UIView {

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var cardBalanceLabel: UILabel!
    @IBOutlet weak var cardShadowView: UIView!
    @IBOutlet weak var cardRadiusView: UIView!
    @IBOutlet weak var buttonView: NextButtonView!

    func setProperties() {
        cardShadowView.setShadow()
        cardRadiusView.setCornerRadius(radius: 15)
        cardRadiusView.layer.borderWidth = 1
        cardRadiusView.layer.borderColor = UIColor.lightGray.cgColor

        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        titleLabel.text = "add funds"
        
        let attributedString = NSMutableAttributedString()
        attributedString.attributedText("card balance\n", color: .gray, font:CustomFont.shared().GETFONT_REGULAR(18))
        attributedString.attributedText("\(StoredData.shared().balanceOnCard ?? 0)".formatCurrency, color: .black, font:CustomFont.shared().GETFONT_BOLD(26))
        cardBalanceLabel.attributedText = attributedString
        
        buttonView.setProperties(nextBtnTitle: "add funds", delegate: self, isEnabled: StoredData.shared().isCardAssignedAndRegisteredForSelfFunding())
    }
}

extension AddFundsView: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        CommonHandler.shared().homeNavController.pushViewController(CommonUtils.shared().intializeViewController(vcIdentifier: "SFAddFundsVC", storyboardName: Storyboard.SELF_FUNDING), animated: true)
    }
}
