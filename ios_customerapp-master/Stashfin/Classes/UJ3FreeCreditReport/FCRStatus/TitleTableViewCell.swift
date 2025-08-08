//
//  TitleTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 07/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class TitleTableViewCell: UITableViewCell {
    
    @IBOutlet  weak var title : UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        doInitialConfigurations()
    }

    private func doInitialConfigurations() {
        self.backgroundColor = UIColor.white
        title.font = CustomFont.shared().GETFONT_SEMI_BOLD(14)
        title.textColor = UIColor.black
    }
    
    func setProperties(titleText : String? ,font : UIFont?){
        title.font = font
        title.text = titleText
    }
    
    func configureCell(model : FCRStatusViewModel){
        title.text = model.getTextForCreditHealthForTitleCell()
    }
    
    func configureCellForRefund(model : FCRStatusViewModel){
        title.text = model.fcrStatusStaticModel.refundText
    }
}
