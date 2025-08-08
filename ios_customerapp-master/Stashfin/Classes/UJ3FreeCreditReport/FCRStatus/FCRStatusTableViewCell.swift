//
//  FCRStatusTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 08/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class FCRStatusTableViewCell: UITableViewCell {
    
    @IBOutlet  private weak var titleLbl : UILabel!
    @IBOutlet  private weak var imgView : UIImageView!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations(){
        self.backgroundColor = Color.DARK_RED
        titleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(14)
        titleLbl.textColor = UIColor.white
    }
    
    func configureCell(model : FCRStatusViewModel) {
        titleLbl.text = model.fcrStatusStaticModel.report
    }
    
}
