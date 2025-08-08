//
//  ButtonCell.swift
//  Stashfin
//
//  Created by Mac Mini on 05/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class ButtonCell: UITableViewCell {

    @IBOutlet weak var button: UIButton!
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var titleLbl : UILabel!
    @IBOutlet weak var imgView : UIImageView!

    func setProperties() {
        self.selectionStyle = .none
        self.accessoryType = .none
        self.backgroundColor = .clear;
        self.backgroundView = nil
        self.titleLbl.isHidden = true
        self.imgView.isHidden = true
        #if STASHFIN
        imgView.isHidden = true
        titleLbl.isHidden = true
        #elseif SENTINEL
        imgView.isHidden = true
        titleLbl.isHidden = true
        #endif
        self.bgView.layer.cornerRadius = 5
        self.bgView.layer.borderColor = UIColor.lightGray.cgColor
        self.bgView.layer.borderWidth = 0.5
        
        self.button.titleLabel?.font = CustomFont.shared().GETFONT_SEMI_BOLD(19)
        self.button.setTitleColor(.darkGray, for: .normal)
        self.button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 0)
        self.button.isUserInteractionEnabled = false
    }
}
