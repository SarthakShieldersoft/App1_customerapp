//
//  Elv8CustomTableViewCell.swift
//  Stashfin
//
//  Created by ST-MacBookpro on 14/11/22.
//  Copyright © 2022 Mac. All rights reserved.
//

import Foundation
import UIKit

class Elv8CustomTableViewCell: UITableViewCell {
    
    @IBOutlet weak var trailingImg: UIImageView!
    @IBOutlet weak var leadingImg: UIImageView!
    @IBOutlet weak var contentLbl: UILabel!
    @IBOutlet weak var cellView: UIView!
    
    func setProperties(model: Elv8ModelClasses.Elv8HomeModel.UnlockedElv8Loan){
        leadingImg.image = UIImage(named: CommonHandler.shared().getIconName(labelName: model.name))
        
        contentLbl.text  = model.name
        contentLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(15)
        trailingImg.image = UIImage(named: "lock_close_black")
        
        cellView.setShadow(radius: 2)
        cellView.layer.cornerRadius = 15
        cellView.layer.borderWidth = 1
        cellView.layer.borderColor = Color.LIGHTER_GRAY.cgColor
        
        self.cellView.alpha = 0.5
    }
}
