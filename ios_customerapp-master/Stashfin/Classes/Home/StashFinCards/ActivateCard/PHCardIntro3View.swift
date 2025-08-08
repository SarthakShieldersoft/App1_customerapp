//
//  PHCardIntro3View.swift
//  Stashfin
//
//  Created by Mac Mini on 21/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class PHCardIntro3View: UIView {

    @IBOutlet var containerView: UIView!
    @IBOutlet weak var topImageView: UIImageView!
    @IBOutlet weak var static1Label: UILabel!
    @IBOutlet weak var static2Label: UILabel!
    @IBOutlet weak var step1TextLabel: UILabel!
    @IBOutlet weak var step2TextLabel: UILabel!
    @IBOutlet weak var step1TitleLabel: UILabel!
    @IBOutlet weak var step2TitleLabel: UILabel!

    func setProperties(iconName: String) {
        topImageView.image = UIImage(named: iconName)
        
        let amount1 = "50000".formatCurrency
        let amount2 = "80000".formatCurrency
        let amount3 = "30000".formatCurrency

        static1Label.font = CustomFont.shared().GETFONT_REGULAR(17)
        static1Label.text = "The standing balance limit of the Stashfin Credit Line card is \(amount1). To use more than \(amount1), you will have to load the card for the amount which you would like to use. As soon as the amount is used from the card, the remainder of the amount which has been previously loaded, gets automatically transferred onto the card."

        static2Label.font = CustomFont.shared().GETFONT_BOLD(17)
        static2Label.text = "My Stashfin Card has a standing balance limit of \(amount1). How can I pay hospital bills of \(amount2)?"

        step1TitleLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        step1TitleLabel.text = "Step 1"

        step2TitleLabel.font = CustomFont.shared().GETFONT_REGULAR(16)
        step2TitleLabel.text = "Step 2"

        
        var attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "Load \(amount2) using the Stashfin App",
                                                          attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(17)]))
        
        attributedString.append(NSAttributedString(string: "\nOnly \(amount1) will get transferred to the Card.",
                                                   attributes:[.font: CustomFont.shared().GETFONT_REGULAR(16)]))
        step1TextLabel.attributedText = attributedString

        
        attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: "Swipe the card at the Merchant POS.",
                                                          attributes:[.font: CustomFont.shared().GETFONT_SEMI_BOLD(17)]))
        
        attributedString.append(NSAttributedString(string: "\n\(amount1) will get used in the first transaction, and \(amount3) will get automatically loaded onto the card. By swiping the card for a second time, you will be able to pay the remaining amount.",
                                                   attributes:[.font: CustomFont.shared().GETFONT_REGULAR(16)]))
        step2TextLabel.attributedText = attributedString
    }
}
