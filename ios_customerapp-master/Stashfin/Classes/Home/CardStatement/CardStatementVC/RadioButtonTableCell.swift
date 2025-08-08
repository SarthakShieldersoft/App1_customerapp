//
//  RadioButtonTableCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 08/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

protocol RadioButtonTableCellDelegate {
    func didTapOnRadioButton(view: RadioButtonView)
    
}

class RadioButtonTableCell: UITableViewCell {
    
    @IBOutlet weak var radioButtonView : RadioButtonView!
    var title : String?
    var delegate : RadioButtonTableCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    func setProperties(title : String , delegate : RadioButtonTableCellDelegate? ){
        radioButtonView.setProperties(title: title, delegate: self)
        radioButtonView.backgroundColor = Color.LIGHTER_GRAY
        self.title = title
        self.delegate = delegate
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
}
extension RadioButtonTableCell : RadioButtonDelegate {
    
    func selectedRadioButton(view: RadioButtonView) {
        delegate?.didTapOnRadioButton(view: view)
    }
}
