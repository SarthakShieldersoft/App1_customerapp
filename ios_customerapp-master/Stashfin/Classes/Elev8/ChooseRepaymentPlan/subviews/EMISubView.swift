//
//  EMISubView.swift
//  Stashfin
//
//  Created by Mac on 06/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class EMISubView: UIView {

    @IBOutlet var containerView: UIView!
    
    @IBOutlet weak var emiNumberLabel: UILabel!
    @IBOutlet weak var emiDateLabel: UILabel!
    @IBOutlet weak var emiAmountLabel: UILabel!

    @IBOutlet weak var devider1Label: UILabel!
    @IBOutlet weak var devider2Label: UILabel!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("EMISubView", owner: self, options: nil)
        containerView.fixInView(self)
    }
    
    func setProperties() {
        emiNumberLabel.font = CustomFont.shared().GETFONT_REGULAR(13)
        emiDateLabel.font = CustomFont.shared().GETFONT_REGULAR(13)
        emiAmountLabel.font = CustomFont.shared().GETFONT_REGULAR(13)
    }

    func setData(number: String, date: String, amount: String, textColor: UIColor = .black, bgColor: UIColor = .white, hideDevider: Bool = false) {
        emiNumberLabel.text = number
        emiDateLabel.text = date
        emiAmountLabel.text = amount
        
        emiNumberLabel.textColor = textColor
        emiDateLabel.textColor = textColor
        emiAmountLabel.textColor = textColor
        
        self.backgroundColor = bgColor
        devider1Label.isHidden = hideDevider
        devider2Label.isHidden = hideDevider
    }
}
