//
//  LOVListVC.swift
//  Stashfin
//
//  Created by Mac on 09/12/20.
//  Copyright © 2020 Eqx. All rights reserved.
//

import UIKit


protocol LOVListDelegate {    
    func selectedLOV(selectedObj: DropDown)
}

class LOVListVC: UIViewController, LOVOptionCellDelegate {
    
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var searchBarHeight: NSLayoutConstraint!
    @IBOutlet weak var tableView: UITableView!
    
    private var selectedButton: UIButton?
    private let LOV_TAG = 1000
    private var delegate: LOVListDelegate?
    private var optionArray: [DropDown]?
    private var searchOptionArray: [DropDown]?
    private var showSearch = true

    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.searchOptionArray = self.optionArray
        
        tableView.tableFooterView = UIView()
        
        if !showSearch {
            self.searchBarHeight.constant = 0.0
        }
        else {
            searchBar.setProperties()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        let titleString = NSLocalizedString("Select", comment: "") + " \(title ?? "")"
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: titleString, showBack: true, isTransparentHeader: true)
        }
        else if let header = CommonHandler.shared().headerHomeView {
            //When user comes through Profile -> Documents
            header.setTitleWith(line1: titleString, showBack: true, showMenu: false, showRightMenu: false, showNotificationIcon: false)
        }
        else {
            CommonHandler.shared().createHeaderView()
            CommonHandler.shared().journeyHeaderView!.setTitleWith(line1: titleString, showBack: true)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        searchBar.resignFirstResponder()
    }
    
    func setData(dropDownList: [DropDown], delegate: LOVListDelegate, title: String, selectedButton: UIButton? = nil, showSearch: Bool = true) {
        
        self.selectedButton = selectedButton
        self.optionArray = dropDownList
        self.delegate = delegate
        self.title = title
        self.showSearch = showSearch
    }
    
    // MARK: - LOVOptionCellDelegate
    
    func buttonSelectAction(tag: NSInteger, btn: UIButton) {
        
        btn.isSelected = !btn.isSelected
        
        let obj = self.searchOptionArray![tag - LOV_TAG]
        
        delegate?.selectedLOV(selectedObj: obj)
        navigationController?.popViewController(animated: true)
    }
}

extension LOVListVC: UITableViewDelegate, UITableViewDataSource  {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.searchOptionArray?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let dd = self.searchOptionArray?[indexPath.row]
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "LOVOptionCell", for: indexPath) as! LOVOptionCell
        cell.setProperties(title: dd?.listDisplayValue ?? "", isSelected: dd?.isSelectedFlag ?? false, delegate: self)
        cell.tag = LOV_TAG + indexPath.row
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let cell = tableView.cellForRow(at: indexPath) as? LOVOptionCell {
            cell.checkButton.sendActions(for: .touchUpInside)
        }
    }
}

extension LOVListVC: UISearchBarDelegate {
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        handleSearchResult()
    }
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        handleSearchResult()
    }
    
    //on keyboard clear button this method is called
    func searchBarShouldEndEditing(_ searchBar: UISearchBar) -> Bool {
        handleSearchResult()
        return true
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = ""
        searchBar.resignFirstResponder()
        handleSearchResult()
    }
    
    private func handleSearchResult() {
        if let text = searchBar.text, !text.isEmpty {
            self.searchOptionArray = self.optionArray?.filter { ($0.listDisplayValue.lowercased().contains(text.lowercased()))}
        }
        else {
            self.searchOptionArray = self.optionArray
        }
        
        tableView.reloadData()
    }
}

