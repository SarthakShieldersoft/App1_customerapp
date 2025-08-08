//
//  FCRAnalysisTableViewCell.swift
//  Stashfin
//
//  Created by Kshitij Negi on 10/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class FCRAnalysisTableViewCell: UITableViewCell {
    
    @IBOutlet  weak var containerView : UIView!
    @IBOutlet  private weak var viewMoreButton : UIButton!
    @IBOutlet  private weak var imgView : UIImageView!
    @IBOutlet  private weak var titlelbl : UILabel!
    @IBOutlet  private weak var valueLbl : UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        doInitialConfigurations()
    }
    
    private func doInitialConfigurations(){

        viewMoreButton.setTitle("View More", for: .normal)
        viewMoreButton.setUnderline(color: UIColor.black, font: CustomFont.shared().GETFONT_REGULAR(12))
        self.backgroundColor = Color.LIGHTER_GRAY
        containerView.backgroundColor = UIColor.white
        valueLbl.textColor = Color.LIGHT_GRAY
        valueLbl.font = CustomFont.shared().GETFONT_BOLD(30)
        containerView.setCornerRadius(radius: 10)
    }
    
    
    func configureCell(vModel : FCRAnalysisViewModel , index : Int) {
        titlelbl.attributedText = vModel.getTextForAnalysisCell(index: index).0
        valueLbl.text =  vModel.getTextForAnalysisCell(index: index).1
        imgView?.image = UIImage(named: vModel.getTextForAnalysisCell(index: index).2)
    }
    
    @IBAction func didTapOnHelpButton(_ sender: UIButton) {
        
        
    }
    
    private func getAttributedString(string1 :String , string2 : String)  -> NSMutableAttributedString {
        
        let fullAttributedString = NSMutableAttributedString()
        
        fullAttributedString.append(NSAttributedString(string: string1, attributes: [.font: CustomFont.shared().GETFONT_BOLD(16)]))
        
        fullAttributedString.append(NSAttributedString(string: string2, attributes:[.font: CustomFont.shared().GETFONT_REGULAR(14)]))
        return fullAttributedString
    }
    
    private func isSingular(value : String) -> Bool{
        if value.lowercased() == "0" || value.lowercased() == "1" {
            return true
        }else{
            return false
        }
    }
}
