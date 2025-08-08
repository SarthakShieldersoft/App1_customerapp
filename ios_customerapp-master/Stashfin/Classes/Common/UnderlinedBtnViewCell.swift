//
//  UnderlinedBtnViewCell.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 25/07/23.
//  Copyright © 2023 Mac. All rights reserved.
//

import UIKit

protocol UnderlinedBtnViewCellDelegate {
    func buttonPressedAction(tag: Int)
}

class UnderlinedBtnViewCell: UITableViewCell {

    @IBOutlet weak var button: UIButton!
    
    private var delegate: UnderlinedBtnViewCellDelegate?
    
    func setProperties(buttonTitle: String, delegate: UnderlinedBtnViewCellDelegate? = nil, tag: Int = 1000) {
        self.tag = tag
        self.delegate = delegate
        button.setTitle(buttonTitle, for: .normal)
        button.setUnderline(color: Color.DARK_BLUE, font: CustomFont.shared().GETFONT_REGULAR(16))
    }
    
    @IBAction func buttonPressAction(_ sender: Any) {
        delegate?.buttonPressedAction(tag: self.tag)
    }
}
