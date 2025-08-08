//
//  RecommedationTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 07/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class RecommedationTableViewCell: UITableViewCell {
    
    @IBOutlet  private weak var staticLbl1 : UILabel!
    @IBOutlet  private weak var staticlbl2 : UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        doInitialconfigurations()
    }
    
    private func doInitialconfigurations(){
        self.backgroundColor = Color.LIGHTER_GRAY
        staticLbl1.font = CustomFont.shared().GETFONT_SEMI_BOLD(14)
        staticLbl1.textColor = UIColor.black
        staticlbl2.font = CustomFont.shared().GETFONT_SEMI_BOLD(12)
        staticlbl2.textColor = UIColor.black
    }
    
    func configureCell(){
        staticLbl1.text = "Recommendation"
        staticlbl2.text = "View"
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}
