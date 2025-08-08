//
//  CollapsibleTableViewCell.swift
//  Stashfin
//
//  Created by Mac on 27/09/20.
//  Copyright © 2020 Mac. All rights reserved.
//

import UIKit


@objc protocol CollapsibleTableViewDelegate {
    func reloadCell()
    @objc optional func callBackToMainVC(title: String)
    @objc optional func underlineButtonCallBack()
}

class CollapsibleTVCell: UITableViewCell {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var titleImageView: UIImageView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var separatorView: UIView!
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var arrowButton: UIButton!
    @IBOutlet weak var arrowButtonHeight: NSLayoutConstraint!
    
    private var listModelArray: [KeyValueModel] = []
    private var filteredListModelArray: [KeyValueModel] = []
    private var delegate: CollapsibleTableViewDelegate?
    private var title: String!
    private var isCallBack: Bool!
    
    private var landing_page_bank: String!
    private var bank_update_redirect: Int!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        tableView.register(UINib(nibName: "KeyValueCell", bundle: nil), forCellReuseIdentifier: "KeyValueCell")
        tableView.register(UINib(nibName: "UnderlinedBtnViewCell", bundle: nil), forCellReuseIdentifier: "UnderlinedBtnViewCell")
    }
    
    func setProperties(title: String = "", arrList: [KeyValueModel], delegate: CollapsibleTableViewDelegate? = nil, isCollapsable: Bool = false, titleImage: UIImage = UIImage(), isCallBack: Bool = false) {
        titleLabel.font = CustomFont.shared().GETFONT_SEMI_BOLD(18)
        titleLabel.text = title
        separatorView.backgroundColor = Color.LIGHTER_GRAY
        containerView.setCornerRadius()
        containerView.setShadow()
        
        titleImageView.image = titleImage
        self.listModelArray = arrList
        self.delegate = delegate
        self.title = title
        self.isCallBack = isCallBack
        
        if isCollapsable {
            arrowButtonHeight.constant = (title == "") ? 0 : 20
            titleLabel.isUserInteractionEnabled = true
            titleLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(tapedOnLabel)))
            separatorView.isHidden = !(arrowButton.isSelected && !listModelArray.isEmpty)
        }
        else {
            separatorView.isHidden = (title == "")
            self.filteredListModelArray = self.listModelArray
        }
    }
    
    @IBAction func arrowButtonAction(_ sender: UIButton) {
        tapedOnLabel()
    }
    
    @objc func tapedOnLabel() {
        if isCallBack {
            delegate?.callBackToMainVC?(title: title)
        }
        else {
            arrowButton.isSelected = !arrowButton.isSelected
            
            if arrowButton.isSelected {
                self.filteredListModelArray = self.listModelArray
            }
            else {
                self.filteredListModelArray.removeAll()
            }
            tableView.reloadData()
            delegate?.reloadCell()
        }
    }
}

extension CollapsibleTVCell: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredListModelArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let model = filteredListModelArray[indexPath.row]
        
        if !model.isHyperLink.isEmpty {
            let cell = tableView.dequeueReusableCell(withIdentifier: "UnderlinedBtnViewCell") as! UnderlinedBtnViewCell
            cell.setProperties(buttonTitle: model.isHyperLink, delegate: self)
            return cell
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "KeyValueCell") as! KeyValueCell
            cell.setProperties(key: model.fieldName, value: model.fieldValue, showStatus: model.isStatus, showHeading: model.isHeading)
            return cell
        }
    }
}

extension CollapsibleTVCell: UnderlinedBtnViewCellDelegate {
    func buttonPressedAction(tag: Int) {
        self.delegate?.underlineButtonCallBack?()
    }
}
