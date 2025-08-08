//
//  MyCashbackView.swift
//  Stashfin
//
//  Created by Mac New on 28/06/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class MyCashbackView: UIView {

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var totalCBLabel: UILabel!
    @IBOutlet weak var totalSpendsLabel: UILabel!
    @IBOutlet weak var totalCBValueLabel: UILabel!
    @IBOutlet weak var totalSpendsValueLabel: UILabel!
    @IBOutlet weak var cardShadowView: UIView!
    @IBOutlet weak var cardRadiusView: UIView!

    func setProperties() {
        cardShadowView.setShadow()
        cardRadiusView.setCornerRadius(radius: 15)
        cardRadiusView.layer.borderWidth = 1
        cardRadiusView.layer.borderColor = UIColor.lightGray.cgColor

        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        
        totalSpendsLabel.font = CustomFont.shared().GETFONT_REGULAR(18)
        totalCBLabel.font = CustomFont.shared().GETFONT_REGULAR(18)
        
        totalSpendsLabel.textColor = .gray
        totalCBLabel.textColor = .gray

        totalSpendsValueLabel.font = CustomFont.shared().GETFONT_BOLD(20)
        totalCBValueLabel.font = CustomFont.shared().GETFONT_BOLD(20)

        titleLabel.text = "my cashback"
        totalSpendsLabel.text = "total spends"
        totalCBLabel.text = "total cashbak"
     
        totalSpendsValueLabel.text = "\(StoredData.shared().cardDataModel?.total_spent ?? 0)".formatCurrency
        totalCBValueLabel.text = "\(StoredData.shared().cardDataModel?.total_card_cashback ?? 0)".formatCurrency
    }
}
