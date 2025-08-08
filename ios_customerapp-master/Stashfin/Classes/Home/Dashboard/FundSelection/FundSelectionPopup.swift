//
//  FundSelectionPopup.swift
//  Stashfin
//
//  Created by Mac on 04/10/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit


protocol SelectionViewDelegate {
    func clickAction(tag: Int)
}

class SelectionView: UIView {
    @IBOutlet weak var bgButton : UIButton!
    @IBOutlet weak var titleLabel : UILabel!
    @IBOutlet weak var tickImageView : UIImageView!
    @IBOutlet weak var bannerTitleLabel : UILabel?
    
    private var delegate: SelectionViewDelegate?

    var isSelected: Bool = false {
        didSet {
            tickImageView.image = isSelected ? UIImage(named: "check_green") : UIImage(named: "check_grey_big")
            
            self.addViewBorder(borderColor: self.isSelected ? UIColor(red: 0/255, green: 100/255, blue: 0/255, alpha: 1).cgColor : UIColor.gray.cgColor, borderWith: 2.0, borderCornerRadius: 15)
        }
    }
    
    func setProperties(bannerTitle: String? = nil, title: String, centerImageName: String, tag: Int = 100, delegate: SelectionViewDelegate? = nil) {
        self.delegate = delegate
        self.tag = tag

        bgButton.setImage(UIImage(named: centerImageName), for: .normal)
        
        titleLabel.text = title
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        titleLabel.textColor = .gray
        
        if let bannerTitleLabel = bannerTitleLabel, let bannerTitle = bannerTitle, !bannerTitle.isEmpty {
            bannerTitleLabel.text = bannerTitle
            bannerTitleLabel.textColor = .white
            bannerTitleLabel.font = CustomFont.shared().GETFONT_REGULAR(12)
        }
    }
    
    @IBAction private func cardButtonAction(sender : UIButton) {
        self.delegate?.clickAction(tag: self.tag)
    }
}


protocol FundSelectionDelegate {
    func openBankAccountVerificationPopup()
    func openAmazonPayPopup()
}

class FundSelectionPopup: UIView {

    @IBOutlet weak var popupView: UIView!

    @IBOutlet weak var underLineButton : UIButton!
    @IBOutlet weak var transferMoneyButton : UIButton!

    @IBOutlet weak var bankCardView : SelectionView!
    @IBOutlet weak var amazonCardView : SelectionView!
    
    private var delegate: FundSelectionDelegate?

    func setLayout(width: CGFloat, height: CGFloat) {
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)

        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
    }

    func setProperties(delegate: FundSelectionDelegate? = nil) {
        self.delegate = delegate
        
        underLineButton.setTitle("Where do you want your money?", for: .normal)
        underLineButton.setUnderline(color: .darkGray)
        underLineButton.isUserInteractionEnabled = false

        bankCardView.setProperties(title: "Bank Account", centerImageName: "bank", tag: 1001, delegate: self)
        amazonCardView.setProperties(bannerTitle: "Exclusive Offers", title: "Amazon", centerImageName: "amazon_pay", tag: 1002, delegate: self)
        
        transferMoneyButton.setRoundButtonProperties()

        clickAction(tag: 1001)
    }
    
    func showPopup() {
        
        popupView.alpha = 0
        
        self.popupView.frame.origin.y += 100
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
        
    @IBAction func closeButtonClicked(_ sender: Any) {
        self.removeFromSuperview()
    }
    
    @IBAction func transferMoneyButtonAction(_ sender: Any) {
        closeButtonClicked(sender)
        
        if bankCardView.isSelected {
            self.delegate?.openBankAccountVerificationPopup()
        }
        else if amazonCardView.isSelected {
            self.delegate?.openAmazonPayPopup()
        }
    }

    private func zoomInOutView(animateView : UIView, zoom: Bool){
        UIView.animate(withDuration: 0.1, delay: 0.0, options: UIView.AnimationOptions.curveEaseIn, animations: {
            
            animateView.transform = zoom ? CGAffineTransform.identity.scaledBy(x: 1.05, y: 1.05) : CGAffineTransform.identity.scaledBy(x: 0.95, y: 0.95)
        })
    }
}

extension FundSelectionPopup : SelectionViewDelegate {
    func clickAction(tag: Int) {
       
        if tag == 1001 {
            bankCardView.isSelected = true
            amazonCardView.isSelected = false
        }
        else if tag == 1002 {
            bankCardView.isSelected = false
            amazonCardView.isSelected = true
        }
        
        transferMoneyButton.setTitle(bankCardView.isSelected ? "Take money in Bank Account" : "Transfer money to Amazon Pay", for: .normal)
                
        zoomInOutView(animateView: bankCardView, zoom: bankCardView.isSelected)
        zoomInOutView(animateView: amazonCardView, zoom: amazonCardView.isSelected)
    }
}
