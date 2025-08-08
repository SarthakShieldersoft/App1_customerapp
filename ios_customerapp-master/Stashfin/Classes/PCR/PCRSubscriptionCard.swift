//
//  PCRSubscriptionCard.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 15/02/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit



protocol PCRSubCardDelegate {
    func payButtonAction(discountPrice: String?, planID: String?)
}

class PCRSubscriptionCard: UIView {
    
    @IBOutlet var customContainerVw: UIView!
    @IBOutlet weak var roundBannerImg: UIImageView!
    @IBOutlet weak var durationLbl: UILabel!
    @IBOutlet weak var cardView: UIView!
    @IBOutlet weak var discountLbl: UILabel!
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var payNowBtn: NextButtonView!
    @IBOutlet weak var gatewayCharges: UILabel!
    
    private var plan: SubscriptionModel.Plan!
    private var delegate: PCRSubCardDelegate?

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("PCRSubscriptionCard", owner: self, options: nil)
        customContainerVw.fixInView(self)
        self.layer.masksToBounds = true
    }
    
    private func setDiscountedLabel() {
        let attributedTextAmt = NSMutableAttributedString()
        
        let offset = CustomFont.shared().GETFONT_BOLD(30).capHeight - CustomFont.shared().GETFONT_SEMI_BOLD(22).capHeight
        
        if let amount = self.plan.amount {
            var discountPrice = 0
            if let discount_price = self.plan.discount_price, let price = Int(discount_price) {
                discountPrice = price
            }
            
            let moneySaved = (Int(amount) ?? 0) - discountPrice
            let isdiscounted = moneySaved > 0 ? true : false
            
            if isdiscounted {
                attributedTextAmt.append(NSAttributedString(string: "\(amount.formatCurrency) ", attributes: [.strikethroughStyle: NSUnderlineStyle.single.rawValue, .strikethroughColor: UIColor.red, .font: CustomFont.shared().GETFONT_SEMI_BOLD(22), .foregroundColor: Color.DARK_BLUE, .baselineOffset: offset]))
            }
            
            attributedTextAmt.append(NSAttributedString(string: "\(discountPrice)".formatCurrency, attributes: [.foregroundColor: Color.DARK_BLUE, .font: CustomFont.shared().GETFONT_BOLD(30)]))
            
            if isdiscounted {
                attributedTextAmt.append(NSAttributedString(string: " You Save \("\(moneySaved)".formatCurrency)", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(22), .baselineOffset: offset]))
            }
        }
        discountLbl.attributedText = attributedTextAmt
    }
    
    func bannerBasedOnDuration(duration: String){
        roundBannerImg.image = (duration == "1" ? UIImage(named: "blueround") : UIImage(named: "orangeround"))
    }
    
    func setProperties(data: SubscriptionModel.Plan, delegate: PCRSubCardDelegate? = nil){
        self.plan = data
        self.delegate = delegate
        
        cardView.setShadow()
        cardView.layer.cornerRadius = 20
        
        if let duration = data.duration {
            durationLbl.text = duration == "1" ? "\(duration) Month" : "\(duration) Months"
            durationLbl.textColor = UIColor.white
            durationLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)
            bannerBasedOnDuration(duration: duration)
        }
        
        roundBannerImg.setShadow()
        
        let attributedText = NSMutableAttributedString()
        attributedText.append(NSAttributedString(string: data.description ?? "", attributes: [.foregroundColor: Color.DARK_BLUE , .font: CustomFont.shared().GETFONT_SEMI_BOLD(22)]))
        attributedText.append(NSAttributedString(string: "\n\nPayable Amount", attributes: [.font: CustomFont.shared().GETFONT_SEMI_BOLD(20)]))
        titleLbl.attributedText = attributedText
        
        setDiscountedLabel()
        
        gatewayCharges.text = "+ Payment gateway charges"
        gatewayCharges.textColor = UIColor.darkGray
        gatewayCharges.font = CustomFont.shared().GETFONT_REGULAR(15)
        
        payNowBtn.setProperties(nextBtnTitle: "Pay Now", delegate: self)
        payNowBtn.updateWidthConstraint(multiplier: 0.9)
    }
}

extension PCRSubscriptionCard: NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        self.delegate?.payButtonAction(discountPrice: self.plan.discount_price, planID: self.plan.plan_id?.get())
    }
}
