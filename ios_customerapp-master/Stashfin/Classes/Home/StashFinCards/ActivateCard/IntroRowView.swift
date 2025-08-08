//
//  IntroRowView.swift
//  Stashfin
//
//  Created by Mac Mini on 21/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class IntroRowView: UIView {

    @IBOutlet var containerView: UIView!
    @IBOutlet weak var textLabel: UILabel!
    @IBOutlet weak var icon: UIImageView!
    
    func setProperties(iconName: String, text: String) {
    
        textLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        textLabel.text = text
        
        icon.image = UIImage(named: iconName)
    }
}
