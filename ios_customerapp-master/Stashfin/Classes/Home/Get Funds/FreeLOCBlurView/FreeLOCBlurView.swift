//
//  FreeLOCBlurView.swift
//  Stashfin
//
//  Created by Mac New on 18/08/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


protocol FreeLOCBlurViewDelegate {
    func knowMoreAction()
}

class FreeLOCBlurView: UIView {
    
    @IBOutlet weak var bgBtn: UIButton!
    @IBOutlet weak var closeBtn: UIButton!
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var titleIntro: UILabel!
    @IBOutlet weak var buttonView: NextButtonView!
    
    private var delegate: FreeLOCBlurViewDelegate?
    
    func setProperties(width: CGFloat, height: CGFloat, delegate: FreeLOCBlurViewDelegate) {
        
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        popupView.setCornerRadius(radius: 15)
        self.delegate = delegate
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: "you are now eligible for\n", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(18), .foregroundColor: UIColor.darkGray]))
        
        fullAttributedString.append(NSAttributedString(string: "Free Interest Period\n\n", attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(18), .foregroundColor: UIColor.darkGray]))
        
        fullAttributedString.append(NSAttributedString(string: "Use funds at 0% interest", attributes: [.font: CustomFont.shared().GETFONT_REGULAR(18), .foregroundColor: UIColor.darkGray]))
        
        titleIntro.attributedText = fullAttributedString
        
        self.buttonView.setProperties(nextBtnTitle: "Know More", delegate: self)
    }
    
    @IBAction func closeBtnAction(_ sender: Any) {
        self.removeFromSuperview()
    }
    
    @IBAction func bgBtnAction(_ sender: Any) {
        self.removeFromSuperview()
    }
    
    func showPopup() {
        
        self.alpha = 0
        
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.alpha = 1.0
        })
    }
}

extension FreeLOCBlurView: NextButtonDelegate {
    
    func nextButtonAction(tag: Int) {
        self.removeFromSuperview()
        delegate?.knowMoreAction()
    }
}
