//
//  NeedHelpButtonTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 17/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class NeedHelpButtonTableViewCell: UITableViewCell {
    
    @IBOutlet  private weak var needHelpButton : UIButton!
    private var pageName: NeedHelpPage!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func configureCell(pageName: NeedHelpPage) {
        self.pageName = pageName
        needHelpButton.setButtonTextAndRightIcon(title: "Need some help?  ", image: "play_red_circle")
        needHelpButton.setUnderline()
    }
    
    func showHelpButton() -> Bool {
        return CommonHandler.shared().hasHelpVideoFor(page: self.pageName)
    }
    
    @IBAction func helpButtonClicked(_ sender: Any) {
        CommonHandler.shared().needHelpButtonAction(pageName: self.pageName)
    }

}
