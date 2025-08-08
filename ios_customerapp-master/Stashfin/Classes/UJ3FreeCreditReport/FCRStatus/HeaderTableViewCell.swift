//
//  HeaderTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 07/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class HeaderTableViewCell: UITableViewCell {
    
    @IBOutlet  private weak var imgView : UIImageView!
    @IBOutlet  private weak var title : UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations(){
        title.font = CustomFont.shared().GETFONT_BOLD(16)
        title.textColor = UIColor.black
    }
    
    func setProperties(imgname : String , textString : String? , attributedTextString: NSMutableAttributedString?)  {
        title.textAlignment = .center
        imgView.image = UIImage(named: imgname)
        if let str = textString {
        title.text  = str
        }
        if let attributedStr = attributedTextString {
            title.attributedText = attributedStr
        }
    }
    
    func configureCell(model : FCRStatusViewModel){
        title.text = model.getTextForCreditHealth()
    }
    
}
