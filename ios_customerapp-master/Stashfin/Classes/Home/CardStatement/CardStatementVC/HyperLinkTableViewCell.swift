//
//  HyperLinkTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 08/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit
protocol HyperLinkTableViewCellDelegate {
    func didTapOnSelectEmailButton(id : Int)
}
class HyperLinkTableViewCell: UITableViewCell {
    
    @IBOutlet weak var firstLbl : UILabel!
    @IBOutlet weak var otherEmailIdButton : UIButton!
    
    var delegate : HyperLinkTableViewCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        doInitailConfigurations()
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
    }
    
    private func doInitailConfigurations(){
        firstLbl.font = CustomFont.shared().GETFONT_SEMI_BOLD(14)
    }
    
    func setProperties(plainText : String , hyperLinkText : String, delegate : HyperLinkTableViewCellDelegate) {
        self.delegate = delegate
        otherEmailIdButton.setTitle(hyperLinkText, for: .normal)
        otherEmailIdButton.setUnderline(font: CustomFont.shared().GETFONT_REGULAR(16))
        firstLbl.text = plainText
        firstLbl.textColor = UIColor.black
        firstLbl.font = CustomFont.shared().GETFONT_REGULAR(16)
    }
    
    @IBAction func otherEmailIdButton(sender:UIButton){
        delegate?.didTapOnSelectEmailButton(id: sender.tag)
    }
}
