//
//  CustomCardView.swift
//  Stashfin
//
//  Created by Mac on 09/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


class CustomCardView: UIView {
    
    @IBOutlet var containerView: UIView!
    @IBOutlet weak var cardImageView: UIImageView!
    @IBOutlet weak var cardNumberLabel: UILabel!
    @IBOutlet weak var cardNameLabel: UILabel!
    @IBOutlet weak var monthYearLabel: UILabel!
    @IBOutlet weak var cardTypeButton: UIButton!
    @IBOutlet weak var cvvLabel: UILabel!
    @IBOutlet weak var cvvSwitch: UISwitch!

    private var cvv: String!
    private var cardNumberSave: String!
    private var expirySave: String!

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("CustomCardView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties(name: String, cardNumber: String, expiry: String, cvv: String, cardType: CardType = .Physical, showCardBanner: Bool = true, showCVV: Bool = false, isBlueCard : Bool = false) {
        cardNumberLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(22)
        cardNameLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        monthYearLabel.font = CustomFont.shared().GETFONT_REGULAR(14)
        cvvLabel.font = CustomFont.shared().GETFONT_REGULAR(14)
        
        cardNameLabel.text = name
        
        self.cardNumberSave = cardNumber.formatCardNumber()
        self.expirySave = expiry

        cardImageView.image = StoredData.shared().getRespectiveCardImage(cardType: cardType)
        
        cardTypeButton.isHidden = !showCardBanner
        cardTypeButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(14)
        
#if STASHFIN
        if StoredData.shared().loginDataModel?.gender == "f" {
            cardImageView.image = UIImage(named: "women_card_bg")
        }
        else {
            cardImageView.image = UIImage(named: isBlueCard ? "card_blue" : "card_gray")
        }
#endif
        
        if cardType == .Physical {
            cardTypeButton.setTitle("Physical Card", for: .normal)
            cardTypeButton.setBackgroundImage(UIImage(named: "banner_physical"), for: .normal)
        }
        else if cardType == .Virtual {
            cardTypeButton.setTitle("Virtual Card", for: .normal)
            cardTypeButton.setBackgroundImage(UIImage(named: "banner_virtual"), for: .normal)
        }
        
        if showCVV {
            self.cvv = cvv
            cvvSwitch.transform = CGAffineTransform(scaleX: 0.75, y: 0.75)
        }
        else {
            cvvSwitch.transform = CGAffineTransform(scaleX: 0, y: 0)
            cvvSwitch.isHidden = true
            cvvLabel.isHidden = true
        }
        
        cvvSwitch.sendActions(for: .valueChanged)
    }

    @IBAction func cvvSwitchAction(_ sender: UISwitch) {
        if sender.isOn {
            cvvLabel.text = "CVV [\(self.cvv ?? "")]"
            cardNumberLabel.text = "XXXX XXXX XXXX XXXX"
            monthYearLabel.text = "XX/XXXX"
        }
        else {
            cvvLabel.text = "CVV"
            cardNumberLabel.text = cardNumberSave
            monthYearLabel.text = expirySave
        }
    }
}
