//
//  SCIntroView.swift
//  Stashfin
//
//  Created by Mac Mini on 21/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class SCIntroView: UIView {

    @IBOutlet var containerView: UIView!
    @IBOutlet weak var topImageView: UIImageView!
    @IBOutlet weak var staticLabel: UILabel!

    func setProperties(iconName: String, title: String, description: String) {
        topImageView.image = UIImage(named: iconName)
        
        let attributedString = NSMutableAttributedString()
        
        attributedString.append(NSAttributedString(string: title,
                                                          attributes:[.font: CustomFont.shared().GETFONT_BOLD(18)]))
        
        attributedString.append(NSAttributedString(string: description,
                                                   attributes:[.font: CustomFont.shared().GETFONT_REGULAR(16)]))
        
        staticLabel.attributedText = attributedString
    }
}
