//
//  ScratchCardPopup.swift
//  Stashfin
//
//  Created by Mac New on 05/04/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit


protocol ScratchCardPopupDelegate {
    func refreshGridOnCardScratch(pointID: String)
}

class ScratchCardPopup: UIView {
    
    @IBOutlet weak var cancelButton: UIButton!
    @IBOutlet var cardBGView: UIView!
    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var textLabel: UILabel!
    @IBOutlet weak var scratchImgView: ScratchImageView!
    
    private var delegate: ScratchCardPopupDelegate?
    private var pointID: String!
    
    
    func setProperties(width: CGFloat, height: CGFloat, delegate: ScratchCardPopupDelegate? = nil, model: MyRewardsVC.RewardModel.PointTableModel, iconBaseURL: String?) {
        
        self.pointID = model.id
        self.delegate = delegate
        self.scratchImgView.delegate = self
        
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        if let url = iconBaseURL, let icon = model.icon {
            iconImageView.sd_setImage(with: URL(string: url+icon))
        }
        
        let fullAttributedString = NSMutableAttributedString()
        
        if let amount = model.payout_amount, Double(amount) != 0 {
            fullAttributedString.append(NSAttributedString(string: "\(amount)", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(19),
                                                                                             .foregroundColor: UIColor.black]))
            
            fullAttributedString.append(NSAttributedString(string: "\n\(model.type_text ?? "")", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(17),
                                                                                            .foregroundColor: UIColor.black]))
        }
        else {
            fullAttributedString.append(NSAttributedString(string: "Better Luck Next Time", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(15),
                                                                                                         .foregroundColor: UIColor.black]))
        }
        textLabel.attributedText = fullAttributedString
    }
    
    func showPopup() {
                
        self.alpha = 1
        cardBGView.alpha = 0
        
        UIView.animate(withDuration: 0.4) {
            self.cardBGView.alpha = 1
        }
    }
    
    @IBAction func cancelButtonClicked(_ sender: Any) {
        self.alpha = 0
    }
}

extension ScratchCardPopup: ScratchIVDelegate {
    
    func scratchCardEraseProgress(eraseProgress: Float) {
        
        if eraseProgress >= 20 {
            UIView.animate(withDuration: 0.4) {
                self.scratchImgView.alpha = 0
            }
            
            self.delegate?.refreshGridOnCardScratch(pointID: self.pointID)
        }
    }
}
