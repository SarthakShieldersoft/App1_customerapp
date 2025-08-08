//
//  SendEmailTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 09/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol SendEmailTableViewCellDelegate{
    func didTapOnSendMailButton(sender: UIButton)
}

class SendEmailTableViewCell: UITableViewCell {

    @IBOutlet weak var sednMailButton : UIButton!
    var delegate : SendEmailTableViewCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()

    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    func configureCell(withTitle : String , delegate : SendEmailTableViewCellDelegate?){
        self.delegate = delegate
        sednMailButton.setTitle(withTitle, for: .normal)
        sednMailButton.setTitleColor(UIColor.black, for: .normal)
        sednMailButton.setUnderline(color: UIColor.black)
    }
    
    @IBAction private func didTapOnSendMailButton(sender : UIButton){
        delegate?.didTapOnSendMailButton(sender: sender)
    }
}
