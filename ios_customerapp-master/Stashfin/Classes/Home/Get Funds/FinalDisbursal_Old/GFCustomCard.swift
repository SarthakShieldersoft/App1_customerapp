//
//  GFCustomCard.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 13/03/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import Foundation
import UIKit

class GFCustomCard: UIView {
    
    @IBOutlet weak var bottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var topConstraint: NSLayoutConstraint!
    @IBOutlet weak var leadingImg: UIImageView!
    @IBOutlet var containerVw: UIView!
    @IBOutlet weak var label: UILabel!
    @IBOutlet weak var cardView: UIView!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("GFCustomCard", owner: self, options: nil)
        containerVw.fixInView(self)
    }
    
    func setProperties(attributedText: NSMutableAttributedString, cardBackgroundColor: UIColor, leadingImage: String = "bulb", cardTypeView: Bool = true){
        
        label.attributedText = attributedText
        
        leadingImg.image = UIImage(named: leadingImage)
        
        cardView.backgroundColor = cardBackgroundColor
        setCardView(isCardView: cardTypeView)
    }
    
    private func setCardView(isCardView: Bool){
        if isCardView {
            cardView.setShadow()
            cardView.layer.cornerRadius = 5
        }
        topConstraint.constant = isCardView ? 20 : 0
        bottomConstraint.constant = isCardView ? 20 : 0
    }
}
