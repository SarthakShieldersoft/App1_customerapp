//
//  FCRCardUtilizationCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 11/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class FCRCardUtilizationCell: UITableViewCell {
    
    @IBOutlet  weak  var containerView: UIView!
    @IBOutlet  private weak  var imgView: UIImageView!
    @IBOutlet  private weak  var titleLbl: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations(){
        self.backgroundColor = Color.LIGHTER_GRAY
        imgView.image = UIImage(named: "tick_fcr")
        containerView.backgroundColor = Color.LIGHT_GREEN
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(30)
        titleLbl.textColor = UIColor.white
        containerView.setCornerRadius(radius: 10)
    }
    
    func configureCell(vModel : FCRAnalysisDetailViewModel){
        titleLbl.attributedText = vModel.getStringForLabel()
//        containerView.addLineDashedStroke(pattern: [2,2], radius: 10, color: UIColor.black.cgColor)
        containerView.backgroundColor = vModel.setColorToContainerView()

    }
    
}




