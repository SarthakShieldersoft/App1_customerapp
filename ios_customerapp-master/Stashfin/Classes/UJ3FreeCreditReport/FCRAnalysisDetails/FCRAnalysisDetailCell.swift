//
//  FCRAnalysisDetailCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 11/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class FCRAnalysisDetailCell: UITableViewCell {
    
    @IBOutlet  fileprivate weak var containerView : UIView!
    @IBOutlet  fileprivate weak var titlelbl : UILabel!
    @IBOutlet  fileprivate weak var subTitleLbl : UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations(){
        self.backgroundColor = Color.LIGHTER_GRAY
        titlelbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        titlelbl.textColor = UIColor.darkGray
        subTitleLbl.font = CustomFont.shared().GETFONT_BOLD(30)
        subTitleLbl.textColor = Color.LIGHT_GRAY
    }
    
    func configureCell(withItem : FCRDetailItem){
        containerView.setCornerRadius(radius: 10)
        titlelbl.text = withItem.name
        subTitleLbl.text = withItem.value?.get() ?? ""
    }
}
