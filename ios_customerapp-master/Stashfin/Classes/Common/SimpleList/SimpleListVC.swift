//
//  SimpleListVC.swift
//  Stashfin
//
//  Created by Mac on 16/12/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import UIKit

protocol SimpleListVCDelegate {
    func selectedListOption(item: ListModel)
}

struct ListModel {
    var title: String!
    var icon: String?
    var itemID: Int!
    
    init(title: String, icon: String? = nil, itemID: Int) {
        self.title = title
        self.icon = icon
        self.itemID = itemID
    }
}

class SimpleListVC: UIViewController {
    
    private var delegate: SimpleListVCDelegate?
    private var listArray: [ListModel] = []
    private var selectedValue: String?

    @IBOutlet weak var tableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.tableView.tableFooterView = UIView()
    }
    
    func setData(listArray: [ListModel], selectedValue: String? = "", delegate: SimpleListVCDelegate, width: CGFloat? = 270) {
        self.delegate = delegate
        self.listArray = listArray
        self.selectedValue = selectedValue
        self.preferredContentSize = CGSize(width: width!, height: CGFloat(listArray.count*45))
        self.modalPresentationStyle = .popover
    }
}

extension SimpleListVC: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 45
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return listArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "MenuTableCell", for: indexPath) as! MenuTableCell
        cell.backgroundColor = .clear
        cell.selectionStyle = .none
        
        let item = listArray[indexPath.row]
        cell.menuLabelText.text = item.title
        cell.menuLabelText.font = CustomFont.shared().GETFONT_REGULAR(17)
        
        if let icon = item.icon {
            cell.menuImageLogo.image = UIImage(named: icon)
        }
        else {
            cell.menuImageLogoWidth.constant = 0
        }
        
        if let selectedValue = selectedValue, item.title == selectedValue {
            cell.menuLabelText.textColor = Color.DARK_RED
        }
        else {
            cell.menuLabelText.textColor = .black
        }
        
        if (indexPath.row % 2 != 0) {
            cell.contentView.backgroundColor = Color.LIGHTER_GRAY
        } else {
            cell.contentView.backgroundColor = UIColor.white
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let item = listArray[indexPath.row]
        delegate?.selectedListOption(item: item)
    }    
}
