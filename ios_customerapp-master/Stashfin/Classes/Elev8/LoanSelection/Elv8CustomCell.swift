//
//  Elv8CustomCell.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 27/10/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

protocol Elv8CustomCellDelegate {
    func didTapOnApplyNow(tagValue: Int)
}

class Elv8CustomCell: UITableViewCell {
    @IBOutlet weak var leadingImg: UIImageView!
    @IBOutlet weak var contentLbl: UILabel!
    @IBOutlet weak var trailingImg: UIImageView!
    @IBOutlet weak var bannerLbl: UILabel!
    @IBOutlet weak var applyNowBtn: UIButton!
    @IBOutlet weak var bannerImgView: UIImageView!
    @IBOutlet weak var cardShadowView: UIView!
    @IBOutlet weak var cardRadiusView: UIView!
    @IBOutlet weak var blurView: UIView!

    private var delegate: Elv8CustomCellDelegate?
    private var tagValue: Int = 10000

    func setProperties(plan: Elv8ModelClasses.Elv8HomeModel.PlansDetails, iconName: String, delegate: Elv8CustomCellDelegate, tag: Int) {
        cardShadowView.setShadow()
        cardRadiusView.setCornerRadius(radius: 15)

        self.delegate = delegate
        self.tagValue = tag

        leadingImg.image = UIImage(named: iconName)
        
        let attributedText = NSMutableAttributedString()
        attributedText.append(NSMutableAttributedString(string: "\(plan.level_info?.level_name ?? "")\n", attributes: [.font : CustomFont.shared().GETFONT_REGULAR(17)]))
        attributedText.append(NSMutableAttributedString(string: (plan.level_info?.offered_amount ?? "").formatCurrency, attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(17)]))
        
        contentLbl.attributedText = attributedText
        
        if let amount = plan.level_info?.cashback_offer_amount, !amount.isEmpty {
            bannerImgView.isHidden = false
            bannerLbl.font = CustomFont.shared().GETFONT_REGULAR(12)
            bannerLbl.text = "Get \(amount) Stashcash"
        }
        else {
            bannerImgView.isHidden = true
            bannerLbl.text = ""
        }
        
        applyNowBtn.backgroundColor = Color.DARK_RED
        applyNowBtn.setTitle("Apply Now", for: .normal)
        applyNowBtn.setTitleColor(UIColor.white, for: .normal)
        applyNowBtn.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(13)
        applyNowBtn.setCornerRadius(radius: 15)
                
        if plan.repayment_plan_info == nil {
            trailingImg.image = UIImage(named: "lock_close_black")
            blurView.isHidden = false

            applyNowBtn.isEnabled = false
            cardRadiusView.backgroundColor = .white
        }
        else {
            trailingImg.image = UIImage(named: "unlock")
            blurView.isHidden = true
            
            applyNowBtn.isEnabled = true
            cardRadiusView.backgroundColor = Color.LIGHTER_PINK
        }
    }
    
    @IBAction func applyNowAction(_ sender: Any) {
        self.delegate?.didTapOnApplyNow(tagValue: self.tagValue)
    }
}
