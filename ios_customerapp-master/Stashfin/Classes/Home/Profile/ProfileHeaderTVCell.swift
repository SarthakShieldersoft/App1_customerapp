//
//  ProfileHeaderTVCell.swift
//  Stashfin
//
//  Created by Mac on 07/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

protocol ProfileHeaderTVDelegate {
    func uploadProfilePic()
}

class ProfileHeaderTVCell: UITableViewCell {
    
    @IBOutlet weak var profileImageView: UIImageView!
    @IBOutlet weak var blurImageView: UIImageView!
    @IBOutlet weak var editButton: UIButton!
    @IBOutlet weak var infoLabel: UILabel!
    
    private var delegate: ProfileHeaderTVDelegate?
    
    func setProperties(delegate: ProfileHeaderTVDelegate) {
        
        profileImageView.layer.borderWidth = 5
        profileImageView.layer.borderColor = UIColor.white.cgColor
        profileImageView.setCircleImageProperty()
        
        //edit button hidden from storyboard - edit photo feature not working
        editButton.layer.cornerRadius = 20
        editButton.setButtonShadow()
        
        self.delegate = delegate
        profileImageView.sd_setImage(with: URL(string: CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.profile_pic)), placeholderImage: UIImage(named: "user-1"))

        blurImageView.sd_setImage(with: URL(string: CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.profile_pic)))
        blurImageView.backgroundColor = .darkGray
        
        let font = CustomFont.shared().GETFONT_REGULAR(17)
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: CommonUtils.shared().getValidatedString(string: StoredData.shared().loginDataModel?.customer_name),
                                                              attributes: [.font: font]))
        
        fullAttributedString.append(NSAttributedString(string: "\n\(CommonUtils.shared().getValidatedString(string: StoredData.shared().getEmail()))",
                                                              attributes:[
                                                                .font: font]))
        
        infoLabel.attributedText = fullAttributedString
    }
    
    @IBAction func editButtonClicked(_ sender: Any) {
        delegate?.uploadProfilePic()
    }
}
