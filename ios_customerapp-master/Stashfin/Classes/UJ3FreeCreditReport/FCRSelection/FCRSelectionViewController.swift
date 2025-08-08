//
//  FCRSelectionViewController.swift
//  Stashfin
//
//  Created by Kshitij Negi on 05/05/21.
//  Copyright © 2021 Mac. All rights reserved.
//

import UIKit

class FCRSelectionViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var buttonView: NextButtonView!
    
    let model = FCRSelectionViewModel()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doInitialConfigurations()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        CommonHandler.shared().createHeaderView()
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.setTitleWith(line1: "Stashfin", showBack: false, uppercasedTitle: false)
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if let header = CommonHandler.shared().journeyHeaderView {
            header.isHidden = true
        }
    }
    
    private func doInitialConfigurations() {
        self.view.backgroundColor = Color.LIGHTER_GRAY
        tableView.backgroundColor = Color.LIGHTER_GRAY
        buttonView.backgroundColor = Color.LIGHTER_GRAY
        buttonView.setProperties(nextBtnTitle: "continue", delegate: self, tag: 500, isEnabled: true)
        tableView.tableFooterView = UIView()
    }
}
extension FCRSelectionViewController : UITableViewDelegate , UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return model.numberOfRowsInSection()
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "FCRselectionTableViewCell") as? FCRselectionTableViewCell
        cell?.setProperties(delegate: self, dataModel: model.dataModelArray[indexPath.row])
        return cell ?? FCRselectionTableViewCell()
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        model.didSelectRowAt(selectedIndex: indexPath.row)
        tableView.reloadData()
    }
}

extension FCRSelectionViewController : FCRselectionTableViewCellDelegate {
    func reloadTableView() {
        
    }
}
extension FCRSelectionViewController :  NextButtonDelegate {
    func nextButtonAction(tag: Int) {
        model.handleNavigationBasedOnDoneButton()
    }
}
