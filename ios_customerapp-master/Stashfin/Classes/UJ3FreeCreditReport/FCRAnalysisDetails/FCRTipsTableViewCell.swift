//
//  FCRTipsTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 11/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class FCRTipsTableViewCell: UITableViewCell {
    
    @IBOutlet  private weak var titlelbl : UILabel!
    @IBOutlet  private weak var subTitleLbl : UILabel!
    @IBOutlet  private weak  var imgView: UIImageView!
    @IBOutlet  private weak  var containerView: UIView!
    @IBOutlet  private weak  var imgContainerView: UIView!

    override func awakeFromNib() {
        super.awakeFromNib()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations(){
        self.backgroundColor = Color.LIGHTER_GRAY
        titlelbl.font = CustomFont.shared().GETFONT_BOLD(18)
        titlelbl.textColor = Color.LIGHT_GRAY
        subTitleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(14)
        subTitleLbl.textColor = UIColor.black
        containerView.setCornerRadius(radius: 10)
        imgContainerView.setCornerRadius(radius: 30)
    }
    
    func configureCell(withItem : String){
        titlelbl.text = "Tips for improvement"
        subTitleLbl.text = withItem
    }
}
