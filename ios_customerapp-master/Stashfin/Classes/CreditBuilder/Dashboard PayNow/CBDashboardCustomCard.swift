//
//  CBDashboardCustomCard.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 13/12/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

protocol CBCustomCardDelegate {
    func cardButtonAction()
}

class CBDashboardCustomCard: UIView {
    
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var contentLbl: UILabel!
    @IBOutlet weak var lockIcon: UIImageView!
    @IBOutlet var customContainerVw: UIView!
    @IBOutlet weak var leadingImg: UIImageView!
    @IBOutlet weak var lockedLbl: UILabel!
    @IBOutlet weak var applyNowBtn: UIButton!
    @IBOutlet weak var applyNowBtnHeight: NSLayoutConstraint!
    @IBOutlet weak var lockImageHeight: NSLayoutConstraint!

    private var delegate: CBCustomCardDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("CBDashboardCustomCard", owner: self, options: nil)
        customContainerVw.fixInView(self)
        self.layer.masksToBounds = true
    }
    
    func setProperties(attributedText: NSAttributedString, cardBackgroundColor: UIColor, leadingImage: String, showLock: Bool, showNextButton: Bool = false, nextButtonTitle: String = "", delegate: CBCustomCardDelegate? = nil){
        
        self.delegate = delegate
        
        cardView.backgroundColor = cardBackgroundColor
        cardView.setShadow()
        cardView.layer.cornerRadius = 20
        
        contentLbl.attributedText = attributedText
        
        leadingImg.image = UIImage(named: leadingImage)
        
        lockedLbl.isHidden = !showLock
        
        if showLock {
            lockedLbl.text = "Locked"
            lockedLbl.font = CustomFont.shared().GETFONT_REGULAR(17)
        }
        
        lockImageHeight.constant = showLock ? 35 : 0
        applyNowBtn.isHidden = !showNextButton
        
        if showNextButton {
            applyNowBtn.setTitle(nextButtonTitle, for: .normal)
            applyNowBtn.setRoundButtonProperties()
            applyNowBtn.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(15)
        }
        
        applyNowBtnHeight.constant = showNextButton ? 35 : 0
    }
    
    @IBAction func applyNowBtnAction(_ sender: UIButton) {
        self.delegate?.cardButtonAction()
    }
}
