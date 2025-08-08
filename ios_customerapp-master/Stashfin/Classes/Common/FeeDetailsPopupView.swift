//
//  FeeDetailsPopupView.swift
//  Stashfin
//
//  Created by Mac on 11/05/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit

class FeeDetailsPopupView: UIView {

    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet var bgButton: UIButton!
    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var stackView: UIStackView!
    
    private var arrList = [KeyValueModel]()
    private var alternateBgColor: UIColor?
    private var addDivider: Bool?
    
    func setProperties(width: CGFloat, height: CGFloat, title: String = "", arrList: [KeyValueModel], alternateBgColor: UIColor = Color.LIGHT_PINK, addDivider: Bool = false) {
        
        self.frame = CGRect(x: 0, y: 0, width: width, height: height)
        
        self.arrList = arrList
        
        self.alternateBgColor = alternateBgColor
        self.addDivider = addDivider
        
        titleLabel.font = CustomFont.shared().GETFONT_REGULAR(17)
        titleLabel.text = title
        titleLabel.backgroundColor = Color.DARK_RED
        titleLabel.textColor = .white
        titleLabel.isHidden = title.isEmpty
        
        popupView.layer.masksToBounds = true
        popupView.layer.cornerRadius = 15
        self.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        
        setupRows()
    }
    
    func reloadData(arrList: [KeyValueModel]) {
        self.arrList = arrList

        for view in stackView.subviews {
            if view.isKind(of: CustomkeyValueView.self) {
                view.removeFromSuperview()
            }
        }
        
        setupRows()
    }
    
    private func setupRows() {
        for (index, item) in arrList.enumerated() {
            let view = CustomkeyValueView()
            view.setProperties(title: item.fieldName, value: item.fieldValue, index: index, alternateBgColor: alternateBgColor!)
            stackView.addArrangedSubview(view)
            
            if addDivider! {
                setDivider()
            }
        }
    }
    
    private func setDivider() {
        let label = UILabel()
        label.heightAnchor.constraint(equalToConstant: 0.5).isActive = true
        label.backgroundColor = .gray
        stackView.addArrangedSubview(label)
    }
    
    @IBAction func bgButtonClicked(_ sender: Any) {
        self.alpha = 0
    }
    
    func showPopup() {
        
        self.alpha = 1
        self.popupView.alpha = 0
        self.popupView.frame.origin.y += 100
        
        UIView.animate(withDuration: 0.4, animations: { () -> Void in
            self.popupView.alpha = 1.0
            self.popupView.frame.origin.y -= 100
        })
    }
}
