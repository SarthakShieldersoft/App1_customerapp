//
//  FCRselectionTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 05/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol FCRselectionTableViewCellDelegate {
    func reloadTableView()
}

class FCRselectionTableViewCell: UITableViewCell {
    
    @IBOutlet fileprivate weak var containerView : UIView!
    @IBOutlet fileprivate weak var titleLbl: UILabel!
    @IBOutlet fileprivate weak var subTitleLbl: UILabel!
    @IBOutlet fileprivate weak var imgView: UIImageView!
    @IBOutlet fileprivate weak var selectionStatusImgView: UIImageView!
    
    private var delegate: FCRselectionTableViewCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations(){
        containerView.setCornerRadius(radius: 15)
        containerView.backgroundColor = UIColor.white
        self.backgroundColor = Color.LIGHTER_GRAY
        titleLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(16)
        subTitleLbl.font  = CustomFont.shared().GETFONT_SEMI_BOLD(14)
        titleLbl.textColor = UIColor.black
        subTitleLbl.textColor = UIColor.gray
    }
    
    func setProperties(delegate : FCRselectionTableViewCellDelegate? , dataModel : FCRSelectionModel){
        self.delegate = delegate
        titleLbl.text = dataModel.title
        subTitleLbl.text = dataModel.subtitle
        if dataModel.isSelected {
            selectionStatusImgView.image =  UIImage(named: "check_green_big")
        }else{
            selectionStatusImgView.image = UIImage(named: "check_grey_big")
        }
        imgView.image = UIImage(named: dataModel.imgName)
    }
}
