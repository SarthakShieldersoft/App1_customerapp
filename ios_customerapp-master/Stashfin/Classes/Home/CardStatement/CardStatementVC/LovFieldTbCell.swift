//
//  LovFieldTbCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 09/09/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import Foundation
protocol LovFieldTbCellDelegate {
    func selectedLovItem(selectedObj: DropDown, btntag: Int)
}
class LovFieldTbCell : UITableViewCell {

    @IBOutlet weak var lovFieldView : LOVFieldView!
    var delegate : LovFieldTbCellDelegate?
    private let TAG_EMAIL_ID  = 1000
    let emailListArr =  StoredData.shared().emailListArray.map { $0.copy() as! DropDown }
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    func setProperties(title : String , delegate : LovFieldTbCellDelegate?){
        self.delegate = delegate
        lovFieldView.setLOVProperties(lovListTitle: title , tag: TAG_EMAIL_ID, delegate: self, optionArray: emailListArr, showLeftIcon: false)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
}

extension LovFieldTbCell : SelectedLOVDelegate {
    func selectedLOVResult(selectedObj: DropDown, btntag: Int) {
        delegate?.selectedLovItem(selectedObj: selectedObj, btntag: btntag)
    }
}
