//
//  ButtonTbViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 08/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol ButtonTbViewCellDelegate {
    func didTapOnButton(tag :Int)
}

class ButtonTbViewCell: UITableViewCell {
    
    @IBOutlet weak var nextButtonView : NextButtonView!
    var delegate : ButtonTbViewCellDelegate?
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    func setProperties(title : String , tag : Int , delegate : ButtonTbViewCellDelegate? ) {
        self.delegate = delegate
        nextButtonView.setProperties(nextBtnTitle: title, delegate: self, tag: tag , isEnabled: true)
    }
}

extension ButtonTbViewCell : NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        delegate?.didTapOnButton(tag: tag)
    }
}
