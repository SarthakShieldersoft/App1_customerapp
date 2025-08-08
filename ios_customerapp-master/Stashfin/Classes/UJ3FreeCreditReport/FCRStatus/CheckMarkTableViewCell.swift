//
//  CheckMarkTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 07/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class CheckMarkTableViewCell: UITableViewCell {
    
    @IBOutlet  private weak var title : UILabel!
    @IBOutlet  private weak var imgView : UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations() {
        title.font = CustomFont.shared().GETFONT_REGULAR(14)
        title.textColor = UIColor.black
    }
    
    func configureCell(withData : KeyValue) {
        title.text = withData.value
    }
    
    func setData(attrubutedString : NSMutableAttributedString? , imgName : String?){
        guard let _ = attrubutedString  , let _ = imgName else{
            return
        }
        title.attributedText = attrubutedString
        imgView.image = UIImage(named: imgName!)
    }
}
