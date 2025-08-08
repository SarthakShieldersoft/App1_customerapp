//
//  FCRDetailTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 05/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class FCRDetailTableViewCell: UITableViewCell {
    
    @IBOutlet fileprivate weak var titleLbl: UILabel!
    @IBOutlet fileprivate weak var subTitleLbl: UILabel!
    @IBOutlet fileprivate weak var imgView: UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
    }

    func setProperties(dataModel : FCRDetailModel)  {
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(20)
        titleLbl.textColor = UIColor.black
        subTitleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(20)
        subTitleLbl.textColor = UIColor.darkGray
        titleLbl.text = dataModel.title
        subTitleLbl.text = dataModel.subtitle
    }
    
    func setData(item : KeyValueCellModel){
        titleLbl.font = CustomFont.shared().GETFONT_BOLD(16)
        titleLbl.textColor = UIColor.black
        subTitleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        subTitleLbl.textColor = UIColor.darkGray
        imgView.image = UIImage(named: item.imageName ?? "")
        titleLbl.text = item.title
        subTitleLbl.text = item.subTitle
        if item.attributedString != nil{
            titleLbl.attributedText = item.attributedString
        }
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }

}
