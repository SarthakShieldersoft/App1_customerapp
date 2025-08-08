//
//  FCRIntroTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 05/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class FCRIntroTableViewCell: UITableViewCell {
    
    @IBOutlet fileprivate weak var titleLbl: UILabel!
    @IBOutlet fileprivate weak var imgView: UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()

    }

    func setProperties(dataModel : FCRIntroModel){
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(20)
        titleLbl.textColor  = UIColor.black
        titleLbl.text = dataModel.headerTitle
    }
}
