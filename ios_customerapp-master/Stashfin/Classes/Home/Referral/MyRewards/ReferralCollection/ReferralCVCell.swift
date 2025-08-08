//
//  ReferralCVCell.swift
//  Stashfin
//
//  Created by Mac on 07/03/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class ReferralCVCell: UICollectionViewCell {
    
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var bgImageView: UIImageView!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var textLabel: UILabel!
    
    func setData(model: MyRewardsVC.RewardModel.PointTableModel, iconBaseURL: String?) {
        
        textLabel.backgroundColor = .clear
        textLabel.attributedText = NSMutableAttributedString()
        
        bgView.alpha = 1.0
        bgView.setShadow()
        
        self.layer.masksToBounds = true
        self.layer.cornerRadius = 15
        self.layer.borderWidth = 1
        self.layer.borderColor = Color.LIGHTER_GRAY.cgColor

        bgImageView.layer.masksToBounds = true
        bgImageView.layer.cornerRadius = 15
        
        if model.redeem == "0" {
            bgImageView.image = UIImage(named: "scratch_card")
            iconImageView.isHidden = true
            
            if model.lock_status == "1" {
                textLabel.backgroundColor = .white
                
                if let text = model.type_text {
                    let fullAttributedString = NSMutableAttributedString()
                    
                    fullAttributedString.append(NSAttributedString(string: "\(text)", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(15),
                                                                                                   .foregroundColor: UIColor.black]))
                    
                    textLabel.attributedText = fullAttributedString
                }
            }
        }
        else {
            bgImageView.image = UIImage(named: "won_scratch_card")
            iconImageView.isHidden = false
            
            if let url = iconBaseURL, let icon = model.icon {
                iconImageView.sd_setImage(with: URL(string: url+icon))
            }
            
            if let amount = model.payout_amount, Double(amount) != 0 {
                
                if model.received == "1" {
                    bgView.alpha = 0.5
                }
                
                let fullAttributedString = NSMutableAttributedString()
                
                fullAttributedString.append(NSAttributedString(string: "\(amount)", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(19),
                                                                                                 .foregroundColor: UIColor.black]))
                
                fullAttributedString.append(NSAttributedString(string: "\nStashCash", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(17),
                                                                                                .foregroundColor: UIColor.black]))
                
                if let balance = model.available_balance {
                    fullAttributedString.append(NSAttributedString(string: String(format: "\nAvailable Balance: %.0f", balance), attributes: [.font: CustomFont.shared().GETFONT_REGULAR(15),
                                                                                                                                              .foregroundColor: UIColor.gray]))
                }
                
                textLabel.attributedText = fullAttributedString
            }
        }
    }
}
