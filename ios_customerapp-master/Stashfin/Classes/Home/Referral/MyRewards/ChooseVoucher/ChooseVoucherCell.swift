//
//  ChooseVoucherCell.swift
//  Stashfin
//
//  Created by Mac New on 08/03/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class ChooseVoucherCell: UITableViewCell {
    
    @IBOutlet weak var imageBanner: UIImageView!
    @IBOutlet weak var lockImage: UIImageView!
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    
    
    func setProperties(model: ChooseVoucherVC.VoucherModel) {
        
        bgView.backgroundColor = Color.LIGHT_GRAY
        bgView.setCornerRadius(radius: 15)
        imageBanner.setCornerRadius(radius: 15)
        
        if let url = model.image_path {
            imageBanner.sd_setImage(with: URL(string: url))
        }

        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        
        if let amount = model.amount {
            titleLabel.text = "Unlock @\(amount)"
        }
        
        if model.is_lock == 1  {
            lockImage.image = UIImage(named: "lock_open_black")
        }
        else {
            lockImage.image = UIImage(named: "lock_close_black")
        }
    }
}
