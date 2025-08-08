//
//  LOVFieldView.swift
//  Stashfin
//
//  Created by Mac on 11/12/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import UIKit

protocol SelectedLOVDelegate {    
    func selectedLOVResult(selectedObj: DropDown, btntag: Int)
}

class LOVFieldView: UIView {
    
    @IBOutlet private var LOVContainerView: UIView!
    @IBOutlet weak private var LOVButton: UIButton!
    @IBOutlet weak private var bgview: UIView!
    @IBOutlet weak var topMargin: NSLayoutConstraint!
    @IBOutlet weak var leftImageView: UIImageView!
    
    @IBOutlet weak private var rightIconWidth: NSLayoutConstraint!
    @IBOutlet weak private var leftImageViewTrailing: NSLayoutConstraint!
    @IBOutlet weak private var leftImageViewHeight: NSLayoutConstraint!
    @IBOutlet weak private var titleLabel: EdgeInsetLabel!
    
    private var delegate: SelectedLOVDelegate?
    private var dropDownList:[DropDown] = []
    
    private var parentKey: String?
    private var lovListTitle: String! //Title in LOVListVC
    private var allowLOVSetText: Bool!
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    private func commonInit() {
        Bundle.main.loadNibNamed("LOVFieldView", owner: self, options: nil)
        LOVContainerView.fixInView(self)
        self.layer.masksToBounds = true
    }
    
    private func addBottomBorderView(){
        bgview.addBottomBorderWithColor(color: Color.LIGHTER_GRAY, width: 1.0)
    }
    
    func setLOVProperties(title: String = "", lovListTitle: String = "", tag: Int, autoFillValue: String? = nil, delegate: SelectedLOVDelegate, optionArray: [DropDown]? = nil, allowLOVSetText: Bool = true, parentKey: String? = nil, enable: Bool = true, removeTopMargin: Bool = false, showLeftIcon: Bool = false, leftIcon: String = "", setMainViewProperties: Bool = true) {
        
        if setMainViewProperties {
            bgview.setMainViewProperties()
        }
        else{
            addBottomBorderView()
        }
        
        self.delegate = delegate
        self.allowLOVSetText = allowLOVSetText
        self.parentKey = parentKey
        self.lovListTitle = lovListTitle.isEmpty ? title : lovListTitle

        LOVButton.tag = tag
        LOVButton.setTitle("Please Select \(self.lovListTitle ?? "")", for: .normal)
        LOVButton.titleLabel?.font = CustomFont.shared().GETFONT_REGULAR(19)
        LOVButton.titleLabel?.numberOfLines = 2
        LOVButton.addTarget(self, action: #selector(lovButtonAction(_:)), for: .touchUpInside)
        enableLOV(isEnable: enable)
        
        titleLabel.font = CustomFont.shared().GETFONT_REGULAR(19)
        titleLabel.text = title //Title above LOV button
        
        if let optionArray = optionArray {
            self.dropDownList = optionArray
        }
        
        if let value = autoFillValue {
            autoFillLOVBy(value: value)
        }
        
        topMargin.constant = removeTopMargin ? 0 : 20
        
        leftImageViewHeight.constant = showLeftIcon ? 30 : 0
        leftImageViewTrailing.constant = showLeftIcon ? 5 : 0

        if showLeftIcon {
            leftImageView.image = UIImage(named: leftIcon)
        }
    }
    
    func enableLOV(isEnable: Bool = true) {
        LOVButton.isEnabled = isEnable
        LOVButton.alpha = isEnable ? 1.0 : 0.5
        
        rightIconWidth.constant = isEnable ? 15 : 0

        bgview.setMainViewProperties(borderColor: isEnable ? Color.DARK_RED : .lightGray)
    }
    
    func autoFillLOVBy(key: String? = nil, value: String? = nil) {
        
        if let selectedObj = self.dropDownList.filter({
            
            if let key = key, !key.isEmpty {
                return ($0.code.lowercased() == key.lowercased())
            }
            else if let value = value,  !value.isEmpty {
                return ($0.name.lowercased() == value.lowercased())
            }
            else {
                return false
            }
            
        }).first {
            self.selectedLOV(selectedObj: selectedObj)
        }
    }
    
    func resetLOVWith(parentKey: String? = nil, list: [DropDown]) {
        LOVButton.setAttributedTitle(NSAttributedString(), for: .normal)
        
        if let parentKey = parentKey {
            self.dropDownList = list.filter{ $0.parentKey == parentKey }
        }
        else {
            self.dropDownList = list
        }
        
        self.dropDownList = self.dropDownList.map({(item) -> DropDown in
            item.isSelectedFlag = false
            return item
        })
    }
    
    func setLOVText(selectedObj: DropDown) {
        self.dropDownList = self.dropDownList.map({(item) -> DropDown in
            item.isSelectedFlag = ((selectedObj.code == item.code) && (selectedObj.name == item.name))
            return item
        })
        
        let attrs: [NSAttributedString.Key: Any] = [.font: CustomFont.shared().GETFONT_REGULAR(19), .foregroundColor: Color.DARK_BLUE]
        let normalString = NSAttributedString(string:"\(selectedObj.name ?? "")", attributes: attrs)
        
        self.LOVButton.setAttributedTitle(normalString, for: .normal)
    }
    
    
    private func getTruncatedString(width: CGFloat, font: UIFont, text: String) -> String {
        var truncatedString = text
        
        var truncatedStrWidth = truncatedString.widthOfString(usingFont: font)
        if truncatedStrWidth > width {
            
            let widthIn = width - "...".widthOfString(usingFont: font)
            
            while truncatedStrWidth > widthIn {
                truncatedString.removeLast()
                truncatedStrWidth = truncatedString.widthOfString(usingFont: font)
            }
            
            truncatedString = truncatedString + "..."
        }
        return truncatedString
    }
    
    @objc func lovButtonAction(_ sender: UIButton) {
                
        let storyboard = UIStoryboard.init(name: Storyboard.LOV_LIST, bundle: nil)
        if let vc = storyboard.instantiateViewController(withIdentifier: "LOVListVC") as? LOVListVC {
            vc.setData(dropDownList: self.dropDownList, delegate: self, title: self.lovListTitle ?? "", selectedButton: sender, showSearch: self.dropDownList.count > 4 ? true : false)
            CommonHandler.shared().currentNavController.pushViewController(vc, animated: true)
        }
    }
}

extension LOVFieldView: LOVListDelegate {
    
    func selectedLOV(selectedObj: DropDown) {
        if self.allowLOVSetText {
            self.setLOVText(selectedObj: selectedObj)
        }
        delegate?.selectedLOVResult(selectedObj: selectedObj, btntag: LOVButton.tag)
    }
}
