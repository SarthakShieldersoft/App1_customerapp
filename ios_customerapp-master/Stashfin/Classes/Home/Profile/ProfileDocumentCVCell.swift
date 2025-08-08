//
//  ProfileDocumentCVCell.swift
//  Stashfin
//
//  Created by Mac on 07/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class ProfileDocumentCVCell: UICollectionViewCell {
    
    @IBOutlet weak var docImageView: UIImageView!
    @IBOutlet weak var docNameLabel: UILabel!
    
    func setData(dataObj: DocumentUploadModel) {

        docImageView.contentMode = .scaleAspectFit
        docNameLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        docNameLabel.text = dataObj.documentTitleName
        
        if dataObj.documentImg.isEmpty {
            docImageView.image = UIImage(named: dataObj.placeholderImg)
        }
        else {
            if (dataObj.documentImg.contains(".jpg?") || dataObj.documentImg.contains(".jpeg?") || dataObj.documentImg.contains(".png?"))
            {
                docImageView.sd_setImage(with: URL(string: dataObj.documentImg), placeholderImage: UIImage(named: dataObj.placeholderImg))
            }
            else {
                docImageView.image = UIImage(named: "pdfDoc")
            }
        }
    }
}
