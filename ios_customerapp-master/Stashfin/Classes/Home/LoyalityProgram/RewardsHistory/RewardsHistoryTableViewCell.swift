//
//  RewardsHistoryTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 02/08/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class RewardsHistoryTableViewCell: UITableViewCell {
    @IBOutlet weak private var titleLbl : UILabel!
    @IBOutlet weak private var subTitleLbl : UILabel!
    @IBOutlet weak private var valueLbl : UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
    }
    
    func configureCellWith(title : String? , subtitle : String? , value : String?){
        titleLbl.font  = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        titleLbl.textColor = UIColor.black
        subTitleLbl.font  = CustomFont.shared().GETFONT_REGULAR(16)
        subTitleLbl.textColor = UIColor.gray
        valueLbl.font  = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        valueLbl.textColor = UIColor.black
        titleLbl.text = title
        subTitleLbl.text = CustomDateFormatter.shared().getFormatedDateStringFrom(inputString: subtitle)
        
        let points = CommonUtils.shared().getValidatedString(string: value)
        
        if let pointsDouble = Double(points), pointsDouble > 0 {
            valueLbl.text = "+\(points)"
        }
        else {
            valueLbl.text = "\(points)"
        }
    }
}
