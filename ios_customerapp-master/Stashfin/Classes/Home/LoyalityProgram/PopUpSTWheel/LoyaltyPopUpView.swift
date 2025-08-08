//
//  LoyaltyPopUpView.swift
//  Stashfin
//
//  Created by Kshitij Negi on 13/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit
import Lottie
protocol LoyaltyPopUpViewDelegate {
    func didTapOnCancelButton(tag : Int)
}

class LoyaltyPopUpView: UIView {

    @IBOutlet weak private var titleLbl : UILabel!
    @IBOutlet weak private var popUpView : UIView!

    private var delegate: LoyaltyPopUpViewDelegate?

    func configureView(delegate : LoyaltyPopUpViewDelegate  , attributedText : NSMutableAttributedString?){
        self.delegate = delegate
        titleLbl.text = "sfs efwef \n\n fvdv svsdvs \n\n dvsdv sdvsdvsv"
        
        CommonHandler.shared().startAnimation(baseView: self, autoStop: false)
//        titleLbl.attributedText = attributedText
    }
    
     func doInitialConfigurations(width: CGFloat, height: CGFloat) {
        popUpView.setBackgroundImage(imageName: "popup")
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }
    
    @IBAction func cancelButtonAction(sender : UIButton){
        self.alpha = 0
        delegate?.didTapOnCancelButton(tag: sender.tag)
    }
    
    func showPopup() {
        self.alpha = 1
        popUpView.alpha = 0
        
        self.popUpView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popUpView.alpha = 1.0
            self.popUpView.frame.origin.y -= 100
        })
    }
}
