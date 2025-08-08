//
//  SFLocIntroView.swift
//  Stashfin
//
//  Created by Mac New on 15/07/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import UIKit

class SFLocIntroView: UIView {

    @IBOutlet var containerView: UIView!
    @IBOutlet weak var textLabel: UILabel!
    @IBOutlet weak var icon: UIImageView!
    @IBOutlet weak var seperator: UILabel!

    func setProperties(iconName: String, text: NSAttributedString, hideSeperator: Bool = false) {
        textLabel.attributedText = text
        icon.image = UIImage(named: iconName)
        seperator.isHidden = hideSeperator
    }
}
